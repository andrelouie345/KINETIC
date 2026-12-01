# Athletic Performance

Open-source mobile fitness & athletic performance platform built with **Flutter**, **Riverpod**, **Drift (offline-first SQLite)**, and **Supabase (PostgreSQL + RLS + Storage + Deno Edge Functions)**.

## Features Implemented (Phases 1–6)

- **Offline-First Sync, Guest Migration & Performance Hardening:** Resilient dependency-ordered background sync queue (`profiles` → `workouts` → `workout_sets` → `saved_meals` → `meal_logs` → `user_skill_progress`) with exponential backoff retries, UTC `updated_at` Last-Write-Wins (LWW) conflict resolution, automatic Guest-to-Authenticated migration claiming `'local-athlete'` Drift rows on sign-up, subtle AppBar sync status indicator, bounded LRU SVG Muscle Heatmap memoization + `RepaintBoundary` isolation, local pre-caching for B&W athlete photos and 2-frame exercise demos, and graceful Edge Function fallbacks (unrecognized barcode, blurry/low-confidence meal photo, HTTP 429 rate limits, and offline states).
- **Landing, Auth & 3-Step Onboarding:** Full-bleed monochrome Kinetic Landing Screen, Email/Password + Google/Apple Sign-In (`supabase_flutter`) + offline Guest flow, and a 3-step onboarding wizard (Primary Goal, Available Equipment, Preferred `kg`/`lb` Units) persisted immediately to Drift and Supabase `profiles`.
- **Unified Settings & Profile Hub:** Top-right profile avatar button opening a 5-section hub covering Athlete Profile (name, avatar, goal, biometrics, global `kg`/`lb` toggle), Training Preferences (default gear, injury flags, rest timer, audio/haptics), Appearance (Dark/Light + Accent Studio), Health & Sync (HealthKit/Health Connect + last Drift-to-Supabase sync timestamp), and Account & Privacy (CSV/JSON export, Sign In/Out, 1-tap Delete Account).
- **Foundation & Kinetic Editorial Theme:** Obsidian (`#0A0A0A` / `#00E676`) & Concrete (`#F4F5F4` / `#00A854`) Material 3 themes with runtime-extensible `AppColorsExtension`, Plus Jakarta Sans + Inter typography, Drift offline SQLite mirror, and Supabase Auth.
- **Workout Engine, Active Player & UX Polish:** Goal-based workout generator defaulting to 8–10 proven `foundation` staples per category (`Lean`, `Athletic`, `Calisthenics`, `MMA`) with optional `Pro Tier`, 5-second Pre-Workout Readiness Check with Recovery Mode, collapsible 3-Minute Dynamic Warm-Up matched to the day's muscles, lightweight 2-frame `AnimatedSwitcher` exercise demo viewer with 3-line Form Cues (Setup, Execution, Breathing), 1-tap same-muscle Swap Exercise, auto-rest countdown, MMA/HIIT 3- & 5-minute round timer, Workout History & Calendar View with 1-tap Muscle Heatmap re-share, canonical-`kg` global `kg`/`lb` conversion, and Kinetic Editorial empty states.
- **Famous Athlete Profiles:** Searchable athlete hub with `cached_network_image` high-contrast B&W `ColorFilter` athlete photos + offline Kinetic monogram fallback, Signal Green discipline tags, Reality Scaler (`Rookie` 65% / `Amateur` 85% / `Pro` 100%), and optional athlete fueling splits.
- **Smart Macro Tracker & Fuel-to-Train Bridge:** Supabase Edge Functions for Open Food Facts barcode lookups + USDA FoodData Central text queries (`lookup-food`) and private Storage + Vision LLM meal analysis (`analyze-meal-photo`), `mobile_scanner` barcode scanner, `image_picker` meal snap, 2-second Quick-Tweak portion sliders, 1-tap "Save to My Local Meals", and dynamic Fuel-to-Train carb/calorie adjustments.
- **Muscle Heatmap Share Card & Retention:** Normalized `primary=1.0 / secondary=0.5` muscle load calculator, front-and-back dynamic-accent SVG silhouettes (`flutter_svg`) with thin technical callout lines, Solid Dark Card vs. Transparent Sticker Overlay PNG export (`RepaintBoundary` + `share_plus`), Forgiving Streaks with 1-tap "Missed Today" rescheduler, Apple HealthKit / Android Health Connect (`health`) opt-in toggles, dependency-ordered offline sync, CSV/JSON data export, and 1-tap account deletion (`delete-account` Edge Function).
- **Discipline Skill Trees & Dynamic Accent Studio:** Calisthenics & MMA visual node progression trees (`skill_nodes` & `user_skill_progress` with Drift offline sync) that auto-unlock the next tier on target reps/hold times during active workouts, plus a Theme & Accent Studio swapping Signal Green, Kinetic Orange, Electric Blue, and Crimson reactively across UI chrome, charts, and Muscle Heatmap SVGs.

## Monorepo Layout

```text
/
├── app/                     # Flutter mobile client (Android & iOS)
├── supabase/
│   ├── migrations/          # Ordered PostgreSQL schema, RLS, and Storage policies
│   ├── functions/           # Deno/TypeScript Edge Functions (exercise-sync, lookup-food, analyze-meal-photo, delete-account)
│   ├── config.toml          # Local Supabase configuration
│   └── seed.sql             # wger-aligned exercises & athlete blueprints
└── .github/workflows/       # Automated CI checks for Flutter & Supabase
```

## Local Development

### Flutter Client

```bash
cd app
flutter pub get
dart run build_runner build
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Running without `--dart-define` boots cleanly in **offline-first local mode** backed by Drift SQLite.

### Supabase Backend

```bash
supabase start
supabase db reset
```
