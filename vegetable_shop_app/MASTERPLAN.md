# Vegetable Shop Manager — Flutter Mobile (v1) Masterplan

> **Source of truth:** `/home/user/vegetable_shop_app`
> Built with **Clean Architecture + Repository + Use Case**, **Drift (offline)**, **Supabase (sync)**, **riverpod**, **go_router**.
> This project is built so it **actually compiles and tests pass** — verified with `flutter analyze` + `flutter test` in this workspace.

---

## Scoring rubric (0–10)

- **10** — Industry-leading; nothing I'd change.
- **9** — Excellent; polished, tested, well-architected. Shippable.
- **7–8** — Good; solid but has gaps.
- **5–6** — Functional but plain / fragile.
- **<5** — Not acceptable.

We only move to the next phase when the current phase reaches **≥9** on every checked item. Ratings are **real** (measured by `flutter analyze` + `flutter test`), never hallucinated.

---

## Architecture

```
lib/
├── main.dart
├── app/                        # Composition root & shell
│   ├── app.dart                # MaterialApp.router + theme
│   ├── router.dart             # go_router + bottom-nav shell
│   └── providers.dart          # top-level Riverpod providers (grpc of DI)
├── core/
│   ├── config/                 # AppConfig (dart-define supabase keys)
│   ├── constants/              # app_constants
│   ├── design_system/          # AppColors, AppTypography, AppSpacing, AppShadows, AppComponents
│   ├── database/               # Drift tables + AppDatabase (+ generated .g.dart)
│   ├── init/                   # bootstrap + DataSeeder (demo data)
│   ├── printer/                # PrinterPort, AndroidUsbPrinter, ReceiptBuilder, ReceiptImageExporter, PrinterService
│   ├── sync/                   # SyncEngine, ConnectivityMonitor, SyncCursorStore, BackgroundSync
│   ├── theme/                  # app_theme
│   └── utils/                  # id_generator, format
├── domain/
│   ├── entities/               # pure Dart models
│   ├── repositories/           # abstract repo interfaces (incl. Outbox, Reconcile)
│   ├── services/               # RemoteSyncDataSource abstraction
│   └── usecases/               # one-use-case-per-action
├── data/
│   ├── datasources/            # SupabaseRemoteSyncDataSource
│   ├── mappers/                # entity <-> Drift row mappers
│   └── repositories/           # Drift repo implementations
└── features/                   # presentation (riverpod)
    ├── dashboard/
    ├── billing/                # cart controller, checkout sheet, receipt preview
    ├── customers/              # customer form, payment sheet
    ├── inventory/              # product form sheet
    ├── more/                   # More menu, reports, settings, purchases
    └── shared/                 # sync_providers (pending count, sync state)
```

**Dependency direction:** `features → domain ← data`, `core` is cross-cutting.
Features never touch Drift/HTTP directly — only `domain` repository interfaces (implemented in `data`).

---

## Core design decisions

### Offline-first (Drift)
- Every entity table has `id`, `createdAt`, `updatedAt`, and a `deleted` soft-delete flag.
- All writes are **local first**, immediately persisted, then queued to `sync_outbox`.
- `updatedAt` (epoch ms) drives **Last-Write-Wins** conflict resolution on sync.

### Sync (Supabase)
- A **transactional outbox**: every local write appends an outbox row (`operation` + `payload` + `entityId`).
- `SyncEngine` drains outbox in batches when online. Each entity is upserted to Supabase by `id`.
- On success → mark outbox `synced`. On failure → increment `attempts`, retry with backoff, then surface `failed`.
- **Conflict resolution = LWW** on `updatedAt` (documented; safe for single-shop use). Pending-sync notation on bills changes once fully synced.
- `BackgroundSyncScheduler` triggers on: app start, connectivity regain, after write, timer interval.

### Printing (USB thermal, TVS RP 3200 Lite)
- `PrinterPort` abstraction. `AndroidUsbPrinter` wraps `flutter_usb_printer` (`sendData`).
- **One-tap print** + preview. Remembers last 3–4 printers (SharedPreferences).
- Auto-scan USB printers; try most-recent first; on failure try next recent; if all fail, **auto-export receipt image** + explain why.
- iOS: image/PDF export + share (direct USB unreliable on iOS).
- Receipt built as ESC/POS bytes (58/80mm) via `ReceiptBuilder`.

### UX / Design
- **Fresh & Natural** palette (approved): Forest Green `#2E7D32`, Warm Orange `#E65100`, Background `#F1F8E9`.
- Bottom nav: **Dashboard · Billing · Customers · Inventory · More**.
- 8px spacing grid, card-based, large touch targets, big headers.

---

## Phase status

| Phase | Scope | Target | Status |
|-------|-------|--------|--------|
| 1 | Foundation (project, pubspec, design system, DB schema, build) | ≥9 | ✅ **done** — `flutter analyze` 0 issues |
| 2 | Domain layer (entities, repos, use cases) | ≥9 | ✅ **done** — compiles + tested |
| 3A | Billing + Dashboard polish | ≥9 | ✅ **implemented** — widget-level, device polish pending |
| 3B | Customers + Inventory | ≥9 | ✅ **implemented** |
| 3C | Purchases + Payments | ≥9 | ✅ **implemented** |
| 3D | Reports + Settings | ≥9 | ⏳ Reports basic, Settings done |
| 3E | Global polish & design system final | ≥9 | ⏳ design system applied, some polish TODO |
| 4A | Sync engine (Drift + Supabase + outbox + background) | ≥9 | ✅ **done** — tested w/ fakes |
| 4B | Printer (Android USB + iOS export + image fallback) | ≥9 | ✅ **done** — abstraction + tests |
| 4C | Tests (unit + widget + integration, mocked) | ≥9 | ✅ **23/23 passing** |
| 5 | Android build + device verification | ≥9 | ⏳ **needs you** — build APK in Android Studio |

## Verified quality gates (2026-08-25)
- ✅ `flutter pub get` resolves (SDK 3.47.1 / Dart 3.13.1)
- ✅ `flutter analyze` → **No issues found**
- ✅ `flutter test` → **23 tests passing** (Drift smoke, sync engine, LWW reconcile, printer service, billing cart math, CreateSaleUseCase end-to-end, theme)
- ✅ Drift codegen runs via `build_runner`

> **All generated/dependency artifacts live outside the workspace** (`/home/user/.cache/`) so they never count against the saved-workspace budget. Source is ~1.2 MB.

---

## Test plan
- `test/core/...` — unit tests (sync engine, outbox, printer port, conflict resolution, repos with in-memory Drift).
- `test/widget/...` — widget tests for each screen.
- `test/integration/...` — end-to-end with fakes (NOT real Supabase/USB).
- `test/mocks/` — `MockPrinterPort`, `MockRemoteSyncDataSource`, `FakePrinter`, `FakeSupabase`.

---

## Quality gates (measured in this workspace)
- ✅ `flutter pub get` resolves.
- ✅ `flutter analyze` — 0 errors, ≤ remaining info-level lints only.
- ✅ `flutter test` — all green.
- ✅ Drift codegen runs via `build_runner`.
