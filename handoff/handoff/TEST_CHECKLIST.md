# Acceptance Test Checklist

## Authentication

- [ ] Invalid email is rejected before submission.
- [ ] Wrong credentials show a readable error.
- [ ] Password reset sends a real request.
- [ ] Successful sign-in enters the authenticated shell.
- [ ] Sign-out clears the session and protected pages cannot be reopened.

## Pantry

- [ ] Add, edit, delete, search, and category filters work.
- [ ] Required fields disable submission.
- [ ] Decimal quantities and units persist.
- [ ] Data remains after restart and on another signed-in device.
- [ ] Empty state actions work.
- [ ] No ingredient-specific emoji/image system remains.

## Scanner

- [ ] Permission denied state explains how to recover.
- [ ] Camera and gallery both upload successfully.
- [ ] Loading and retry states work.
- [ ] Detected text chips can be edited and removed.
- [ ] Manual ingredients can be added.
- [ ] Nothing enters the pantry before user confirmation.

## AI Chef

- [ ] Time, diet, and meal filters change the request.
- [ ] Removed ingredients are excluded.
- [ ] Loading skeleton appears during the request.
- [ ] Server and malformed-response errors are recoverable.
- [ ] Generated recipe data passes validation.

## Recipes

- [ ] Search changes the displayed list.
- [ ] Saved and Favorite tabs query/filter correctly.
- [ ] Favorite status persists.
- [ ] Every card opens the matching recipe.
- [ ] Empty states contain working recovery actions.

## Recipe detail

- [ ] Ingredient and instruction tabs work.
- [ ] Pantry matching handles aliases and units.
- [ ] Missing items are added without duplicates.
- [ ] Native share opens.
- [ ] Cook confirmation lists deductions.
- [ ] Deduction is transactional and cannot produce negatives.
- [ ] Pantry refreshes after cooking.

## Shopping

- [ ] Completion and deletion are separate controls.
- [ ] Quick add persists.
- [ ] Category grouping is correct.
- [ ] Progress updates after every mutation.
- [ ] Clear completed asks for confirmation and only removes completed records.

## Profile and quality

- [ ] Preferences persist.
- [ ] Loading, error, empty, and success states are present.
- [ ] No visible button is decorative or a placeholder.
- [ ] Touch targets are at least 44×44.
- [ ] Text meets WCAG AA contrast.
- [ ] Bottom navigation never obscures content.
- [ ] Keyboard does not cover active inputs.
- [ ] Tested on compact iOS and large Android sizes.
