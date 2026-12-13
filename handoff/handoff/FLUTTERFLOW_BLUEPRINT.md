# FlutterFlow Implementation Blueprint

## 1. Navigation

Use authenticated and unauthenticated route guards.

### Unauthenticated

`AuthPage`

### Authenticated shell

`PantryPage`, `RecipesPage`, `ScanPage`, `ShoppingListPage`, `ProfilePage`

### Full-screen routes

`AiChefPage`, `RecipeDetailPage`

Use route parameters rather than global state for durable identifiers:

- `RecipeDetailPage.recipeId`
- `AiChefPage.source` (`pantry` or `scan`)

## 2. State

### App State

- `pendingDetectedIngredients`: JSON list
- `chefSelectedIngredientIds`: string list
- `chefFilters`: JSON

Clear these after a successful save or generation.

### Page State

- Search strings
- Active category/tab
- Form input
- Camera/upload state
- Loading and error messages
- Local checkbox state before confirmation

### Backend state

Pantry items, shopping items, recipes, favorites, user preferences, and uploaded images must not depend on App State.

## 3. Component inputs and outputs

### PantryItemCard

Inputs: pantry record. Outputs: `onEdit`, `onDelete`.

Display text category labels rather than ingredient icons.

### IngredientTextChip

Inputs: name, selected/removable state. Output: `onRemove` or `onToggle`.

### RecipeCard

Inputs: recipe, match ratio, favorite state. Outputs: `onOpen`, `onFavorite`.

### ShoppingListRow

Inputs: shopping record. Outputs: `onToggleComplete`, `onDelete`.

Completion and deletion must be separate controls.

### RecipeIngredientRow

Inputs: recipe ingredient, matched pantry item, available quantity. Output: optional selection change.

## 4. Core workflows

### Add pantry item

1. Validate name, numeric amount, and unit.
2. Normalize name on the server.
3. Check for an existing matching user item.
4. Merge quantity when units are compatible, otherwise create a separate record.
5. Refresh the pantry query.

### Add missing ingredients

1. Calculate missing quantity server-side.
2. Upsert by user, normalized name, unit, and incomplete status.
3. Merge quantities when compatible.
4. Navigate to the shopping list only after success.

### Mark meal cooked

1. Show confirmation listing deductions.
2. Call a transactional server function.
3. Lock relevant pantry rows.
4. Deduct quantities.
5. Remove zero-quantity records or mark them depleted.
6. Reject insufficient quantities and return a readable conflict.
7. Log the cooked meal.
8. Refresh pantry data.

### Scan image

1. Request permission.
2. Capture or select an image.
3. Compress to a practical upload size.
4. Upload to a private storage bucket.
5. Obtain a short-lived signed URL or pass storage path to the Edge Function.
6. Validate detection output.
7. Allow users to edit results before saving.

## 5. Suggested custom actions

- `normalizeIngredientName`
- `calculatePantryMatch`
- `mergeShoppingItem`
- `parseDetectedIngredients`
- `parseGeneratedRecipes`
- `nativeShareRecipe`

Prefer server functions for normalization, merging, AI parsing, and pantry deduction when consistency or security matters.

## 6. Design mapping

- Root Scaffold background: `#FBFBFA`
- Cards: white, 16–20 radius, subtle shadow
- Primary buttons: `#2E7D32`
- Secondary emphasis: `#E65100`
- Floating navigation: white pill with raised terracotta scan action
- Plus Jakarta Sans through FlutterFlow theme
- Body content maximum horizontal padding: 20–24px
- Touch targets: minimum 44×44 logical pixels
- Scrolling pages: 100–120px bottom padding

## 7. Custom-code warning

A static camera capture plus server detection can be built with FlutterFlow's media picker and API calls. A real-time detection overlay inside the live viewfinder will likely require a Custom Widget and native camera/ML integration. Build static capture first.
