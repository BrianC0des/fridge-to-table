# Master Prompt for the FlutterFlow AI Agent

You are rebuilding an existing mobile prototype as a production-ready FlutterFlow app for iOS and Android.

## Product

**Name:** Fridge to Table

Users track food in their pantry, scan ingredients, generate realistic recipes from what they own, save recipes, manage a shopping list, and deduct ingredients after cooking.

Use the included React prototype and image assets only as visual and interaction references. Do not use a WebView. Do not perform a literal JSX-to-Dart translation. Rebuild the product with native FlutterFlow widgets and reusable components.

## Required routes

- AuthPage
- PantryPage
- ScanPage
- AiChefPage
- RecipesPage
- RecipeDetailPage
- ShoppingListPage
- ProfilePage

Use a persistent floating bottom bar with Pantry, Recipes, a raised center Scan action, Shopping, and Profile. Hide it on AuthPage and RecipeDetailPage.

## Required reusable components

- AppTopBar
- FloatingBottomNavigation
- SearchField
- FilterChipGroup
- PantryItemCard
- IngredientTextChip
- RecipeCard
- ShoppingListRow
- RecipeIngredientRow
- InstructionStepCard
- EmptyState
- LoadingRecipeCard
- AddIngredientBottomSheet
- ConfirmationBottomSheet

Do not create ingredient-specific emoji or image icons. Ingredients are arbitrary user data. Represent them using names, categories, quantities, and freshness indicators.

## Backend

Use Supabase with the included `DATA_SCHEMA.sql`, Supabase Auth, and Supabase Storage. All durable user records must live in the backend. Use App State only for temporary cross-page values such as scan results and pending recipe-generation filters.

Never put an AI provider secret in FlutterFlow client code. Ingredient detection and recipe generation must run through authenticated Supabase Edge Functions or another secure server.

## Required behavior

### Authentication

- Email/password sign in and account creation
- Password reset
- Google and Apple only after provider configuration
- Input validation, loading state, and readable errors

### Pantry

- Query only the current user's records
- Search and category filters
- Add, edit, and delete ingredients
- Store decimal quantities, units, categories, and expiration dates
- Empty state with Add Ingredient and Scan Fridge

### Scanner

- Camera and gallery source
- Upload image securely
- Call the ingredient-detection function
- Display editable/removable text chips
- Allow manual additions
- Confirm detected items into the pantry
- Handle permissions, upload progress, malformed responses, and retries

### AI Chef

- Accept pantry or scan ingredients
- Allow ingredient removal and addition
- Filters for time, dietary preference, and meal type
- Optional craving field
- Call the secure recipe-generation function
- Validate the structured response before saving or displaying
- Include skeleton, error, retry, and empty states

### Recipes

- Saved and Favorites tabs must genuinely filter records
- Search must visibly filter by title and ingredients
- Favorite changes must persist
- Show cook time, pantry match, difficulty, and calories

### Recipe detail

- Ingredients and Step-by-Step tabs
- Calculate missing ingredients using normalized names
- Add missing ingredients to shopping without duplicates
- Share using the native share action
- Confirm before marking as cooked
- Deduct quantities transactionally and never allow negative quantities

### Shopping

- Group by category
- Check/uncheck items
- Separate delete control from the completion checkbox
- Quick add
- Clear completed with confirmation
- Persist every mutation

### Profile

- Dietary preferences
- Household size
- Notification preference
- Sign out

## UX rules

- Every button must have an immediate and understandable result.
- Do not use placeholder buttons or “coming soon” actions.
- Do not make decorative surfaces look interactive.
- Disable submissions when required data is missing.
- Show progress for asynchronous work.
- Show success and failure feedback.
- Use at least 100px bottom padding on scrolling pages.
- Meet WCAG AA contrast.
- Support iPhone SE width through large Android devices.
- Respect safe areas and keyboard insets.

## Before implementation

Return:

1. Proposed FlutterFlow page tree
2. Reusable component tree
3. Backend table and relationship review
4. App State and Page State plan
5. API/provider requirements
6. Custom Actions or Custom Widgets that will be needed

## After implementation

Return:

1. Created pages and components
2. Database migrations and security policies
3. API calls and server functions
4. Custom code
5. Environment variables
6. Test results
7. Explicit list of mocked or incomplete behavior

Do not claim camera detection, AI generation, authentication, persistence, or pantry deduction works unless it is connected and tested.
