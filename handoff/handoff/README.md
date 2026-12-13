# Fridge to Table — FlutterFlow AI Handoff

This package contains the complete React prototype and the implementation documentation needed to rebuild it as a native FlutterFlow application.

## Important

The React code is a visual and behavioral reference. Do not embed it in a WebView and do not attempt a literal JSX-to-Dart conversion. Rebuild each screen with native FlutterFlow widgets, components, actions, backend queries, and API calls.

## Package contents

- `src/` — interactive React prototype
- `public/images/` — local food photography used by the prototype
- `package.json`, `vite.config.ts`, `index.html` — prototype runtime configuration
- `handoff/AI_AGENT_PROMPT.md` — master prompt to send to a FlutterFlow AI agent
- `handoff/FLUTTERFLOW_BLUEPRINT.md` — page, component, state, and workflow specification
- `handoff/DATA_SCHEMA.sql` — recommended Supabase schema and row-level security
- `handoff/API_CONTRACTS.md` — secure ingredient detection and recipe generation contracts
- `handoff/TEST_CHECKLIST.md` — functional acceptance checklist

## Recommended build sequence

1. Configure the theme and reusable components.
2. Connect Supabase and authentication.
3. Apply the schema and security policies.
4. Build navigation and static screens.
5. Add pantry and shopping-list CRUD.
6. Add recipes, favorites, and pantry matching.
7. Add transactional pantry deduction.
8. Add camera/gallery upload and ingredient detection.
9. Add AI recipe generation through secure server functions.
10. Test all loading, empty, error, permission, and offline states.

## Design tokens

- Primary: `#2E7D32`
- Terracotta: `#E65100`
- App background: `#FBFBFA`
- Card surface: `#FFFFFF`
- Primary text: `#1E293B`
- Secondary text: `#64748B`
- Success: `#10B981`
- Danger: `#EF4444`
- Border: `#E8ECE7`
- Font: Plus Jakarta Sans
- Card radius: 16–20px
- Input radius: 12–15px
- Scroll bottom padding: at least 100px

## Product rule

Every visible button must navigate, open a real sheet/dialog, change visible state, or perform a real data operation. Do not ship placeholder controls.
