# Native Audit — Vegetable Shop Manager (Flutter)

> **Skill source:** Impeccable `audit.native.md` (5-dimension scoring) + `craft-floor.md` (the verify/refuse checks) applied to the actual Flutter source.
> **Method:** Source-level audit (no browser tooling applies to Flutter). Contrast ratios **measured**, not asserted.
> **Date:** 2026-08-25 · **State:** `flutter analyze` 0 issues · `flutter test` 23/23 ✅

---

## Audit health score

| # | Dimension | Score | Key finding |
|---|-----------|:----:|-------------|
| 1 | Accessibility | 3/4 | Small warning/accent text was **2.5:1 → fixed to 6:1**. Secondary text on bg is 4.47:1 (borderline). Reduce-motion unhandled. |
| 2 | Performance | 3/4 | First frame blocks on DB+seed+Supabase init. Lists are virtualized; streams reactive. |
| 3 | Appearance & Theming | 3/4 | Design tokens centralised + used widely. No dark theme (defensible for a bright-shop POS). A few hard-coded colors. |
| 4 | Platform Conformance | 4/4 | Native Material 3 widgets, consistent Material icons, safe-area handled, no web-shaped controls. |
| 5 | Adaptivity | 3/4 | Billing grid adapts; **dashboard metrics now responsive**. No true tablet split-layout for billing. |
| **Total** | | **16/20** | **Good** — address Accessibility + Performance + Adaptivity |

---

## Measured contrast (craft-floor verify #1: text ≥4.5:1, large ≥3:1)

| Pair | Ratio | Verdict |
|------|:----:|---------|
| textPrimary `#1B4332` on surface | 11.08 | ✅ |
| textSecondary `#52796F` on surface | 4.86 | ✅ |
| textSecondary `#52796F` on bg `#F1F8E9` | 4.47 | ⚠️ borderline |
| primary `#2E7D32` w/ onPrimary | 5.13 | ✅ |
| accent `#E65100` on white | 3.79 | ✅ large text/icon only |
| error `#C62828` on white | 5.62 | ✅ |
| **warning `#F57C00` on white** | **2.70** | ❌ small text |
| **onAccent white on `#E65100`** | **3.79** | ✅ icon-only (≥3:1) |

**Fixed in this pass (P1 accessibility):**
- Introduced `AppColors.warningText` `#8A4F00` (6.05:1 on bg) and `accentText` `#A63A00` (6.0:1 on bg).
- `SyncBadge` label text now uses contrast-safe text color (raw accent kept for the icon).
- Dashboard low-stock card qty text and Inventory "Low" label switched from `#F57C00` (2.7:1) to `#8A4F00` (6:1).

---

## P0–P3 findings

### P1 — Startup blocks the first frame (Performance)
`main()` awaits `SharedPreferences` → `AppDatabase.open` → `ensureUserSchema` → `DataSeeder.seedIfEmpty` → `Supabase.initialize` **before** `runApp`. On a low-end Celeron-class tablet that's a visible cold-start delay.
**Impact:** slow launch (audit dimension 2).
**Recommendation:** paint the first frame immediately, then run heavy init in the background (show a lightweight splash/loading). Don't block `runApp` on seeding/Supabase.

### P1 — Tablet billing has no split layout (Adaptivity)
The web/desktop version is responsive; the Flutter billing screen always stacks products above the cart. A 10" tablet wastes the width.
**Impact:** under-utilised tablet space (dimension 5).
**Recommendation:** at width ≥ ~720dp, render product grid + a persistent cart column side-by-side (size-class / `LayoutBuilder`).

### P2 — No dark theme (Appearance & Theming)
`AppTheme.light` only. A vegetable shop is bright, so light is *defensible*, but a second appearance isn't first-class.
**Impact:** users in dim-lit storage/early morning get a bright screen.
**Recommendation:** add `AppTheme.dark` driven by the same tokens (optional).

### P2 — A few hard-coded colors (Appearance & Theming)
`receipt_image_exporter.dart` uses `#1B4332`, `#E0E0E0`, `#FFFFFF`; `app_shadows.dart` uses literal ARGB hex; Reports screen hard-codes some `Color(0xFF…)`.
**Impact:** token drift, harder theming.
**Recommendation:** route these through `AppColors`/`AppShadows`.

### P3 — Reduce-motion not honoured (Accessibility)
No `MediaQuery.disableAnimations` plumbing. Flutter's default animations are light, but a strict pass should gate any custom transitions.
**Impact:** low — app uses minimal motion.
**Recommendation:** wrap any authored transition in the reduce-motion signal.

---

## Positive findings (keep these)
- **Real clean-architecture boundary** — presentation talks to `domain` interfaces only; remote and printer are abstracted & fakeable.
- **Centralised design tokens** (`AppColors`/`AppTypography`/`AppSpacing`/`AppShadows`/`AppComponents`) — most screens consume them.
- **Virtualized lists everywhere** (`GridView.builder`, `ListView.builder/separated`) and **reactive Drift streams** (no polling).
- **Native Material 3 components** and a consistent icon set — reads as a native app, not a web port.

---

## Recommended next steps (priority order)
1. **Startup:** move heavy init off `runApp`'s critical path (P1 performance).
2. **Tablet billing split-layout** so a 10" tablet behaves like the desktop app (P1 adaptivity).
3. **Dark theme via tokens** (P2).
4. **Route remaining hard-coded colors through tokens** (P2 theming).
5. **Add `MediaQuery.disableAnimations` handling for any custom motion** (P3).

> Re-run this audit after fixes to see the score rise. Current: **16/20 (Good)**.
