# Fridge to Table — AI API Contract

**Version:** 1.0  
**Status:** Approved design; local Worker implementation applied on 2026-12-10; not deployed  
**Canonical contract for:** FlutterFlow client and Cloudflare Worker  
**Last updated:** 2026-12-10

This document replaces the earlier draft API contract. The legacy `/detect-ingredients`, `/generate-recipes`, and `/cook-recipe` routes are not part of the approved AI API scope.

## 1. Architecture and responsibilities

| Responsibility | Service |
|---|---|
| User accounts and identity | Firebase Authentication (email/password) |
| Pantry, recipes, shopping list | Firebase Firestore (Firebase Spark plan) |
| AI endpoints and provider requests | Cloudflare Worker |
| Daily recipe-generation usage counter | Cloudflare Workers KV |
| Gemini credentials | Cloudflare Worker secrets |

The app must not call Gemini or Groq directly. Provider credentials must never be stored in FlutterFlow AppState, app configuration, client code, or Firestore.

The Worker does not save recipes or modify pantry data. FlutterFlow remains responsible for presenting results and saving a recipe only after the user chooses to do so.

## 2. Base URL and endpoints

Base URL (current Worker deployment):

```text
https://fridge-ai-proxy.fridgetotable-app.workers.dev
```

| Method and path | Purpose | Daily generation quota |
|---|---|---|
| `POST /generate-recipe` | Generate one recipe from selected pantry ingredients | Yes |
| `POST /scan-ingredients` | Detect ingredient names in an uploaded image | No |

Both endpoints require a valid Firebase ID token.

## 3. Common request requirements

### Headers

```http
Authorization: Bearer <FIREBASE_ID_TOKEN>
Content-Type: application/json
```

- Reject missing, malformed, invalid, or expired tokens with HTTP 401.
- Verify the Firebase ID token signature using Google's published public signing keys.
- Validate `iss`, `aud`, `exp`, and non-empty `sub` (Firebase UID) claims against the configured Firebase project.
- Do not trust decoded token claims until the signature has been verified.
- Cache signing keys according to their cache headers; refresh keys when required for key rotation.
- Never log or return the bearer token.

### CORS

- Use an explicit allowlist of approved browser origins, configured on the Worker.
- Return the appropriate CORS headers only for allowed origins.
- Handle valid `OPTIONS` preflight requests.
- Native Flutter requests may omit the `Origin` header. An absent Origin must not be treated as authentication; Firebase token verification remains mandatory.
- CORS is a browser policy, not an authorization mechanism. Non-browser clients must still be authenticated.

### Common response rules

- Responses use JSON and UTF-8.
- Do not expose provider response bodies, stack traces, API keys, tokens, or internal configuration.
- Provider output must be parsed and validated before it is returned to FlutterFlow.
- Do not automatically retry, rotate to another provider key, or switch to a fallback model after an AI failure.

## 4. Recipe generation

### Endpoint

`POST /generate-recipe`

### Request schema

```json
{
  "servings": 2,
  "ingredients": [
    {
      "name": "Chicken",
      "quantity": 500,
      "unit": "g",
      "quantityType": "measured"
    },
    {
      "name": "Eggs",
      "quantity": 2,
      "unit": "pieces",
      "quantityType": "household"
    },
    {
      "name": "Salt",
      "quantity": null,
      "unit": null,
      "quantityType": "unknown"
    }
  ]
}
```

### Validation

| Field | Requirement |
|---|---|
| `servings` | Required integer from 1 through 12; FlutterFlow default is 2 |
| `ingredients` | Required non-empty array; maximum 30 entries |
| `ingredients[].name` | Required non-empty string; trim whitespace and enforce a reasonable length limit |
| `ingredients[].quantityType` | Required enum: `measured`, `household`, or `unknown` |
| `ingredients[].quantity` | Positive finite number for measured/household quantities; null for unknown |
| `ingredients[].unit` | Non-empty unit string for measured/household quantities; null for unknown |

Reject invalid types, non-finite numbers, zero/negative quantities, unsupported quantity types, blank names, empty ingredient lists, and requests exceeding the limits. Do not silently invent missing quantities or units.

Quantity interpretation:

- `measured`: user supplied a measured quantity and unit (for example, 500 g).
- `household`: user supplied an approximate household quantity (for example, 2 pieces or 1 handful).
- `unknown`: the user does not know the quantity; both quantity and unit are null.

### Recipe-generation behavior

