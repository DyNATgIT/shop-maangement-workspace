# Sync Engine Design

**Date**: 2026-08-07

## Core Components

1. **SyncQueueRepository**
   - Add change to queue
   - Get pending changes (batched)
   - Mark as synced / increment retry

2. **SyncService**
   - Push changes to Supabase
   - Pull latest data from Supabase
   - Handle conflicts (timestamp-based)

3. **ConnectivityListener**
   - Listen to network changes
   - Trigger background sync when online

4. **SyncStatusProvider** (Riverpod)
   - Expose current sync status to UI
   - "Syncing", "Last synced: x min ago", "Sync failed"

## Flow

- Every write → Save to Drift + Add to sync_queue
- When online → Process queue in small batches (10-20 items)
- Retry failed items up to 3 times
- After 3 failures → Show manual retry option

## Conflict Resolution

- Last write wins (based on timestamp)
- Simple and reliable for this use case

This design ensures automatic sync while keeping the app responsive.