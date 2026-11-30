import '../../../core/utils/json_utils.dart';

/// Result of one operation in a `POST /sync` answer.
class OpResult {
  const OpResult({required this.uuid, required this.status, this.orderId, this.code, this.message, this.data = const {}});

  final String uuid;

  /// `applied`, `duplicate`, `rejected` or `conflict`.
  final String status;
  final int? orderId;
  final String? code;
  final String? message;
  final Map<String, dynamic> data;

  bool get isSuccess => status == 'applied' || status == 'duplicate';
  bool get isConflict => status == 'conflict';

  factory OpResult.fromJson(Map<String, dynamic> j) => OpResult(
        uuid: asString(j['uuid']),
        status: asString(j['status'], 'rejected'),
        orderId: asIntOrNull(j['order_id']),
        code: asStringOrNull(j['code']),
        message: asStringOrNull(j['message']),
        data: asMap(j['data']),
      );
}

class CatalogDelta {
  const CatalogDelta({this.products = const [], this.deletedIds = const [], this.cursor});
  final List<Map<String, dynamic>> products;
  final List<int> deletedIds;
  final String? cursor;

  factory CatalogDelta.fromJson(Object? raw) {
    final j = asMap(raw);
    return CatalogDelta(
      products: asMapList(j['products']),
      deletedIds: asList(j['deleted_ids']).map((e) => asInt(e)).toList(),
      cursor: asStringOrNull(j['cursor']),
    );
  }
}

class VanStockLine {
  const VanStockLine(this.productId, this.qty);
  final int productId;
  final double qty;
}

/// Answer of `POST /sync` (API.md section 3).
class SyncResponse {
  const SyncResponse({
    this.serverTime,
    this.cursor,
    this.results = const [],
    this.orders = const [],
    this.removedOrderIds = const [],
    this.offers = const [],
    this.catalog,
    this.vanStock,
  });

  final DateTime? serverTime;
  final String? cursor;
  final List<OpResult> results;
  final List<Map<String, dynamic>> orders;
  final List<int> removedOrderIds;
  final List<Map<String, dynamic>> offers;
  final CatalogDelta? catalog;

  /// Null when the server did not send the field (keep the previous stock).
  final List<VanStockLine>? vanStock;

  factory SyncResponse.fromJson(Map<String, dynamic> j) => SyncResponse(
        serverTime: parseDate(j['server_time']),
        cursor: asStringOrNull(j['cursor']),
        results: asMapList(j['results']).map(OpResult.fromJson).toList(),
        orders: asMapList(j['orders']),
        removedOrderIds: asList(j['removed_order_ids']).map((e) => asInt(e)).toList(),
        offers: asMapList(j['offers']),
        catalog: j['catalog'] is Map ? CatalogDelta.fromJson(j['catalog']) : null,
        vanStock: j['van_stock'] is List
            ? asMapList(j['van_stock']).map((m) => VanStockLine(asInt(m['product_id']), asDouble(m['qty']))).toList()
            : null,
      );
}

/// Answer of `POST /tracking/batch`.
class TrackingBatchResult {
  const TrackingBatchResult({this.accepted = 0, this.duplicates = 0, this.rejected = 0, this.geofenceOrderId, this.geofenceAction, this.nextIntervalSeconds});

  final int accepted;
  final int duplicates;
  final int rejected;
  final int? geofenceOrderId;
  final String? geofenceAction;
  final int? nextIntervalSeconds;

  factory TrackingBatchResult.fromJson(Map<String, dynamic> j) {
    final g = asMapOrNull(j['geofence']);
    return TrackingBatchResult(
      accepted: asInt(j['accepted']),
      duplicates: asInt(j['duplicates']),
      rejected: asInt(j['rejected']),
      geofenceOrderId: g == null ? null : asIntOrNull(g['order_id']),
      geofenceAction: g == null ? null : asStringOrNull(g['action']),
      nextIntervalSeconds: asIntOrNull(j['next_interval_s']),
    );
  }
}

class LoginResult {
  const LoginResult({required this.token, required this.user, required this.config});
  final String token;
  final Map<String, dynamic> user;
  final Map<String, dynamic> config;
}