- Generate exactly one recipe per successful request.
- Use only the ingredients submitted in the request. Do not introduce additional ingredients, including seasonings, salt, oil, or water as recipe ingredients.
- Do not add pantry ingredients that were not selected.
- Respect known quantities and treat household quantities as approximate.
- When a quantity is unknown, do not claim that the available amount is guaranteed to be sufficient.
- If a practical recipe cannot be made from the selected ingredients, return the insufficiency response instead of inventing extra ingredients.
- Keep the recipe practical and concise for a home cook.
- The Worker must validate the AI response and ensure its recipe ingredient list does not introduce ingredients outside the submitted set. If it cannot validate the response, return an AI/provider error rather than an unsafe or non-conforming recipe.
- Do not include budget, cooking-time, dietary-preference, meal-type, or craving filters in this first version.

### Successful response — HTTP 200

```json
{
  "status": "success",
  "recipe": {
    "title": "Chicken and Egg Skillet",
    "description": "A simple dish made from the selected ingredients.",
    "servings": 2,
    "ingredients": [
      {
        "name": "Chicken",
        "quantity": 300,
        "unit": "g"
      },
      {
        "name": "Eggs",
        "quantity": 2,
        "unit": "pieces"
      }
    ],
    "steps": [
      "Prepare the chicken.",
      "Cook the chicken thoroughly.",
      "Add the eggs and cook until done."
    ]
  },
  "message": null
}
```

Response requirements:

- `title`: non-empty string.
- `description`: concise string.
- `servings`: integer matching the requested servings.
- `ingredients`: non-empty array containing only submitted ingredients.
- Each returned ingredient has a name and a quantity/unit when the AI can reasonably specify them. The response must not imply that an unknown pantry quantity was measured.
- `steps`: non-empty ordered array of concise strings.
- No markdown fences or surrounding explanatory text.

### Insufficient ingredients response — HTTP 200

```json
{
  "status": "insufficient_ingredients",
  "recipe": null,
  "message": "The selected ingredients are not sufficient for a practical recipe."
}
```

This is a normal domain result, not a server error. It does not count toward the successful-generation quota.

## 5. Ingredient scanning

### Endpoint

`POST /scan-ingredients`

### Request schema

```json
{
  "imageBase64": "<base64-image-data>",
  "mimeType": "image/jpeg"
}
```

### Validation and behavior

- Require a non-empty Base64 image string and supported MIME type.
- Supported image MIME types: `image/jpeg`, `image/png`, and `image/webp`.
- Maximum decoded image size: 5 MiB (5 × 1024 × 1024 bytes).
- The JSON request-body limit must allow the Base64 representation of a 5 MiB image plus small JSON overhead; reject larger decoded images with HTTP 413.
- FlutterFlow should resize/compress images before sending them.
- Validate Base64 and verify that the decoded content is consistent with an allowed image type; do not trust the MIME type alone.
- Detect ingredient names only. Do not estimate quantities, units, freshness, or pantry ownership.
- Return a bounded list of candidate ingredient names with confidence estimates.
- Do not automatically add detected ingredients to Firestore or the pantry.
- The user must be able to review, edit, or remove detections and enter quantities manually in FlutterFlow.
- Image data is processed for the request and is not intentionally persisted by the Worker.

### Successful response — HTTP 200

```json
{
  "status": "success",
  "ingredients": [
    {
      "name": "Tomato",
      "normalizedName": "tomato",
      "confidence": 0.96
    },
    {
      "name": "Onion",
      "normalizedName": "onion",
      "confidence": 0.91
    }
  ]
}
```

- `name`: user-readable ingredient name.
- `normalizedName`: normalized comparison form of the name.
- `confidence`: numeric estimate from 0 through 1; it is not a guarantee of correctness.
- An empty array is valid when no ingredients can be confidently identified.

## 6. Daily recipe-generation limit

- Maximum: 5 successful recipe generations per authenticated Firebase UID per calendar day.
- Calendar day: Philippines time (`Asia/Manila`, UTC+8).
- Only successful recipe-generation responses count.
- Insufficient-ingredient results and failed provider requests do not count.
- Scanning requests do not count.
- Enforce the limit in the Worker, never in client-side code alone.
- Use a Workers KV binding named `AI_USAGE`.
- Use a per-user, per-Philippines-date key; do not store raw email addresses or ID tokens in KV.
- Store a small counter value and an expiry/TTL sufficient to cover the remainder of the usage day and a short safety window.
- Return HTTP 429 when the limit has already been reached.

**Known KV limitation:** Workers KV is eventually consistent and does not provide atomic increment/transaction semantics. A read-check-write counter can be exceeded or lose increments during concurrent requests or propagation delay. The five-per-day limit is therefore a best-effort safeguard for this small academic demonstration, not a strict abuse-proof quota. If strict concurrent enforcement becomes necessary, replace the counter implementation with an atomic storage primitive (for example, a Cloudflare Durable Object) and reassess plan availability before adopting it.

