# Supabase Edge Functions

All third-party API lookups, open-weight Vision/LLM inference, and privileged account deletion run strictly inside Deno/TypeScript Edge Functions so secrets never ship in the Flutter binary.

Implemented functions:
- `exercise-sync/` — wger REST API v2 catalog sync & muscle metadata normalizer
- `lookup-food/` — Open Food Facts barcode lookup (verifies JSON `status`, normalizes kJ/kcal and per-100g vs per-serving) + USDA FoodData Central text query fallback
- `analyze-meal-photo/` — Downloads authenticated athlete meal photos from private Supabase Storage (`meal-photos`) and returns structured Vision LLM ingredient + gram estimates
- `delete-account/` — Verifies caller JWT, purges private `meal-photos` Storage files, and deletes the `auth.users` account (cascading all user rows via PostgreSQL foreign keys)
