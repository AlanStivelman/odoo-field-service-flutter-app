import 'package:drift/drift.dart';

/// Orders: the full server JSON plus indexed columns for the lists.
///
/// `state` is the effective state (server state with my pending transitions applied), `serverState` what the
/// server last told us. Offers (open jobs I may accept) are rows with `assigned = false`.
@DataClassName('OrderRow')
@TableIndex(name: 'orders_state', columns: {#state})
@TableIndex(name: 'orders_scheduled', columns: {#scheduledStart})
class Orders extends Table {
  /// Server id. Negative ids are orders created offline that the server has not confirmed yet.
  IntColumn get id => integer()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get state => text()();
  TextColumn get serverState => text()();
  DateTimeColumn get scheduledStart => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();

  /// True for my orders, false for open offers.
  BoolColumn get assigned => boolean().withDefault(const Constant(true))();
  BoolColumn get claimPending => boolean().withDefault(const Constant(false))();

  /// The server says the order is no longer mine; it stays visible while local operations are pending.
  BoolColumn get removed => boolean().withDefault(const Constant(false))();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get distanceKm => real().nullable()();

  /// Full order JSON as received from the server (with local overlays for notes and invoice).
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MaterialRow')
@TableIndex(name: 'materials_order', columns: {#orderId})
class OrderMaterials extends Table {
  TextColumn get uuid => text()();
  IntColumn get orderId => integer()();
  IntColumn get serverId => integer().nullable()();
  IntColumn get productId => integer()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get defaultCode => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().withDefault(const Constant(''))();
  RealColumn get qty => real().withDefault(const Constant(1))();
  TextColumn get uom => text().withDefault(const Constant(''))();
  RealColumn get unitPrice => real().withDefault(const Constant(0))();
  BoolColumn get billable => boolean().withDefault(const Constant(true))();
  TextColumn get note => text().withDefault(const Constant(''))();
  BoolColumn get consumed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}

@DataClassName('PhotoRow')
@TableIndex(name: 'photos_order', columns: {#orderId})
class OrderPhotos extends Table {
  TextColumn get uuid => text()();
  IntColumn get orderId => integer()();
  IntColumn get serverId => integer().nullable()();
  TextColumn get kind => text().withDefault(const Constant('other'))();
  TextColumn get caption => text().withDefault(const Constant(''))();
  DateTimeColumn get takenAt => dateTime().nullable()();
  TextColumn get thumbUrl => text().withDefault(const Constant(''))();
  TextColumn get url => text().withDefault(const Constant(''))();

  /// Local compressed JPEG (photos taken on this device).
  TextColumn get filePath => text().nullable()();

  /// `pending`, `sending`, `uploaded`, `failed`.
  TextColumn get uploadState => text().withDefault(const Constant('uploaded'))();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  @override
  Set<Column> get primaryKey => {uuid};
}

@DataClassName('SignatureRow')
class OrderSignatures extends Table {
  IntColumn get orderId => integer()();
  TextColumn get signerName => text().withDefault(const Constant(''))();
  DateTimeColumn get signedAt => dateTime().nullable()();
  TextColumn get url => text().withDefault(const Constant(''))();

  /// Local PNG (signatures captured on this device).
  TextColumn get filePath => text().nullable()();
  TextColumn get uploadState => text().withDefault(const Constant('uploaded'))();

  @override
  Set<Column> get primaryKey => {orderId};
}

@DataClassName('ChecklistRow')
class OrderChecklist extends Table {
  IntColumn get orderId => integer()();
  IntColumn get itemId => integer()();
  TextColumn get name => text().withDefault(const Constant(''))();
  BoolColumn get required => boolean().withDefault(const Constant(false))();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {orderId, itemId};
}

@DataClassName('TimeLogRow')
@TableIndex(name: 'timelogs_order', columns: {#orderId})
class OrderTimeLogs extends Table {
  TextColumn get uuid => text()();
  IntColumn get orderId => integer()();
  TextColumn get kind => text().withDefault(const Constant('work'))();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get seconds => integer().withDefault(const Constant(0))();
  TextColumn get reason => text().nullable()();

  @override
  Set<Column> get primaryKey => {uuid};
}

@DataClassName('EventRow')
@TableIndex(name: 'events_order', columns: {#orderId})
class OrderEvents extends Table {
  TextColumn get uuid => text()();
  IntColumn get orderId => integer()();
  TextColumn get fromState => text().withDefault(const Constant(''))();
  TextColumn get toState => text()();
  DateTimeColumn get at => dateTime()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracy => real().nullable()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get by => text().withDefault(const Constant(''))();

  /// Created on this device and not acknowledged by the server yet.
  BoolColumn get local => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {uuid};
}

@DataClassName('ProductRow')
@TableIndex(name: 'products_name', columns: {#name})
@TableIndex(name: 'products_code', columns: {#defaultCode})
@TableIndex(name: 'products_barcode', columns: {#barcode})
class CatalogProducts extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get defaultCode => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().withDefault(const Constant(''))();
  RealColumn get price => real().withDefault(const Constant(0))();
  TextColumn get uom => text().withDefault(const Constant(''))();
  IntColumn get uomId => integer().nullable()();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get imageUrl => text().withDefault(const Constant(''))();
  BoolColumn get billableDefault => boolean().withDefault(const Constant(true))();
  TextColumn get tracking => text().withDefault(const Constant(''))();

  /// Quantity in my van; null when unknown (the product never appeared in a van-stock answer).
  RealColumn get vanQty => real().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TrackingPointRow')
@TableIndex(name: 'tracking_recorded', columns: {#recordedAt})
class TrackingPoints extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get accuracy => real().nullable()();
  RealColumn get speed => real().nullable()();
  RealColumn get heading => real().nullable()();
  RealColumn get altitude => real().nullable()();
  IntColumn get battery => integer().nullable()();
  BoolColumn get charging => boolean().withDefault(const Constant(false))();
  TextColumn get network => text().withDefault(const Constant('unknown'))();
  IntColumn get orderId => integer().nullable()();
  BoolColumn get moving => boolean().withDefault(const Constant(false))();
  DateTimeColumn get recordedAt => dateTime()();
}

/// The outbox: every user action is stored here first and pushed to `POST /sync` in `seq` order.
@DataClassName('OutboxRow')
@TableIndex(name: 'outbox_status', columns: {#status})
@TableIndex(name: 'outbox_order', columns: {#orderId})
class OutboxOps extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get type => text()();
  IntColumn get orderId => integer().nullable()();
  TextColumn get payload => text()();
  DateTimeColumn get deviceTime => dateTime()();

  /// `pending`, `sending`, `applied`, `rejected`, `conflict`.
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get lastCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
}

/// Settings and sync cursors.
@DataClassName('KeyValueRow')
class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
