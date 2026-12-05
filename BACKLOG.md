# StrengthMaxxing — Product & Engineering Backlog

Ordered by recommended pickup sequence: **unblock & polish the current release first**, then **quick high-clarity daily workout wins**, then **core training mechanics**, and finally **new tracking modules** (which require schema + sync additions).

---

## Tier 1 — Unblock & Polish Auth Release (`P0 / P1`)

- [x] **0. 2-Axis Theme Engine & Light Mode Overhaul (`Warm Paper Stone` + `Obsidian Glass` + `Iron Amber`)**
  - Decoupled surface themes (`AppSurfaceTheme` + `AppSemanticColors` `ThemeExtension`) from accent palettes (`AppPalette`, defaulting to **Iron Amber** alongside **Cobalt Cyan**, **Emerald Volt**, and **Royal Violet**).
  - Migrated `LiquidGlassContainer`, `GlassCard`, `VibrantText`, and ~50 screen/widget files away from hardcoded `Colors.white*` & dark modal hexes so Light (`Warm Paper Stone`) and Dark (`Obsidian Glass`) both maintain crisp contrast, plus upgraded `Hub → Appearance` with Light/Dark/System + Accent swatches.

- [ ] **1. Cloud Auth & Sync End-to-End QA**
  - Run through all 6 device + Supabase verification scenarios in [`docs/CLOUD_SYNC_QA_CHECKLIST.md`](docs/CLOUD_SYNC_QA_CHECKLIST.md) and merge `feat/supabase-auth-sync` into `main` once green.

- [ ] **2. Auth Input Polish & Password Eye Toggle** *(~15 min)*
  - Remove placeholder/guidance text inside the Email and Password inputs on `AuthLandingScreen` — only display red validation text below/on a field when the user submits invalid input.
  - Replace the `"Show"` / `"Hide"` text button in Password inputs with a standard eye icon toggle (`Icons.visibility_outlined` / `Icons.visibility_off_outlined`).

---

## Tier 2 — Quick Daily UX & Clarity Wins (`P1`)

- [ ] **3. Clearer "Increase Weight" Progressive Overload Badge** *(~30 min)*
  - **Problem:** When `SuggestionType.increase` triggers (after hitting top of rep range), the badge currently shows `↑ WEIGHT` alongside the *previous* weight × lower reset reps (e.g. `30 kg × 8`), which looks confusing without knowing the internal formula.
  - **Goal:** Make the UI unmistakably show that weight should go **up** from last time (e.g. concrete increment `32.5 kg (+2.5) × 8` or explicit `> 30 kg × 8`).

- [ ] **4. Distinct Tier Colors for Bodyweight Strength Standards** *(~20 min)*
  - In **Progress → Tab 2 (Milestones / BW Metrics)**, assign distinct, readable colors to each strength standard tier (`Beginner`, `Novice`, `Intermediate`, `Advanced`, `Elite`) so progression tiers stand out visually at a glance.

---

## Tier 3 — Core Training & Onboarding Improvements (`P2`)

- [ ] **5. Warm-Up / Feeder Sets (Excluded from Overload & Working Volume)**
  - Allow tagging or adding sets as **Warm-up (`W`)** / lightweight feeder sets during an active session.
  - Warm-up sets are saved in session history for reference, **but excluded** from `computeWeightSuggestion`, PR detection, and weekly muscle-volume set counts.

- [ ] **6. Account-Aware Profile Onboarding Flow**
  - Rethink how a user creates/completes their profile (`name`, `age`, `sex`, `height`, `weight`, `fitness goal`) now that accounts exist:
    - Auto-prefill display name from Google account metadata when available.
    - Present a clean, skippable post-sign-up setup flow (instead of burying profile setup inside `Hub → My Profile`).

- [ ] **7. Customizable Program / Weekly Muscle Volume Landmarks (`Undertrained` / `Optimal` / `Overtrained`)**
  - Advanced lifters tolerate/require very different weekly set volumes (MEV / MAV / MRV) than beginners.
  - Add experience-level presets (*Beginner*, *Intermediate*, *Advanced*) plus optional per-muscle custom set-range overrides that drive the weekly volume status badges.

---

## Tier 4 — Body Tracking Expansion (`P3 — Brainstorm & Schema`)

- [ ] **8. Bodyweight Logging Experience Redesign *(Brainstorm First)***
  - Brainstorm UX options before coding: frictionless 1-tap quick-log, moving-average trend weight vs. daily scale fluctuations, coaching feedback, and history editing.

- [ ] **9. Body Measurements & Circumference Goals**
  - Add tracking + trend charts + target goals for body part measurements (e.g. waist, chest, biceps, forearms, thighs, calves, shoulders, neck) alongside bodyweight, synced to Supabase.
