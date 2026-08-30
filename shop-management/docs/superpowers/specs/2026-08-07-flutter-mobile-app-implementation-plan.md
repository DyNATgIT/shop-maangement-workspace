# Implementation Plan: Flutter Mobile App for Shop Management

**Date**: 2026-08-07  
**Based on Design Document**: 2026-08-07-flutter-mobile-app-design.md

---

### Phase 1: Project Setup & Foundation (Week 1)

1. Create new Flutter project with Riverpod, Drift, go_router, and Supabase dependencies.
2. Set up folder structure (core, features, shared).
3. Configure Drift database with initial tables (vegetables, customers, sales, sync_queue, etc.).
4. Create base Repository pattern.
5. Set up Riverpod providers for state management.
6. Implement basic navigation structure.

---

### Phase 2: Sync Engine & Offline Support (Week 2)

1. Build `sync_queue` table and queue management logic.
2. Implement automatic background sync using connectivity listener.
3. Create Supabase client integration for push/pull.
4. Add conflict resolution (timestamp-based).
5. Build "Sync Now" functionality with status indicator.
6. Add offline queue persistence and retry logic.

---

### Phase 3: Printing Module (High Priority) (Week 3)

1. Create abstract `PrinterService`.
2. Implement `UsbPrinterService` for Android using `flutter_usb_printer`.
3. Add last-known printer memory and Settings screen for printer selection.
4. Implement receipt generation (text + image export).
5. Add one-tap printing flow with clear error handling and guidance.
6. Add image/PDF export for iOS and fallback scenarios.

---

### Phase 4: Core Features – Billing & Dashboard (Week 4–5)

1. Build Billing screen (fast, simple, supports all units).
2. Implement bill creation with local number generation.
3. Add Dashboard with today’s sales, low stock, and recent bills.
4. Connect Billing to local database and sync queue.
5. Add basic role-based restrictions (Staff mode).

---

### Phase 5: Customers, Inventory, Purchases & Payments (Week 6–7)

1. Customer list, add/edit, payment recording.
2. Inventory view with stock editing.
3. Purchase entry.
4. Payment recording.
5. Connect all features to local database and sync engine.

---

### Phase 6: Polish, Testing & Platform Support (Week 8)

1. Add responsive UI for phones and tablets.
2. Platform-aware printing (Android USB vs iOS image export).
3. Write unit tests for core logic (sync, repositories).
4. Write widget tests for Billing and Printing flows.
5. Final error handling and user feedback improvements.
6. Prepare for internal testing on Android device.

---

### Deliverables

- Fully functional offline-first Flutter app
- Automatic background sync with Supabase
- One-tap USB thermal printing on Android
- Image export fallback on all platforms
- Core daily operations (Billing, Dashboard, Customers, Inventory, Purchases, Payments)
- Clean, maintainable architecture ready for future feature expansion

---

### Notes

- Printing module will be built defensively so it can be properly tested and refined once the physical TVS RP 3200 Lite printer is available.
- The implementation will follow the approved design document strictly.