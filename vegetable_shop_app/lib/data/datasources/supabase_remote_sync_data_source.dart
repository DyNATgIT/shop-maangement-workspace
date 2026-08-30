import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vegetable_shop_app/domain/services/remote_sync_data_source.dart';

/// Remote sync target backed by Supabase.
///
/// Lazily resolves the client so the app can boot fully offline even before
/// Supabase is initialised. Each method throws a clear [StateError] if the
/// client is unavailable; the sync engine records those as outbox failures.
class SupabaseRemoteSyncDataSource implements RemoteSyncDataSource {
  SupabaseRemoteSyncDataSource({SupabaseClient Function()? clientGetter})
      : _clientGetter = clientGetter ?? _defaultGetter;

  final SupabaseClient Function() _clientGetter;

  static SupabaseClient _defaultGetter() => Supabase.instance.client;

  static const Map<String, String> _table = <String, String>{
    'product': 'products',
    'customer': 'customers',
    'sale': 'sales',
    'purchase': 'purchases',
    'payment': 'payments',
    'stock_adjustment': 'stock_adjustments',
  };

  SupabaseClient get _client => _clientGetter();

  @override
  Future<void> upsert(String entityType, Map<String, Object?> payload) async {
    final String? table = _table[entityType];
    if (table == null) throw StateError('Unknown entity type: $entityType');
    await _client.from(table).upsert(payload);
  }

  @override
  Future<void> delete(String entityType, String entityId) async {
    final String? table = _table[entityType];
    if (table == null) throw StateError('Unknown entity type: $entityType');
    await _client.from(table).delete().eq('id', entityId);
  }

  @override
  Future<List<RemoteEntity>> pullSince({
    required int since,
    required List<String> entityTypes,
  }) async {
    final List<RemoteEntity> out = <RemoteEntity>[];
    for (final String type in entityTypes) {
      final String? table = _table[type];
      if (table == null) continue;
      final List<Map<String, dynamic>> rows =
          await _client.from(table).select().gte('updated_at', since);
      out.addAll(rows.map((r) => RemoteEntity(entityType: type, payload: r)));
    }
    return out;
  }
}

/// Convenience type alias for readable provider signatures.
typedef SupabaseClientResolver = SupabaseClient Function();
