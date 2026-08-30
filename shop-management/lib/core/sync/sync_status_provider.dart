import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SyncStatus { idle, syncing, success, failed }

final syncStatusProvider = StateProvider<SyncStatus>((ref) => SyncStatus.idle);
final lastSyncTimeProvider = StateProvider<String>((ref) => 'Never');
final pendingSyncCountProvider = StateProvider<int>((ref) => 0);