## 7. Standard error response

All non-success HTTP responses use this shape:

```json
{
  "status": "error",
  "code": "INVALID_REQUEST",
  "message": "Please check your request and try again."
}
```

| HTTP status | Code | Meaning |
|---|---|---|
| 400 | `INVALID_REQUEST` | Invalid JSON or request fields |
| 401 | `UNAUTHORIZED` | Missing, invalid, or expired Firebase ID token |
| 413 | `PAYLOAD_TOO_LARGE` | Decoded image exceeds 5 MiB or request body exceeds its configured cap |
| 429 | `DAILY_LIMIT_REACHED` | Five successful recipe generations have already been used for the day |
| 502 | `AI_PROVIDER_ERROR` | Provider unavailable, provider rejected the request, or AI output failed validation |
| 500 | `INTERNAL_ERROR` | Unexpected internal Worker failure |

Error messages must be friendly and safe for display in the app. Do not return raw provider error text.

Unknown paths should return HTTP 404. Unsupported methods should return HTTP 405 with an appropriate `Allow` header.

## 8. Worker configuration

Expected configuration (names are contract-level identifiers; exact Wrangler binding syntax is an implementation detail):

| Setting | Type | Purpose |
|---|---|---|
| `FIREBASE_PROJECT_ID` | Non-secret variable | Firebase project ID used to validate ID tokens |
| `ALLOWED_ORIGINS` | Non-secret variable | Comma-separated approved browser origins |
| `GEMINI_API_KEY` (or an explicitly chosen secret name) | Worker secret | Server-side Gemini credential |
| `AI_USAGE` | KV namespace binding | Per-user daily generation counters |

Never print secret values in logs, reports, screenshots, or terminal output. Do not introduce Firebase Cloud Functions, Firebase Cloud Storage, or a Firebase Blaze-plan dependency for this design. Firebase Authentication and Firestore remain on the Spark plan; Cloudflare services must also be checked against the account's available free-plan limits before deployment.

## 9. FlutterFlow integration responsibilities

### Recipe generation

1. Require a signed-in user.
2. Obtain the current Firebase ID token at request time.
3. Send selected pantry ingredients with quantity, unit, and quantity type.
4. Send requested servings (default 2).
5. Show a loading state while waiting.
6. Handle `success`, `insufficient_ingredients`, and standard errors separately.
7. Display the returned recipe.
8. Save to the user's cookbook only after an explicit user action.

### Ingredient scanning

1. Require a signed-in user.
2. Capture or select an image.
3. Resize/compress before Base64 encoding.
4. Send the image and MIME type with the Firebase ID token.
5. Show a loading state and handle errors.
6. Let the user review, edit, and remove detected names.
7. Let the user enter quantity information manually.
8. Add items to the pantry only after explicit confirmation.

## 10. Out of scope for version 1

- Multiple recipes in one generation request.
- Budget, cook-time, dietary, meal-type, or craving filters.
- Automatic pantry updates from image scanning.
- Automatic pantry quantity deduction when cooking.
- Community recipe publishing or shared recipe contributions.
- AI provider fallback, key rotation, or automatic retries.
- Firebase Cloud Functions or Firebase Cloud Storage.

## 11. Acceptance checklist

- [ ] Both routes require and verify a Firebase ID token.
- [ ] Invalid or expired tokens are rejected before provider calls.
- [ ] CORS allowlist works for approved browser origins; native requests without Origin still require authentication.
- [ ] Recipe request validation enforces 1–12 servings and 1–30 ingredients.
- [ ] Recipe output contains only selected ingredients and conforms to the response schema.
- [ ] Insufficient ingredients returns the documented domain response and does not increment usage.
- [ ] Scan rejects invalid MIME types, malformed Base64, and decoded images larger than 5 MiB.
- [ ] Scan returns names only and never writes to the pantry.
- [ ] Five successful generations per UID per Philippines calendar day are enforced on a best-effort KV basis.
- [ ] No automatic retry or fallback provider call occurs.
- [ ] Provider secrets are absent from FlutterFlow client configuration.
- [ ] FlutterFlow handles loading, success, insufficiency, and error states.
- [ ] Saving a generated recipe requires an explicit user action.
- [ ] Firebase Spark-plan compatibility and Cloudflare free-plan availability are verified before deployment.

---

**Implementation status (2026-12-10):** The local Worker source and Wrangler configuration now implement the two endpoints, Firebase ID-token verification, request/response validation, explicit-origin CORS handling, image validation, and best-effort KV quota. The Worker has not been deployed or tested against live Gemini requests. FlutterFlow API definitions, Firestore schema, and security rules remain unchanged.
