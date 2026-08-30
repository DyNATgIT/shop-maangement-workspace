# Design Document: Flutter Mobile App for Shop Management

**Date**: 2026-08-07  
**Project**: Vegetable Shop Manager – Flutter Mobile Companion App  
**Goal**: Build a reliable, offline-first Flutter app with automatic sync and strong printing support that can eventually achieve full feature parity with the existing React + Electron system.

---

### 1. High-Level Architecture

- **Local Database**: Drift (SQLite) — Primary storage for maximum offline reliability.
- **Remote Backend**: Supabase — Used for multi-device sync.
- **Sync Engine**: Local change queue + automatic background sync in small batches when online.
- **State Management**: Riverpod with clear separation between UI and business logic.
- **Printing Module**: Dedicated `PrinterService` with platform-aware behavior.
- **Navigation**: `go_router`.
- **Architecture Style**: Clean Architecture + Feature-first folder structure.

**Core Principle**: The app must feel fast and fully functional while offline, with sync happening quietly in the background.

---

### 2. Sync Strategy

- Every create/update/delete is saved locally first.
- Changes are added to a `sync_queue` table.
- When the device is online, the app processes the queue in small batches automatically.
- Failed syncs are retried a few times, then shown to the user for manual retry.
- Conflict handling uses timestamp-based resolution (last write wins).
- User sees a non-intrusive sync status indicator.

---

### 3. Printing Module (High Priority)

- **Android**: One-tap USB thermal printing using the last known printer.
- **iOS**: Image/PDF export + share as the primary method.
- **Both Platforms**: Image export available as a reliable fallback.
- Clear error messages + step-by-step guidance when USB printing fails.
- Printer selection available in Settings.
- Receipt generation is separated from actual printing for flexibility.

---

### 4. Version 1 Feature Scope (Focused Start)

**Included in v1**:
- Billing (fast & simple, supports all units, discounts, payment modes)
- USB Thermal Printing (one-tap on Android)
- Dashboard (today’s sales, low stock, recent bills)
- Customers (view, add/edit, record payments)
- Inventory view + basic editing
- Purchases and Payments
- Offline mode with full functionality
- Automatic background sync
- Role support (Staff restrictions)

**Deferred to later versions**:
- Advanced Reports
- Wastage / detailed stock adjustments
- Supplier management
- Complex settings

---

### 5. Data & Validation

- All major entities are editable in v1.
- Validation starts basic but the architecture allows stricter validation to be added later.
- Bill numbers are generated locally while offline.

---

### 6. Cross-Platform Considerations

- The app will run on Android phones, Android tablets, and iOS devices.
- Printing behavior adapts to platform capabilities.
- UI will be responsive for both phone and tablet use.
- Sync and offline behavior remains consistent across platforms.

---

### 7. Error Handling & User Experience

- Centralized error handling with user-friendly messages.
- Non-intrusive sync status.
- Clear guidance when printing fails.
- App never blocks the user from working while offline.

---

### 8. Testing Strategy

- Unit tests for core logic (sync engine, repositories, use cases).
- Widget tests for critical screens (Billing, Printing flow).
- Printing module built defensively so it can be properly tested once the physical printer is available.

---

### 9. Technology Stack

| Area | Technology |
|------|------------|
| Database | Drift (SQLite) |
| State Management | Riverpod |
| Navigation | go_router |
| Sync | Supabase + Local Queue |
| Printing | flutter_usb_printer + custom service |
| Architecture | Clean + Feature-first |

---

### 10. Additional Requirements

- Receipt generation must support saving as an image (for gallery/POS app fallback).
- The app must work reliably on Android and iOS.
- Printing should be one-tap on Android using the last known printer.
- When printing fails, show a clear error message and step-by-step guidance.
- The app must support both offline usage and automatic background sync.