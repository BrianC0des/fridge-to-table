# Fridge to Table — Workspace Status

_Last updated: 2026-12-13. Keep this file current when a phase lands._

## What this project is

FlutterFlow final project (Project 04, difficulty STARTER): an app that suggests
meals from ingredients a user already has. Team of 3, academic demo scope.

- Problem: students living alone and busy families waste food and time deciding
  what to cook.
- Users: college students and busy families.

## Identifiers

| Thing | Value |
|---|---|
| FlutterFlow project | `fridgeto-table-h97glf` ("Fridge to Table") |
| Firebase project | `fridge-to-table-85f32` |
| AI Worker | `https://fridge-ai-proxy.fridgetotable-app.workers.dev` |
| Worker source (outside repo) | `/home/devchan/Work/fridge-ai-proxy` |
| Firestore backend | Firebase Auth + Firestore, Spark plan |

## App inventory (live project)

- 10 pages: SignIn, ResetPassword, Pantry, AiChef, Recipes, RecipeDetail,
  ShoppingList, Favorites, Scan, Profile.
- 2 components: EmptyState, LoadingState.
- 4 Firestore collections: `users`, `pantry_items`, `recipes`, `shopping_items`.
- 4 API endpoints: `AiRecipeProxy` and `AiScanProxy` (active), `ProxyRecipe`
  and `ProxyScan` (legacy, unused; safe to delete in the editor).
- Bottom navigation: Pantry, Recipes, Scan, Shopping, Profile.

## Architecture notes

- Auth: Firebase email/password. Ownership of Firestore docs currently uses a
  `userEmail` field (rules compare `request.auth.token.email`). A UID-based
  migration is planned but not done; existing data must be preserved.
- AI: the app never calls Gemini directly. It sends the Firebase ID token to the
  Cloudflare Worker, which verifies it and calls Gemini. Provider keys live only
  in Worker secrets (`GEMINI_KEYS`).
- AI token in the client: custom function `currentAuthToken` returns
  FlutterFlow's `currentJwtToken`. The token is sent **inside the JSON request
  body** (`idToken`) because the FlutterFlow DSL does not substitute variables
  into API header templates - it was sending the literal `Bearer <authToken>`.
- AI request body: custom function `buildAuthedRecipeRequestJson` turns
  ingredient text into
  `{servings, ingredients:[{name, quantity, unit, quantityType}], idToken}`.
- AI response parsing: `formatRecipeEnvelope` / `formatScanEnvelope` over the
  structs `AiRecipeResponse`, `AiScanResponse`, `AiRecipe`, `AiIngredient`,
  `AiScanIngredient`.
- Worker contract: `/generate-recipe` and `/scan-ingredients`, both requiring a
  Firebase ID token (accepted as `Authorization: Bearer <token>` or, because of
  the client limitation above, as `idToken` in the JSON body). Errors are
  `{status:"error", code, message}`. Daily recipe limit is 5 per UID per
  Philippines calendar day (best-effort, KV). See `handoff/handoff/API_CONTRACTS.md`.
- `ALLOWED_ORIGINS` on the Worker is currently empty: native requests work,
  browser/web-preview requests are rejected by CORS until an origin is added.

## Done (through 2026-12-13)

- Auth (sign in, create account, reset password, logout), 10 screens, bottom nav.
- Pantry: create, read, edit, delete, category filter (dropdown).
- Recipes: saved list, favorites tab, detail, favorite toggle, delete.
- Shopping list: quick add, tick off, delete.
- Favorites screen.
- AI Chef: ingredient input, "From Pantry", photo scan, generate, save to cookbook.
- Scan: photo -> detected ingredient names -> generate recipe -> save.
- Theme: green/terracotta palette, Plus Jakarta Sans, typography scale.
- Loading + empty states on list screens.
- Profile preferences persisted in app state (diet, household, notifications).
- AI calls migrated to the authenticated Worker contract; Worker deployed and
  verified (401 without token, 404 on the old path, CORS preflight 204/403).

## Known warnings / gaps

- Two FlutterFlow warnings about upload image max size (the DSL has no max-size
  property on `UploadData`).
- Two list-query advisories on the Recipes tab lists.
- R11 wiring warning: AiChefPage.GenerateRecipeButton API call uses page state
  rather than widget state (heuristic, not a runtime bug).
- Recipe detail "I cooked this meal" only shows a snackbar; it does not deduct
  pantry quantities or log a meal.
- "Add missing items to shopping list" adds the ingredients text as one item.
- Scan detections are display-only: the user cannot edit/remove individual
  items, and nothing is added to the pantry from the scan.
- Legacy direct-provider APIs and API-key app-state fields were removed from the
  live project; the typed SDK confirms no client-side provider keys.

## Next steps

1. AI recipe generation verified end-to-end in the web preview on 2026-12-14.
   Still to verify: the scan path. `ALLOWED_ORIGINS` currently includes
   `https://app.flutterflow.io` and `null` (sandboxed preview); tighten it once
   testing moves to a real deployment.
2. Wire real actions for the placeholder recipe-detail buttons (or remove them).
3. Submission docs: Project Brief, AI Build Log + reflection, contribution
   sheet, 5-8 slides, 2-3 minute demo video.
4. Optional: UID-based Firestore ownership migration (data-preserving).
5. Optional: delete the unused `ProxyRecipe`/`ProxyScan` endpoints.

## Working rules for agents

- This repo is source context only. Changes reach the app through
  `flutterflow ai run dsl/edit.dart --project-id fridgeto-table-h97glf`.
- Always dry-run first: add `--dry-run`.
- The CLI may not be on PATH; it is often at `~/.pub-cache/bin/flutterflow`.
- One person pushes at a time; coordinate to avoid overwriting each other.
- Never put provider API keys in app state, client code, or Firestore.
- `generated_code/` is gitignored but useful for layout/overflow debugging:
  `flutterflow ai codegen refresh` regenerates it.
- The typed SDK under `lib/flutterflow_project/` is refreshed automatically by a
  successful push; do not hand-edit it.
