// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OrdersTable extends Orders with TableInfo<$OrdersTable, OrderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverStateMeta = const VerificationMeta(
    'serverState',
  );
  @override
  late final GeneratedColumn<String> serverState = GeneratedColumn<String>(
    'server_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledStartMeta = const VerificationMeta(
    'scheduledStart',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledStart =
      GeneratedColumn<DateTime>(
        'scheduled_start',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _assignedMeta = const VerificationMeta(
    'assigned',
  );
  @override
  late final GeneratedColumn<bool> assigned = GeneratedColumn<bool>(
    'assigned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("assigned" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _claimPendingMeta = const VerificationMeta(
    'claimPending',
  );
  @override
  late final GeneratedColumn<bool> claimPending = GeneratedColumn<bool>(
    'claim_pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("claim_pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _removedMeta = const VerificationMeta(
    'removed',
  );
  @override
  late final GeneratedColumn<bool> removed = GeneratedColumn<bool>(
    'removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    state,
    serverState,
    scheduledStart,
    updatedAt,
    priority,
    assigned,
    claimPending,
    removed,
    latitude,
    longitude,
    distanceKm,
    json,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('server_state')) {
      context.handle(
        _serverStateMeta,
        serverState.isAcceptableOrUnknown(
          data['server_state']!,
          _serverStateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serverStateMeta);
    }
    if (data.containsKey('scheduled_start')) {
      context.handle(
        _scheduledStartMeta,
        scheduledStart.isAcceptableOrUnknown(
          data['scheduled_start']!,
          _scheduledStartMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('assigned')) {
      context.handle(
        _assignedMeta,
        assigned.isAcceptableOrUnknown(data['assigned']!, _assignedMeta),
      );
    }
    if (data.containsKey('claim_pending')) {
      context.handle(
        _claimPendingMeta,
        claimPending.isAcceptableOrUnknown(
          data['claim_pending']!,
          _claimPendingMeta,
        ),
      );
    }
    if (data.containsKey('removed')) {
      context.handle(
        _removedMeta,
        removed.isAcceptableOrUnknown(data['removed']!, _removedMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      serverState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_state'],
      )!,
      scheduledStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_start'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      assigned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}assigned'],
      )!,
      claimPending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}claim_pending'],
      )!,
      removed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}removed'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      ),
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }
}

class OrderRow extends DataClass implements Insertable<OrderRow> {
  /// Server id. Negative ids are orders created offline that the server has not confirmed yet.
  final int id;
  final String name;
  final String state;
  final String serverState;
  final DateTime? scheduledStart;
  final DateTime? updatedAt;
  final int priority;

  /// True for my orders, false for open offers.
  final bool assigned;
  final bool claimPending;

  /// The server says the order is no longer mine; it stays visible while local operations are pending.
  final bool removed;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;

  /// Full order JSON as received from the server (with local overlays for notes and invoice).
  final String json;
  const OrderRow({
    required this.id,
    required this.name,
    required this.state,
    required this.serverState,
    this.scheduledStart,
    this.updatedAt,
    required this.priority,
    required this.assigned,
    required this.claimPending,
    required this.removed,
    this.latitude,
    this.longitude,
    this.distanceKm,
    required this.json,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['state'] = Variable<String>(state);
    map['server_state'] = Variable<String>(serverState);
    if (!nullToAbsent || scheduledStart != null) {
      map['scheduled_start'] = Variable<DateTime>(scheduledStart);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['priority'] = Variable<int>(priority);
    map['assigned'] = Variable<bool>(assigned);
    map['claim_pending'] = Variable<bool>(claimPending);
    map['removed'] = Variable<bool>(removed);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || distanceKm != null) {
      map['distance_km'] = Variable<double>(distanceKm);
    }
    map['json'] = Variable<String>(json);
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      name: Value(name),
      state: Value(state),
      serverState: Value(serverState),
      scheduledStart: scheduledStart == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledStart),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      priority: Value(priority),
      assigned: Value(assigned),
      claimPending: Value(claimPending),
      removed: Value(removed),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      distanceKm: distanceKm == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceKm),
      json: Value(json),
    );
  }

  factory OrderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      state: serializer.fromJson<String>(json['state']),
      serverState: serializer.fromJson<String>(json['serverState']),
      scheduledStart: serializer.fromJson<DateTime?>(json['scheduledStart']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      priority: serializer.fromJson<int>(json['priority']),
      assigned: serializer.fromJson<bool>(json['assigned']),
      claimPending: serializer.fromJson<bool>(json['claimPending']),
      removed: serializer.fromJson<bool>(json['removed']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      distanceKm: serializer.fromJson<double?>(json['distanceKm']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'state': serializer.toJson<String>(state),
      'serverState': serializer.toJson<String>(serverState),
      'scheduledStart': serializer.toJson<DateTime?>(scheduledStart),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'priority': serializer.toJson<int>(priority),
      'assigned': serializer.toJson<bool>(assigned),
      'claimPending': serializer.toJson<bool>(claimPending),
      'removed': serializer.toJson<bool>(removed),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'distanceKm': serializer.toJson<double?>(distanceKm),
      'json': serializer.toJson<String>(json),
    };
  }

  OrderRow copyWith({
    int? id,
    String? name,
    String? state,
    String? serverState,
    Value<DateTime?> scheduledStart = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    int? priority,
    bool? assigned,
    bool? claimPending,
    bool? removed,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> distanceKm = const Value.absent(),
    String? json,
  }) => OrderRow(
    id: id ?? this.id,
    name: name ?? this.name,
    state: state ?? this.state,
    serverState: serverState ?? this.serverState,
    scheduledStart: scheduledStart.present
        ? scheduledStart.value
        : this.scheduledStart,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    priority: priority ?? this.priority,
    assigned: assigned ?? this.assigned,
    claimPending: claimPending ?? this.claimPending,
    removed: removed ?? this.removed,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    distanceKm: distanceKm.present ? distanceKm.value : this.distanceKm,
    json: json ?? this.json,
  );
  OrderRow copyWithCompanion(OrdersCompanion data) {
    return OrderRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      state: data.state.present ? data.state.value : this.state,
      serverState: data.serverState.present
          ? data.serverState.value
          : this.serverState,
      scheduledStart: data.scheduledStart.present
          ? data.scheduledStart.value
          : this.scheduledStart,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      priority: data.priority.present ? data.priority.value : this.priority,
      assigned: data.assigned.present ? data.assigned.value : this.assigned,
      claimPending: data.claimPending.present
          ? data.claimPending.value
          : this.claimPending,
      removed: data.removed.present ? data.removed.value : this.removed,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('state: $state, ')
          ..write('serverState: $serverState, ')
          ..write('scheduledStart: $scheduledStart, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('priority: $priority, ')
          ..write('assigned: $assigned, ')
          ..write('claimPending: $claimPending, ')
          ..write('removed: $removed, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    state,
    serverState,
    scheduledStart,
    updatedAt,
    priority,
    assigned,
    claimPending,
    removed,
    latitude,
    longitude,
    distanceKm,
    json,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.state == this.state &&
          other.serverState == this.serverState &&
          other.scheduledStart == this.scheduledStart &&
          other.updatedAt == this.updatedAt &&
          other.priority == this.priority &&
          other.assigned == this.assigned &&
          other.claimPending == this.claimPending &&
          other.removed == this.removed &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.distanceKm == this.distanceKm &&
          other.json == this.json);
}

class OrdersCompanion extends UpdateCompanion<OrderRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> state;
  final Value<String> serverState;
  final Value<DateTime?> scheduledStart;
  final Value<DateTime?> updatedAt;
  final Value<int> priority;
  final Value<bool> assigned;
  final Value<bool> claimPending;
  final Value<bool> removed;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> distanceKm;
  final Value<String> json;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.state = const Value.absent(),
    this.serverState = const Value.absent(),
    this.scheduledStart = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.priority = const Value.absent(),
    this.assigned = const Value.absent(),
    this.claimPending = const Value.absent(),
    this.removed = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.json = const Value.absent(),
  });
  OrdersCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    required String state,
    required String serverState,
    this.scheduledStart = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.priority = const Value.absent(),
    this.assigned = const Value.absent(),
    this.claimPending = const Value.absent(),
    this.removed = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.distanceKm = const Value.absent(),
    required String json,
  }) : state = Value(state),
       serverState = Value(serverState),
       json = Value(json);
  static Insertable<OrderRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? state,
    Expression<String>? serverState,
    Expression<DateTime>? scheduledStart,
    Expression<DateTime>? updatedAt,
    Expression<int>? priority,
    Expression<bool>? assigned,
    Expression<bool>? claimPending,
    Expression<bool>? removed,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? distanceKm,
    Expression<String>? json,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (state != null) 'state': state,
      if (serverState != null) 'server_state': serverState,
      if (scheduledStart != null) 'scheduled_start': scheduledStart,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (priority != null) 'priority': priority,
      if (assigned != null) 'assigned': assigned,
      if (claimPending != null) 'claim_pending': claimPending,
      if (removed != null) 'removed': removed,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (json != null) 'json': json,
    });
  }

  OrdersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? state,
    Value<String>? serverState,
    Value<DateTime?>? scheduledStart,
    Value<DateTime?>? updatedAt,
    Value<int>? priority,
    Value<bool>? assigned,
    Value<bool>? claimPending,
    Value<bool>? removed,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? distanceKm,
    Value<String>? json,
  }) {
    return OrdersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      state: state ?? this.state,
      serverState: serverState ?? this.serverState,
      scheduledStart: scheduledStart ?? this.scheduledStart,
      updatedAt: updatedAt ?? this.updatedAt,
      priority: priority ?? this.priority,
      assigned: assigned ?? this.assigned,
      claimPending: claimPending ?? this.claimPending,
      removed: removed ?? this.removed,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      distanceKm: distanceKm ?? this.distanceKm,
      json: json ?? this.json,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (serverState.present) {
      map['server_state'] = Variable<String>(serverState.value);
    }
    if (scheduledStart.present) {
      map['scheduled_start'] = Variable<DateTime>(scheduledStart.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (assigned.present) {
      map['assigned'] = Variable<bool>(assigned.value);
    }
    if (claimPending.present) {
      map['claim_pending'] = Variable<bool>(claimPending.value);
    }
    if (removed.present) {
      map['removed'] = Variable<bool>(removed.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('state: $state, ')
          ..write('serverState: $serverState, ')
          ..write('scheduledStart: $scheduledStart, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('priority: $priority, ')
          ..write('assigned: $assigned, ')
          ..write('claimPending: $claimPending, ')
          ..write('removed: $removed, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }
}

class $OrderMaterialsTable extends OrderMaterials
    with TableInfo<$OrderMaterialsTable, MaterialRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderMaterialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _defaultCodeMeta = const VerificationMeta(
    'defaultCode',
  );
  @override
  late final GeneratedColumn<String> defaultCode = GeneratedColumn<String>(
    'default_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _uomMeta = const VerificationMeta('uom');
  @override
  late final GeneratedColumn<String> uom = GeneratedColumn<String>(
    'uom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _billableMeta = const VerificationMeta(
    'billable',
  );
  @override
  late final GeneratedColumn<bool> billable = GeneratedColumn<bool>(
    'billable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("billable" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _consumedMeta = const VerificationMeta(
    'consumed',
  );
  @override
  late final GeneratedColumn<bool> consumed = GeneratedColumn<bool>(
    'consumed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("consumed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    orderId,
    serverId,
    productId,
    name,
    defaultCode,
    barcode,
    qty,
    uom,
    unitPrice,
    billable,
    note,
    consumed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_materials';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaterialRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('default_code')) {
      context.handle(
        _defaultCodeMeta,
        defaultCode.isAcceptableOrUnknown(
          data['default_code']!,
          _defaultCodeMeta,
        ),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    }
    if (data.containsKey('uom')) {
      context.handle(
        _uomMeta,
        uom.isAcceptableOrUnknown(data['uom']!, _uomMeta),
      );
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    }
    if (data.containsKey('billable')) {
      context.handle(
        _billableMeta,
        billable.isAcceptableOrUnknown(data['billable']!, _billableMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('consumed')) {
      context.handle(
        _consumedMeta,
        consumed.isAcceptableOrUnknown(data['consumed']!, _consumedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  MaterialRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaterialRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      defaultCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_code'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      )!,
      uom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uom'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      billable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}billable'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      consumed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}consumed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OrderMaterialsTable createAlias(String alias) {
    return $OrderMaterialsTable(attachedDatabase, alias);
  }
}

class MaterialRow extends DataClass implements Insertable<MaterialRow> {
  final String uuid;
  final int orderId;
  final int? serverId;
  final int productId;
  final String name;
  final String defaultCode;
  final String barcode;
  final double qty;
  final String uom;
  final double unitPrice;
  final bool billable;
  final String note;
  final bool consumed;
  final DateTime updatedAt;
  const MaterialRow({
    required this.uuid,
    required this.orderId,
    this.serverId,
    required this.productId,
    required this.name,
    required this.defaultCode,
    required this.barcode,
    required this.qty,
    required this.uom,
    required this.unitPrice,
    required this.billable,
    required this.note,
    required this.consumed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['order_id'] = Variable<int>(orderId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['product_id'] = Variable<int>(productId);
    map['name'] = Variable<String>(name);
    map['default_code'] = Variable<String>(defaultCode);
    map['barcode'] = Variable<String>(barcode);
    map['qty'] = Variable<double>(qty);
    map['uom'] = Variable<String>(uom);
    map['unit_price'] = Variable<double>(unitPrice);
    map['billable'] = Variable<bool>(billable);
    map['note'] = Variable<String>(note);
    map['consumed'] = Variable<bool>(consumed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OrderMaterialsCompanion toCompanion(bool nullToAbsent) {
    return OrderMaterialsCompanion(
      uuid: Value(uuid),
      orderId: Value(orderId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      productId: Value(productId),
      name: Value(name),
      defaultCode: Value(defaultCode),
      barcode: Value(barcode),
      qty: Value(qty),
      uom: Value(uom),
      unitPrice: Value(unitPrice),
      billable: Value(billable),
      note: Value(note),
      consumed: Value(consumed),
      updatedAt: Value(updatedAt),
    );
  }

  factory MaterialRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaterialRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      orderId: serializer.fromJson<int>(json['orderId']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      productId: serializer.fromJson<int>(json['productId']),
      name: serializer.fromJson<String>(json['name']),
      defaultCode: serializer.fromJson<String>(json['defaultCode']),
      barcode: serializer.fromJson<String>(json['barcode']),
      qty: serializer.fromJson<double>(json['qty']),
      uom: serializer.fromJson<String>(json['uom']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      billable: serializer.fromJson<bool>(json['billable']),
      note: serializer.fromJson<String>(json['note']),
      consumed: serializer.fromJson<bool>(json['consumed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'orderId': serializer.toJson<int>(orderId),
      'serverId': serializer.toJson<int?>(serverId),
      'productId': serializer.toJson<int>(productId),
      'name': serializer.toJson<String>(name),
      'defaultCode': serializer.toJson<String>(defaultCode),
      'barcode': serializer.toJson<String>(barcode),
      'qty': serializer.toJson<double>(qty),
      'uom': serializer.toJson<String>(uom),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'billable': serializer.toJson<bool>(billable),
      'note': serializer.toJson<String>(note),
      'consumed': serializer.toJson<bool>(consumed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MaterialRow copyWith({
    String? uuid,
    int? orderId,
    Value<int?> serverId = const Value.absent(),
    int? productId,
    String? name,
    String? defaultCode,
    String? barcode,
    double? qty,
    String? uom,
    double? unitPrice,
    bool? billable,
    String? note,
    bool? consumed,
    DateTime? updatedAt,
  }) => MaterialRow(
    uuid: uuid ?? this.uuid,
    orderId: orderId ?? this.orderId,
    serverId: serverId.present ? serverId.value : this.serverId,
    productId: productId ?? this.productId,
    name: name ?? this.name,
    defaultCode: defaultCode ?? this.defaultCode,
    barcode: barcode ?? this.barcode,
    qty: qty ?? this.qty,
    uom: uom ?? this.uom,
    unitPrice: unitPrice ?? this.unitPrice,
    billable: billable ?? this.billable,
    note: note ?? this.note,
    consumed: consumed ?? this.consumed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MaterialRow copyWithCompanion(OrderMaterialsCompanion data) {
    return MaterialRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      productId: data.productId.present ? data.productId.value : this.productId,
      name: data.name.present ? data.name.value : this.name,
      defaultCode: data.defaultCode.present
          ? data.defaultCode.value
          : this.defaultCode,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      qty: data.qty.present ? data.qty.value : this.qty,
      uom: data.uom.present ? data.uom.value : this.uom,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      billable: data.billable.present ? data.billable.value : this.billable,
      note: data.note.present ? data.note.value : this.note,
      consumed: data.consumed.present ? data.consumed.value : this.consumed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaterialRow(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('serverId: $serverId, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('qty: $qty, ')
          ..write('uom: $uom, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('billable: $billable, ')
          ..write('note: $note, ')
          ..write('consumed: $consumed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    orderId,
    serverId,
    productId,
    name,
    defaultCode,
    barcode,
    qty,
    uom,
    unitPrice,
    billable,
    note,
    consumed,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaterialRow &&
          other.uuid == this.uuid &&
          other.orderId == this.orderId &&
          other.serverId == this.serverId &&
          other.productId == this.productId &&
          other.name == this.name &&
          other.defaultCode == this.defaultCode &&
          other.barcode == this.barcode &&
          other.qty == this.qty &&
          other.uom == this.uom &&
          other.unitPrice == this.unitPrice &&
          other.billable == this.billable &&
          other.note == this.note &&
          other.consumed == this.consumed &&
          other.updatedAt == this.updatedAt);
}

class OrderMaterialsCompanion extends UpdateCompanion<MaterialRow> {
  final Value<String> uuid;
  final Value<int> orderId;
  final Value<int?> serverId;
  final Value<int> productId;
  final Value<String> name;
  final Value<String> defaultCode;
  final Value<String> barcode;
  final Value<double> qty;
  final Value<String> uom;
  final Value<double> unitPrice;
  final Value<bool> billable;
  final Value<String> note;
  final Value<bool> consumed;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OrderMaterialsCompanion({
    this.uuid = const Value.absent(),
    this.orderId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.productId = const Value.absent(),
    this.name = const Value.absent(),
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.qty = const Value.absent(),
    this.uom = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.billable = const Value.absent(),
    this.note = const Value.absent(),
    this.consumed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderMaterialsCompanion.insert({
    required String uuid,
    required int orderId,
    this.serverId = const Value.absent(),
    required int productId,
    this.name = const Value.absent(),
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.qty = const Value.absent(),
    this.uom = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.billable = const Value.absent(),
    this.note = const Value.absent(),
    this.consumed = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       orderId = Value(orderId),
       productId = Value(productId),
       updatedAt = Value(updatedAt);
  static Insertable<MaterialRow> custom({
    Expression<String>? uuid,
    Expression<int>? orderId,
    Expression<int>? serverId,
    Expression<int>? productId,
    Expression<String>? name,
    Expression<String>? defaultCode,
    Expression<String>? barcode,
    Expression<double>? qty,
    Expression<String>? uom,
    Expression<double>? unitPrice,
    Expression<bool>? billable,
    Expression<String>? note,
    Expression<bool>? consumed,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (orderId != null) 'order_id': orderId,
      if (serverId != null) 'server_id': serverId,
      if (productId != null) 'product_id': productId,
      if (name != null) 'name': name,
      if (defaultCode != null) 'default_code': defaultCode,
      if (barcode != null) 'barcode': barcode,
      if (qty != null) 'qty': qty,
      if (uom != null) 'uom': uom,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (billable != null) 'billable': billable,
      if (note != null) 'note': note,
      if (consumed != null) 'consumed': consumed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderMaterialsCompanion copyWith({
    Value<String>? uuid,
    Value<int>? orderId,
    Value<int?>? serverId,
    Value<int>? productId,
    Value<String>? name,
    Value<String>? defaultCode,
    Value<String>? barcode,
    Value<double>? qty,
    Value<String>? uom,
    Value<double>? unitPrice,
    Value<bool>? billable,
    Value<String>? note,
    Value<bool>? consumed,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OrderMaterialsCompanion(
      uuid: uuid ?? this.uuid,
      orderId: orderId ?? this.orderId,
      serverId: serverId ?? this.serverId,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      defaultCode: defaultCode ?? this.defaultCode,
      barcode: barcode ?? this.barcode,
      qty: qty ?? this.qty,
      uom: uom ?? this.uom,
      unitPrice: unitPrice ?? this.unitPrice,
      billable: billable ?? this.billable,
      note: note ?? this.note,
      consumed: consumed ?? this.consumed,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (defaultCode.present) {
      map['default_code'] = Variable<String>(defaultCode.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (uom.present) {
      map['uom'] = Variable<String>(uom.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (billable.present) {
      map['billable'] = Variable<bool>(billable.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (consumed.present) {
      map['consumed'] = Variable<bool>(consumed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderMaterialsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('serverId: $serverId, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('qty: $qty, ')
          ..write('uom: $uom, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('billable: $billable, ')
          ..write('note: $note, ')
          ..write('consumed: $consumed, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderPhotosTable extends OrderPhotos
    with TableInfo<$OrderPhotosTable, PhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbUrlMeta = const VerificationMeta(
    'thumbUrl',
  );
  @override
  late final GeneratedColumn<String> thumbUrl = GeneratedColumn<String>(
    'thumb_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadStateMeta = const VerificationMeta(
    'uploadState',
  );
  @override
  late final GeneratedColumn<String> uploadState = GeneratedColumn<String>(
    'upload_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('uploaded'),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    orderId,
    serverId,
    kind,
    caption,
    takenAt,
    thumbUrl,
    url,
    filePath,
    uploadState,
    latitude,
    longitude,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    if (data.containsKey('thumb_url')) {
      context.handle(
        _thumbUrlMeta,
        thumbUrl.isAcceptableOrUnknown(data['thumb_url']!, _thumbUrlMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('upload_state')) {
      context.handle(
        _uploadStateMeta,
        uploadState.isAcceptableOrUnknown(
          data['upload_state']!,
          _uploadStateMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  PhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      ),
      thumbUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_url'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      uploadState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_state'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
    );
  }

  @override
  $OrderPhotosTable createAlias(String alias) {
    return $OrderPhotosTable(attachedDatabase, alias);
  }
}

class PhotoRow extends DataClass implements Insertable<PhotoRow> {
  final String uuid;
  final int orderId;
  final int? serverId;
  final String kind;
  final String caption;
  final DateTime? takenAt;
  final String thumbUrl;
  final String url;

  /// Local compressed JPEG (photos taken on this device).
  final String? filePath;

  /// `pending`, `sending`, `uploaded`, `failed`.
  final String uploadState;
  final double? latitude;
  final double? longitude;
  const PhotoRow({
    required this.uuid,
    required this.orderId,
    this.serverId,
    required this.kind,
    required this.caption,
    this.takenAt,
    required this.thumbUrl,
    required this.url,
    this.filePath,
    required this.uploadState,
    this.latitude,
    this.longitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['order_id'] = Variable<int>(orderId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['kind'] = Variable<String>(kind);
    map['caption'] = Variable<String>(caption);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<DateTime>(takenAt);
    }
    map['thumb_url'] = Variable<String>(thumbUrl);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    map['upload_state'] = Variable<String>(uploadState);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    return map;
  }

  OrderPhotosCompanion toCompanion(bool nullToAbsent) {
    return OrderPhotosCompanion(
      uuid: Value(uuid),
      orderId: Value(orderId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      kind: Value(kind),
      caption: Value(caption),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      thumbUrl: Value(thumbUrl),
      url: Value(url),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      uploadState: Value(uploadState),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
    );
  }

  factory PhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      orderId: serializer.fromJson<int>(json['orderId']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      kind: serializer.fromJson<String>(json['kind']),
      caption: serializer.fromJson<String>(json['caption']),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
      thumbUrl: serializer.fromJson<String>(json['thumbUrl']),
      url: serializer.fromJson<String>(json['url']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      uploadState: serializer.fromJson<String>(json['uploadState']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'orderId': serializer.toJson<int>(orderId),
      'serverId': serializer.toJson<int?>(serverId),
      'kind': serializer.toJson<String>(kind),
      'caption': serializer.toJson<String>(caption),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
      'thumbUrl': serializer.toJson<String>(thumbUrl),
      'url': serializer.toJson<String>(url),
      'filePath': serializer.toJson<String?>(filePath),
      'uploadState': serializer.toJson<String>(uploadState),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
    };
  }

  PhotoRow copyWith({
    String? uuid,
    int? orderId,
    Value<int?> serverId = const Value.absent(),
    String? kind,
    String? caption,
    Value<DateTime?> takenAt = const Value.absent(),
    String? thumbUrl,
    String? url,
    Value<String?> filePath = const Value.absent(),
    String? uploadState,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
  }) => PhotoRow(
    uuid: uuid ?? this.uuid,
    orderId: orderId ?? this.orderId,
    serverId: serverId.present ? serverId.value : this.serverId,
    kind: kind ?? this.kind,
    caption: caption ?? this.caption,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    thumbUrl: thumbUrl ?? this.thumbUrl,
    url: url ?? this.url,
    filePath: filePath.present ? filePath.value : this.filePath,
    uploadState: uploadState ?? this.uploadState,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
  );
  PhotoRow copyWithCompanion(OrderPhotosCompanion data) {
    return PhotoRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      kind: data.kind.present ? data.kind.value : this.kind,
      caption: data.caption.present ? data.caption.value : this.caption,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      thumbUrl: data.thumbUrl.present ? data.thumbUrl.value : this.thumbUrl,
      url: data.url.present ? data.url.value : this.url,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      uploadState: data.uploadState.present
          ? data.uploadState.value
          : this.uploadState,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRow(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('serverId: $serverId, ')
          ..write('kind: $kind, ')
          ..write('caption: $caption, ')
          ..write('takenAt: $takenAt, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('url: $url, ')
          ..write('filePath: $filePath, ')
          ..write('uploadState: $uploadState, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    orderId,
    serverId,
    kind,
    caption,
    takenAt,
    thumbUrl,
    url,
    filePath,
    uploadState,
    latitude,
    longitude,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoRow &&
          other.uuid == this.uuid &&
          other.orderId == this.orderId &&
          other.serverId == this.serverId &&
          other.kind == this.kind &&
          other.caption == this.caption &&
          other.takenAt == this.takenAt &&
          other.thumbUrl == this.thumbUrl &&
          other.url == this.url &&
          other.filePath == this.filePath &&
          other.uploadState == this.uploadState &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude);
}

class OrderPhotosCompanion extends UpdateCompanion<PhotoRow> {
  final Value<String> uuid;
  final Value<int> orderId;
  final Value<int?> serverId;
  final Value<String> kind;
  final Value<String> caption;
  final Value<DateTime?> takenAt;
  final Value<String> thumbUrl;
  final Value<String> url;
  final Value<String?> filePath;
  final Value<String> uploadState;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<int> rowid;
  const OrderPhotosCompanion({
    this.uuid = const Value.absent(),
    this.orderId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.kind = const Value.absent(),
    this.caption = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.url = const Value.absent(),
    this.filePath = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderPhotosCompanion.insert({
    required String uuid,
    required int orderId,
    this.serverId = const Value.absent(),
    this.kind = const Value.absent(),
    this.caption = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.url = const Value.absent(),
    this.filePath = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       orderId = Value(orderId);
  static Insertable<PhotoRow> custom({
    Expression<String>? uuid,
    Expression<int>? orderId,
    Expression<int>? serverId,
    Expression<String>? kind,
    Expression<String>? caption,
    Expression<DateTime>? takenAt,
    Expression<String>? thumbUrl,
    Expression<String>? url,
    Expression<String>? filePath,
    Expression<String>? uploadState,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (orderId != null) 'order_id': orderId,
      if (serverId != null) 'server_id': serverId,
      if (kind != null) 'kind': kind,
      if (caption != null) 'caption': caption,
      if (takenAt != null) 'taken_at': takenAt,
      if (thumbUrl != null) 'thumb_url': thumbUrl,
      if (url != null) 'url': url,
      if (filePath != null) 'file_path': filePath,
      if (uploadState != null) 'upload_state': uploadState,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderPhotosCompanion copyWith({
    Value<String>? uuid,
    Value<int>? orderId,
    Value<int?>? serverId,
    Value<String>? kind,
    Value<String>? caption,
    Value<DateTime?>? takenAt,
    Value<String>? thumbUrl,
    Value<String>? url,
    Value<String?>? filePath,
    Value<String>? uploadState,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<int>? rowid,
  }) {
    return OrderPhotosCompanion(
      uuid: uuid ?? this.uuid,
      orderId: orderId ?? this.orderId,
      serverId: serverId ?? this.serverId,
      kind: kind ?? this.kind,
      caption: caption ?? this.caption,
      takenAt: takenAt ?? this.takenAt,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      url: url ?? this.url,
      filePath: filePath ?? this.filePath,
      uploadState: uploadState ?? this.uploadState,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (thumbUrl.present) {
      map['thumb_url'] = Variable<String>(thumbUrl.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (uploadState.present) {
      map['upload_state'] = Variable<String>(uploadState.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderPhotosCompanion(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('serverId: $serverId, ')
          ..write('kind: $kind, ')
          ..write('caption: $caption, ')
          ..write('takenAt: $takenAt, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('url: $url, ')
          ..write('filePath: $filePath, ')
          ..write('uploadState: $uploadState, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderSignaturesTable extends OrderSignatures
    with TableInfo<$OrderSignaturesTable, SignatureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderSignaturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signerNameMeta = const VerificationMeta(
    'signerName',
  );
  @override
  late final GeneratedColumn<String> signerName = GeneratedColumn<String>(
    'signer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _signedAtMeta = const VerificationMeta(
    'signedAt',
  );
  @override
  late final GeneratedColumn<DateTime> signedAt = GeneratedColumn<DateTime>(
    'signed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadStateMeta = const VerificationMeta(
    'uploadState',
  );
  @override
  late final GeneratedColumn<String> uploadState = GeneratedColumn<String>(
    'upload_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('uploaded'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    orderId,
    signerName,
    signedAt,
    url,
    filePath,
    uploadState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_signatures';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignatureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('signer_name')) {
      context.handle(
        _signerNameMeta,
        signerName.isAcceptableOrUnknown(data['signer_name']!, _signerNameMeta),
      );
    }
    if (data.containsKey('signed_at')) {
      context.handle(
        _signedAtMeta,
        signedAt.isAcceptableOrUnknown(data['signed_at']!, _signedAtMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('upload_state')) {
      context.handle(
        _uploadStateMeta,
        uploadState.isAcceptableOrUnknown(
          data['upload_state']!,
          _uploadStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {orderId};
  @override
  SignatureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignatureRow(
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      signerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signer_name'],
      )!,
      signedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}signed_at'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      uploadState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_state'],
      )!,
    );
  }

  @override
  $OrderSignaturesTable createAlias(String alias) {
    return $OrderSignaturesTable(attachedDatabase, alias);
  }
}

class SignatureRow extends DataClass implements Insertable<SignatureRow> {
  final int orderId;
  final String signerName;
  final DateTime? signedAt;
  final String url;

  /// Local PNG (signatures captured on this device).
  final String? filePath;
  final String uploadState;
  const SignatureRow({
    required this.orderId,
    required this.signerName,
    this.signedAt,
    required this.url,
    this.filePath,
    required this.uploadState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['order_id'] = Variable<int>(orderId);
    map['signer_name'] = Variable<String>(signerName);
    if (!nullToAbsent || signedAt != null) {
      map['signed_at'] = Variable<DateTime>(signedAt);
    }
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    map['upload_state'] = Variable<String>(uploadState);
    return map;
  }

  OrderSignaturesCompanion toCompanion(bool nullToAbsent) {
    return OrderSignaturesCompanion(
      orderId: Value(orderId),
      signerName: Value(signerName),
      signedAt: signedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(signedAt),
      url: Value(url),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      uploadState: Value(uploadState),
    );
  }

  factory SignatureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignatureRow(
      orderId: serializer.fromJson<int>(json['orderId']),
      signerName: serializer.fromJson<String>(json['signerName']),
      signedAt: serializer.fromJson<DateTime?>(json['signedAt']),
      url: serializer.fromJson<String>(json['url']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      uploadState: serializer.fromJson<String>(json['uploadState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'orderId': serializer.toJson<int>(orderId),
      'signerName': serializer.toJson<String>(signerName),
      'signedAt': serializer.toJson<DateTime?>(signedAt),
      'url': serializer.toJson<String>(url),
      'filePath': serializer.toJson<String?>(filePath),
      'uploadState': serializer.toJson<String>(uploadState),
    };
  }

  SignatureRow copyWith({
    int? orderId,
    String? signerName,
    Value<DateTime?> signedAt = const Value.absent(),
    String? url,
    Value<String?> filePath = const Value.absent(),
    String? uploadState,
  }) => SignatureRow(
    orderId: orderId ?? this.orderId,
    signerName: signerName ?? this.signerName,
    signedAt: signedAt.present ? signedAt.value : this.signedAt,
    url: url ?? this.url,
    filePath: filePath.present ? filePath.value : this.filePath,
    uploadState: uploadState ?? this.uploadState,
  );
  SignatureRow copyWithCompanion(OrderSignaturesCompanion data) {
    return SignatureRow(
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      signerName: data.signerName.present
          ? data.signerName.value
          : this.signerName,
      signedAt: data.signedAt.present ? data.signedAt.value : this.signedAt,
      url: data.url.present ? data.url.value : this.url,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      uploadState: data.uploadState.present
          ? data.uploadState.value
          : this.uploadState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignatureRow(')
          ..write('orderId: $orderId, ')
          ..write('signerName: $signerName, ')
          ..write('signedAt: $signedAt, ')
          ..write('url: $url, ')
          ..write('filePath: $filePath, ')
          ..write('uploadState: $uploadState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(orderId, signerName, signedAt, url, filePath, uploadState);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignatureRow &&
          other.orderId == this.orderId &&
          other.signerName == this.signerName &&
          other.signedAt == this.signedAt &&
          other.url == this.url &&
          other.filePath == this.filePath &&
          other.uploadState == this.uploadState);
}

class OrderSignaturesCompanion extends UpdateCompanion<SignatureRow> {
  final Value<int> orderId;
  final Value<String> signerName;
  final Value<DateTime?> signedAt;
  final Value<String> url;
  final Value<String?> filePath;
  final Value<String> uploadState;
  const OrderSignaturesCompanion({
    this.orderId = const Value.absent(),
    this.signerName = const Value.absent(),
    this.signedAt = const Value.absent(),
    this.url = const Value.absent(),
    this.filePath = const Value.absent(),
    this.uploadState = const Value.absent(),
  });
  OrderSignaturesCompanion.insert({
    this.orderId = const Value.absent(),
    this.signerName = const Value.absent(),
    this.signedAt = const Value.absent(),
    this.url = const Value.absent(),
    this.filePath = const Value.absent(),
    this.uploadState = const Value.absent(),
  });
  static Insertable<SignatureRow> custom({
    Expression<int>? orderId,
    Expression<String>? signerName,
    Expression<DateTime>? signedAt,
    Expression<String>? url,
    Expression<String>? filePath,
    Expression<String>? uploadState,
  }) {
    return RawValuesInsertable({
      if (orderId != null) 'order_id': orderId,
      if (signerName != null) 'signer_name': signerName,
      if (signedAt != null) 'signed_at': signedAt,
      if (url != null) 'url': url,
      if (filePath != null) 'file_path': filePath,
      if (uploadState != null) 'upload_state': uploadState,
    });
  }

  OrderSignaturesCompanion copyWith({
    Value<int>? orderId,
    Value<String>? signerName,
    Value<DateTime?>? signedAt,
    Value<String>? url,
    Value<String?>? filePath,
    Value<String>? uploadState,
  }) {
    return OrderSignaturesCompanion(
      orderId: orderId ?? this.orderId,
      signerName: signerName ?? this.signerName,
      signedAt: signedAt ?? this.signedAt,
      url: url ?? this.url,
      filePath: filePath ?? this.filePath,
      uploadState: uploadState ?? this.uploadState,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (signerName.present) {
      map['signer_name'] = Variable<String>(signerName.value);
    }
    if (signedAt.present) {
      map['signed_at'] = Variable<DateTime>(signedAt.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (uploadState.present) {
      map['upload_state'] = Variable<String>(uploadState.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderSignaturesCompanion(')
          ..write('orderId: $orderId, ')
          ..write('signerName: $signerName, ')
          ..write('signedAt: $signedAt, ')
          ..write('url: $url, ')
          ..write('filePath: $filePath, ')
          ..write('uploadState: $uploadState')
          ..write(')'))
        .toString();
  }
}

class $OrderChecklistTable extends OrderChecklist
    with TableInfo<$OrderChecklistTable, ChecklistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderChecklistTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _requiredMeta = const VerificationMeta(
    'required',
  );
  @override
  late final GeneratedColumn<bool> required = GeneratedColumn<bool>(
    'required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    orderId,
    itemId,
    name,
    required,
    done,
    note,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_checklist';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('required')) {
      context.handle(
        _requiredMeta,
        required.isAcceptableOrUnknown(data['required']!, _requiredMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {orderId, itemId};
  @override
  ChecklistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistRow(
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      required: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}required'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $OrderChecklistTable createAlias(String alias) {
    return $OrderChecklistTable(attachedDatabase, alias);
  }
}

class ChecklistRow extends DataClass implements Insertable<ChecklistRow> {
  final int orderId;
  final int itemId;
  final String name;
  final bool required;
  final bool done;
  final String note;
  final int position;
  const ChecklistRow({
    required this.orderId,
    required this.itemId,
    required this.name,
    required this.required,
    required this.done,
    required this.note,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['order_id'] = Variable<int>(orderId);
    map['item_id'] = Variable<int>(itemId);
    map['name'] = Variable<String>(name);
    map['required'] = Variable<bool>(required);
    map['done'] = Variable<bool>(done);
    map['note'] = Variable<String>(note);
    map['position'] = Variable<int>(position);
    return map;
  }

  OrderChecklistCompanion toCompanion(bool nullToAbsent) {
    return OrderChecklistCompanion(
      orderId: Value(orderId),
      itemId: Value(itemId),
      name: Value(name),
      required: Value(required),
      done: Value(done),
      note: Value(note),
      position: Value(position),
    );
  }

  factory ChecklistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistRow(
      orderId: serializer.fromJson<int>(json['orderId']),
      itemId: serializer.fromJson<int>(json['itemId']),
      name: serializer.fromJson<String>(json['name']),
      required: serializer.fromJson<bool>(json['required']),
      done: serializer.fromJson<bool>(json['done']),
      note: serializer.fromJson<String>(json['note']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'orderId': serializer.toJson<int>(orderId),
      'itemId': serializer.toJson<int>(itemId),
      'name': serializer.toJson<String>(name),
      'required': serializer.toJson<bool>(required),
      'done': serializer.toJson<bool>(done),
      'note': serializer.toJson<String>(note),
      'position': serializer.toJson<int>(position),
    };
  }

  ChecklistRow copyWith({
    int? orderId,
    int? itemId,
    String? name,
    bool? required,
    bool? done,
    String? note,
    int? position,
  }) => ChecklistRow(
    orderId: orderId ?? this.orderId,
    itemId: itemId ?? this.itemId,
    name: name ?? this.name,
    required: required ?? this.required,
    done: done ?? this.done,
    note: note ?? this.note,
    position: position ?? this.position,
  );
  ChecklistRow copyWithCompanion(OrderChecklistCompanion data) {
    return ChecklistRow(
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      name: data.name.present ? data.name.value : this.name,
      required: data.required.present ? data.required.value : this.required,
      done: data.done.present ? data.done.value : this.done,
      note: data.note.present ? data.note.value : this.note,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistRow(')
          ..write('orderId: $orderId, ')
          ..write('itemId: $itemId, ')
          ..write('name: $name, ')
          ..write('required: $required, ')
          ..write('done: $done, ')
          ..write('note: $note, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(orderId, itemId, name, required, done, note, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistRow &&
          other.orderId == this.orderId &&
          other.itemId == this.itemId &&
          other.name == this.name &&
          other.required == this.required &&
          other.done == this.done &&
          other.note == this.note &&
          other.position == this.position);
}

class OrderChecklistCompanion extends UpdateCompanion<ChecklistRow> {
  final Value<int> orderId;
  final Value<int> itemId;
  final Value<String> name;
  final Value<bool> required;
  final Value<bool> done;
  final Value<String> note;
  final Value<int> position;
  final Value<int> rowid;
  const OrderChecklistCompanion({
    this.orderId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.name = const Value.absent(),
    this.required = const Value.absent(),
    this.done = const Value.absent(),
    this.note = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderChecklistCompanion.insert({
    required int orderId,
    required int itemId,
    this.name = const Value.absent(),
    this.required = const Value.absent(),
    this.done = const Value.absent(),
    this.note = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : orderId = Value(orderId),
       itemId = Value(itemId);
  static Insertable<ChecklistRow> custom({
    Expression<int>? orderId,
    Expression<int>? itemId,
    Expression<String>? name,
    Expression<bool>? required,
    Expression<bool>? done,
    Expression<String>? note,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (orderId != null) 'order_id': orderId,
      if (itemId != null) 'item_id': itemId,
      if (name != null) 'name': name,
      if (required != null) 'required': required,
      if (done != null) 'done': done,
      if (note != null) 'note': note,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderChecklistCompanion copyWith({
    Value<int>? orderId,
    Value<int>? itemId,
    Value<String>? name,
    Value<bool>? required,
    Value<bool>? done,
    Value<String>? note,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return OrderChecklistCompanion(
      orderId: orderId ?? this.orderId,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      required: required ?? this.required,
      done: done ?? this.done,
      note: note ?? this.note,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (required.present) {
      map['required'] = Variable<bool>(required.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderChecklistCompanion(')
          ..write('orderId: $orderId, ')
          ..write('itemId: $itemId, ')
          ..write('name: $name, ')
          ..write('required: $required, ')
          ..write('done: $done, ')
          ..write('note: $note, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderTimeLogsTable extends OrderTimeLogs
    with TableInfo<$OrderTimeLogsTable, TimeLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderTimeLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('work'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    orderId,
    kind,
    startedAt,
    endedAt,
    seconds,
    reason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_time_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  TimeLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeLogRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  $OrderTimeLogsTable createAlias(String alias) {
    return $OrderTimeLogsTable(attachedDatabase, alias);
  }
}

class TimeLogRow extends DataClass implements Insertable<TimeLogRow> {
  final String uuid;
  final int orderId;
  final String kind;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int seconds;
  final String? reason;
  const TimeLogRow({
    required this.uuid,
    required this.orderId,
    required this.kind,
    this.startedAt,
    this.endedAt,
    required this.seconds,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['order_id'] = Variable<int>(orderId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['seconds'] = Variable<int>(seconds);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  OrderTimeLogsCompanion toCompanion(bool nullToAbsent) {
    return OrderTimeLogsCompanion(
      uuid: Value(uuid),
      orderId: Value(orderId),
      kind: Value(kind),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      seconds: Value(seconds),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
    );
  }

  factory TimeLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeLogRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      orderId: serializer.fromJson<int>(json['orderId']),
      kind: serializer.fromJson<String>(json['kind']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      seconds: serializer.fromJson<int>(json['seconds']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'orderId': serializer.toJson<int>(orderId),
      'kind': serializer.toJson<String>(kind),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'seconds': serializer.toJson<int>(seconds),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  TimeLogRow copyWith({
    String? uuid,
    int? orderId,
    String? kind,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> endedAt = const Value.absent(),
    int? seconds,
    Value<String?> reason = const Value.absent(),
  }) => TimeLogRow(
    uuid: uuid ?? this.uuid,
    orderId: orderId ?? this.orderId,
    kind: kind ?? this.kind,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    seconds: seconds ?? this.seconds,
    reason: reason.present ? reason.value : this.reason,
  );
  TimeLogRow copyWithCompanion(OrderTimeLogsCompanion data) {
    return TimeLogRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      kind: data.kind.present ? data.kind.value : this.kind,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeLogRow(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('seconds: $seconds, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, orderId, kind, startedAt, endedAt, seconds, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeLogRow &&
          other.uuid == this.uuid &&
          other.orderId == this.orderId &&
          other.kind == this.kind &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.seconds == this.seconds &&
          other.reason == this.reason);
}

class OrderTimeLogsCompanion extends UpdateCompanion<TimeLogRow> {
  final Value<String> uuid;
  final Value<int> orderId;
  final Value<String> kind;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int> seconds;
  final Value<String?> reason;
  final Value<int> rowid;
  const OrderTimeLogsCompanion({
    this.uuid = const Value.absent(),
    this.orderId = const Value.absent(),
    this.kind = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderTimeLogsCompanion.insert({
    required String uuid,
    required int orderId,
    this.kind = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       orderId = Value(orderId);
  static Insertable<TimeLogRow> custom({
    Expression<String>? uuid,
    Expression<int>? orderId,
    Expression<String>? kind,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? seconds,
    Expression<String>? reason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (orderId != null) 'order_id': orderId,
      if (kind != null) 'kind': kind,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (seconds != null) 'seconds': seconds,
      if (reason != null) 'reason': reason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderTimeLogsCompanion copyWith({
    Value<String>? uuid,
    Value<int>? orderId,
    Value<String>? kind,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int>? seconds,
    Value<String?>? reason,
    Value<int>? rowid,
  }) {
    return OrderTimeLogsCompanion(
      uuid: uuid ?? this.uuid,
      orderId: orderId ?? this.orderId,
      kind: kind ?? this.kind,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      seconds: seconds ?? this.seconds,
      reason: reason ?? this.reason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderTimeLogsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('seconds: $seconds, ')
          ..write('reason: $reason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderEventsTable extends OrderEvents
    with TableInfo<$OrderEventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromStateMeta = const VerificationMeta(
    'fromState',
  );
  @override
  late final GeneratedColumn<String> fromState = GeneratedColumn<String>(
    'from_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _toStateMeta = const VerificationMeta(
    'toState',
  );
  @override
  late final GeneratedColumn<String> toState = GeneratedColumn<String>(
    'to_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _byMeta = const VerificationMeta('by');
  @override
  late final GeneratedColumn<String> by = GeneratedColumn<String>(
    'by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _localMeta = const VerificationMeta('local');
  @override
  late final GeneratedColumn<bool> local = GeneratedColumn<bool>(
    'local',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("local" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    orderId,
    fromState,
    toState,
    at,
    latitude,
    longitude,
    accuracy,
    source,
    by,
    local,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('from_state')) {
      context.handle(
        _fromStateMeta,
        fromState.isAcceptableOrUnknown(data['from_state']!, _fromStateMeta),
      );
    }
    if (data.containsKey('to_state')) {
      context.handle(
        _toStateMeta,
        toState.isAcceptableOrUnknown(data['to_state']!, _toStateMeta),
      );
    } else if (isInserting) {
      context.missing(_toStateMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('by')) {
      context.handle(_byMeta, by.isAcceptableOrUnknown(data['by']!, _byMeta));
    }
    if (data.containsKey('local')) {
      context.handle(
        _localMeta,
        local.isAcceptableOrUnknown(data['local']!, _localMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      fromState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_state'],
      )!,
      toState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_state'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      by: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}by'],
      )!,
      local: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}local'],
      )!,
    );
  }

  @override
  $OrderEventsTable createAlias(String alias) {
    return $OrderEventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final String uuid;
  final int orderId;
  final String fromState;
  final String toState;
  final DateTime at;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final String source;
  final String by;

  /// Created on this device and not acknowledged by the server yet.
  final bool local;
  const EventRow({
    required this.uuid,
    required this.orderId,
    required this.fromState,
    required this.toState,
    required this.at,
    this.latitude,
    this.longitude,
    this.accuracy,
    required this.source,
    required this.by,
    required this.local,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['order_id'] = Variable<int>(orderId);
    map['from_state'] = Variable<String>(fromState);
    map['to_state'] = Variable<String>(toState);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    map['source'] = Variable<String>(source);
    map['by'] = Variable<String>(by);
    map['local'] = Variable<bool>(local);
    return map;
  }

  OrderEventsCompanion toCompanion(bool nullToAbsent) {
    return OrderEventsCompanion(
      uuid: Value(uuid),
      orderId: Value(orderId),
      fromState: Value(fromState),
      toState: Value(toState),
      at: Value(at),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      source: Value(source),
      by: Value(by),
      local: Value(local),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      orderId: serializer.fromJson<int>(json['orderId']),
      fromState: serializer.fromJson<String>(json['fromState']),
      toState: serializer.fromJson<String>(json['toState']),
      at: serializer.fromJson<DateTime>(json['at']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      source: serializer.fromJson<String>(json['source']),
      by: serializer.fromJson<String>(json['by']),
      local: serializer.fromJson<bool>(json['local']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'orderId': serializer.toJson<int>(orderId),
      'fromState': serializer.toJson<String>(fromState),
      'toState': serializer.toJson<String>(toState),
      'at': serializer.toJson<DateTime>(at),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracy': serializer.toJson<double?>(accuracy),
      'source': serializer.toJson<String>(source),
      'by': serializer.toJson<String>(by),
      'local': serializer.toJson<bool>(local),
    };
  }

  EventRow copyWith({
    String? uuid,
    int? orderId,
    String? fromState,
    String? toState,
    DateTime? at,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracy = const Value.absent(),
    String? source,
    String? by,
    bool? local,
  }) => EventRow(
    uuid: uuid ?? this.uuid,
    orderId: orderId ?? this.orderId,
    fromState: fromState ?? this.fromState,
    toState: toState ?? this.toState,
    at: at ?? this.at,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    source: source ?? this.source,
    by: by ?? this.by,
    local: local ?? this.local,
  );
  EventRow copyWithCompanion(OrderEventsCompanion data) {
    return EventRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      fromState: data.fromState.present ? data.fromState.value : this.fromState,
      toState: data.toState.present ? data.toState.value : this.toState,
      at: data.at.present ? data.at.value : this.at,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      source: data.source.present ? data.source.value : this.source,
      by: data.by.present ? data.by.value : this.by,
      local: data.local.present ? data.local.value : this.local,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('fromState: $fromState, ')
          ..write('toState: $toState, ')
          ..write('at: $at, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('source: $source, ')
          ..write('by: $by, ')
          ..write('local: $local')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    orderId,
    fromState,
    toState,
    at,
    latitude,
    longitude,
    accuracy,
    source,
    by,
    local,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.uuid == this.uuid &&
          other.orderId == this.orderId &&
          other.fromState == this.fromState &&
          other.toState == this.toState &&
          other.at == this.at &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy &&
          other.source == this.source &&
          other.by == this.by &&
          other.local == this.local);
}

class OrderEventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> uuid;
  final Value<int> orderId;
  final Value<String> fromState;
  final Value<String> toState;
  final Value<DateTime> at;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracy;
  final Value<String> source;
  final Value<String> by;
  final Value<bool> local;
  final Value<int> rowid;
  const OrderEventsCompanion({
    this.uuid = const Value.absent(),
    this.orderId = const Value.absent(),
    this.fromState = const Value.absent(),
    this.toState = const Value.absent(),
    this.at = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.source = const Value.absent(),
    this.by = const Value.absent(),
    this.local = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderEventsCompanion.insert({
    required String uuid,
    required int orderId,
    this.fromState = const Value.absent(),
    required String toState,
    required DateTime at,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.source = const Value.absent(),
    this.by = const Value.absent(),
    this.local = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       orderId = Value(orderId),
       toState = Value(toState),
       at = Value(at);
  static Insertable<EventRow> custom({
    Expression<String>? uuid,
    Expression<int>? orderId,
    Expression<String>? fromState,
    Expression<String>? toState,
    Expression<DateTime>? at,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
    Expression<String>? source,
    Expression<String>? by,
    Expression<bool>? local,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (orderId != null) 'order_id': orderId,
      if (fromState != null) 'from_state': fromState,
      if (toState != null) 'to_state': toState,
      if (at != null) 'at': at,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (source != null) 'source': source,
      if (by != null) 'by': by,
      if (local != null) 'local': local,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderEventsCompanion copyWith({
    Value<String>? uuid,
    Value<int>? orderId,
    Value<String>? fromState,
    Value<String>? toState,
    Value<DateTime>? at,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracy,
    Value<String>? source,
    Value<String>? by,
    Value<bool>? local,
    Value<int>? rowid,
  }) {
    return OrderEventsCompanion(
      uuid: uuid ?? this.uuid,
      orderId: orderId ?? this.orderId,
      fromState: fromState ?? this.fromState,
      toState: toState ?? this.toState,
      at: at ?? this.at,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      source: source ?? this.source,
      by: by ?? this.by,
      local: local ?? this.local,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (fromState.present) {
      map['from_state'] = Variable<String>(fromState.value);
    }
    if (toState.present) {
      map['to_state'] = Variable<String>(toState.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (by.present) {
      map['by'] = Variable<String>(by.value);
    }
    if (local.present) {
      map['local'] = Variable<bool>(local.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderEventsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('orderId: $orderId, ')
          ..write('fromState: $fromState, ')
          ..write('toState: $toState, ')
          ..write('at: $at, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('source: $source, ')
          ..write('by: $by, ')
          ..write('local: $local, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogProductsTable extends CatalogProducts
    with TableInfo<$CatalogProductsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultCodeMeta = const VerificationMeta(
    'defaultCode',
  );
  @override
  late final GeneratedColumn<String> defaultCode = GeneratedColumn<String>(
    'default_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uomMeta = const VerificationMeta('uom');
  @override
  late final GeneratedColumn<String> uom = GeneratedColumn<String>(
    'uom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _uomIdMeta = const VerificationMeta('uomId');
  @override
  late final GeneratedColumn<int> uomId = GeneratedColumn<int>(
    'uom_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _billableDefaultMeta = const VerificationMeta(
    'billableDefault',
  );
  @override
  late final GeneratedColumn<bool> billableDefault = GeneratedColumn<bool>(
    'billable_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("billable_default" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _trackingMeta = const VerificationMeta(
    'tracking',
  );
  @override
  late final GeneratedColumn<String> tracking = GeneratedColumn<String>(
    'tracking',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _vanQtyMeta = const VerificationMeta('vanQty');
  @override
  late final GeneratedColumn<double> vanQty = GeneratedColumn<double>(
    'van_qty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    defaultCode,
    barcode,
    price,
    uom,
    uomId,
    category,
    imageUrl,
    billableDefault,
    tracking,
    vanQty,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('default_code')) {
      context.handle(
        _defaultCodeMeta,
        defaultCode.isAcceptableOrUnknown(
          data['default_code']!,
          _defaultCodeMeta,
        ),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    if (data.containsKey('uom')) {
      context.handle(
        _uomMeta,
        uom.isAcceptableOrUnknown(data['uom']!, _uomMeta),
      );
    }
    if (data.containsKey('uom_id')) {
      context.handle(
        _uomIdMeta,
        uomId.isAcceptableOrUnknown(data['uom_id']!, _uomIdMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('billable_default')) {
      context.handle(
        _billableDefaultMeta,
        billableDefault.isAcceptableOrUnknown(
          data['billable_default']!,
          _billableDefaultMeta,
        ),
      );
    }
    if (data.containsKey('tracking')) {
      context.handle(
        _trackingMeta,
        tracking.isAcceptableOrUnknown(data['tracking']!, _trackingMeta),
      );
    }
    if (data.containsKey('van_qty')) {
      context.handle(
        _vanQtyMeta,
        vanQty.isAcceptableOrUnknown(data['van_qty']!, _vanQtyMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      defaultCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_code'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      uom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uom'],
      )!,
      uomId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uom_id'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      )!,
      billableDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}billable_default'],
      )!,
      tracking: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking'],
      )!,
      vanQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}van_qty'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $CatalogProductsTable createAlias(String alias) {
    return $CatalogProductsTable(attachedDatabase, alias);
  }
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final int id;
  final String name;
  final String defaultCode;
  final String barcode;
  final double price;
  final String uom;
  final int? uomId;
  final String category;
  final String imageUrl;
  final bool billableDefault;
  final String tracking;

  /// Quantity in my van; null when unknown (the product never appeared in a van-stock answer).
  final double? vanQty;
  final DateTime? updatedAt;
  const ProductRow({
    required this.id,
    required this.name,
    required this.defaultCode,
    required this.barcode,
    required this.price,
    required this.uom,
    this.uomId,
    required this.category,
    required this.imageUrl,
    required this.billableDefault,
    required this.tracking,
    this.vanQty,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['default_code'] = Variable<String>(defaultCode);
    map['barcode'] = Variable<String>(barcode);
    map['price'] = Variable<double>(price);
    map['uom'] = Variable<String>(uom);
    if (!nullToAbsent || uomId != null) {
      map['uom_id'] = Variable<int>(uomId);
    }
    map['category'] = Variable<String>(category);
    map['image_url'] = Variable<String>(imageUrl);
    map['billable_default'] = Variable<bool>(billableDefault);
    map['tracking'] = Variable<String>(tracking);
    if (!nullToAbsent || vanQty != null) {
      map['van_qty'] = Variable<double>(vanQty);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  CatalogProductsCompanion toCompanion(bool nullToAbsent) {
    return CatalogProductsCompanion(
      id: Value(id),
      name: Value(name),
      defaultCode: Value(defaultCode),
      barcode: Value(barcode),
      price: Value(price),
      uom: Value(uom),
      uomId: uomId == null && nullToAbsent
          ? const Value.absent()
          : Value(uomId),
      category: Value(category),
      imageUrl: Value(imageUrl),
      billableDefault: Value(billableDefault),
      tracking: Value(tracking),
      vanQty: vanQty == null && nullToAbsent
          ? const Value.absent()
          : Value(vanQty),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory ProductRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      defaultCode: serializer.fromJson<String>(json['defaultCode']),
      barcode: serializer.fromJson<String>(json['barcode']),
      price: serializer.fromJson<double>(json['price']),
      uom: serializer.fromJson<String>(json['uom']),
      uomId: serializer.fromJson<int?>(json['uomId']),
      category: serializer.fromJson<String>(json['category']),
      imageUrl: serializer.fromJson<String>(json['imageUrl']),
      billableDefault: serializer.fromJson<bool>(json['billableDefault']),
      tracking: serializer.fromJson<String>(json['tracking']),
      vanQty: serializer.fromJson<double?>(json['vanQty']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'defaultCode': serializer.toJson<String>(defaultCode),
      'barcode': serializer.toJson<String>(barcode),
      'price': serializer.toJson<double>(price),
      'uom': serializer.toJson<String>(uom),
      'uomId': serializer.toJson<int?>(uomId),
      'category': serializer.toJson<String>(category),
      'imageUrl': serializer.toJson<String>(imageUrl),
      'billableDefault': serializer.toJson<bool>(billableDefault),
      'tracking': serializer.toJson<String>(tracking),
      'vanQty': serializer.toJson<double?>(vanQty),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProductRow copyWith({
    int? id,
    String? name,
    String? defaultCode,
    String? barcode,
    double? price,
    String? uom,
    Value<int?> uomId = const Value.absent(),
    String? category,
    String? imageUrl,
    bool? billableDefault,
    String? tracking,
    Value<double?> vanQty = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProductRow(
    id: id ?? this.id,
    name: name ?? this.name,
    defaultCode: defaultCode ?? this.defaultCode,
    barcode: barcode ?? this.barcode,
    price: price ?? this.price,
    uom: uom ?? this.uom,
    uomId: uomId.present ? uomId.value : this.uomId,
    category: category ?? this.category,
    imageUrl: imageUrl ?? this.imageUrl,
    billableDefault: billableDefault ?? this.billableDefault,
    tracking: tracking ?? this.tracking,
    vanQty: vanQty.present ? vanQty.value : this.vanQty,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProductRow copyWithCompanion(CatalogProductsCompanion data) {
    return ProductRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      defaultCode: data.defaultCode.present
          ? data.defaultCode.value
          : this.defaultCode,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      price: data.price.present ? data.price.value : this.price,
      uom: data.uom.present ? data.uom.value : this.uom,
      uomId: data.uomId.present ? data.uomId.value : this.uomId,
      category: data.category.present ? data.category.value : this.category,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      billableDefault: data.billableDefault.present
          ? data.billableDefault.value
          : this.billableDefault,
      tracking: data.tracking.present ? data.tracking.value : this.tracking,
      vanQty: data.vanQty.present ? data.vanQty.value : this.vanQty,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('price: $price, ')
          ..write('uom: $uom, ')
          ..write('uomId: $uomId, ')
          ..write('category: $category, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('billableDefault: $billableDefault, ')
          ..write('tracking: $tracking, ')
          ..write('vanQty: $vanQty, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    defaultCode,
    barcode,
    price,
    uom,
    uomId,
    category,
    imageUrl,
    billableDefault,
    tracking,
    vanQty,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.defaultCode == this.defaultCode &&
          other.barcode == this.barcode &&
          other.price == this.price &&
          other.uom == this.uom &&
          other.uomId == this.uomId &&
          other.category == this.category &&
          other.imageUrl == this.imageUrl &&
          other.billableDefault == this.billableDefault &&
          other.tracking == this.tracking &&
          other.vanQty == this.vanQty &&
          other.updatedAt == this.updatedAt);
}

class CatalogProductsCompanion extends UpdateCompanion<ProductRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> defaultCode;
  final Value<String> barcode;
  final Value<double> price;
  final Value<String> uom;
  final Value<int?> uomId;
  final Value<String> category;
  final Value<String> imageUrl;
  final Value<bool> billableDefault;
  final Value<String> tracking;
  final Value<double?> vanQty;
  final Value<DateTime?> updatedAt;
  const CatalogProductsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.price = const Value.absent(),
    this.uom = const Value.absent(),
    this.uomId = const Value.absent(),
    this.category = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.billableDefault = const Value.absent(),
    this.tracking = const Value.absent(),
    this.vanQty = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CatalogProductsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.price = const Value.absent(),
    this.uom = const Value.absent(),
    this.uomId = const Value.absent(),
    this.category = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.billableDefault = const Value.absent(),
    this.tracking = const Value.absent(),
    this.vanQty = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ProductRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? defaultCode,
    Expression<String>? barcode,
    Expression<double>? price,
    Expression<String>? uom,
    Expression<int>? uomId,
    Expression<String>? category,
    Expression<String>? imageUrl,
    Expression<bool>? billableDefault,
    Expression<String>? tracking,
    Expression<double>? vanQty,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (defaultCode != null) 'default_code': defaultCode,
      if (barcode != null) 'barcode': barcode,
      if (price != null) 'price': price,
      if (uom != null) 'uom': uom,
      if (uomId != null) 'uom_id': uomId,
      if (category != null) 'category': category,
      if (imageUrl != null) 'image_url': imageUrl,
      if (billableDefault != null) 'billable_default': billableDefault,
      if (tracking != null) 'tracking': tracking,
      if (vanQty != null) 'van_qty': vanQty,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CatalogProductsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? defaultCode,
    Value<String>? barcode,
    Value<double>? price,
    Value<String>? uom,
    Value<int?>? uomId,
    Value<String>? category,
    Value<String>? imageUrl,
    Value<bool>? billableDefault,
    Value<String>? tracking,
    Value<double?>? vanQty,
    Value<DateTime?>? updatedAt,
  }) {
    return CatalogProductsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      defaultCode: defaultCode ?? this.defaultCode,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      uom: uom ?? this.uom,
      uomId: uomId ?? this.uomId,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      billableDefault: billableDefault ?? this.billableDefault,
      tracking: tracking ?? this.tracking,
      vanQty: vanQty ?? this.vanQty,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (defaultCode.present) {
      map['default_code'] = Variable<String>(defaultCode.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (uom.present) {
      map['uom'] = Variable<String>(uom.value);
    }
    if (uomId.present) {
      map['uom_id'] = Variable<int>(uomId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (billableDefault.present) {
      map['billable_default'] = Variable<bool>(billableDefault.value);
    }
    if (tracking.present) {
      map['tracking'] = Variable<String>(tracking.value);
    }
    if (vanQty.present) {
      map['van_qty'] = Variable<double>(vanQty.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogProductsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('price: $price, ')
          ..write('uom: $uom, ')
          ..write('uomId: $uomId, ')
          ..write('category: $category, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('billableDefault: $billableDefault, ')
          ..write('tracking: $tracking, ')
          ..write('vanQty: $vanQty, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TrackingPointsTable extends TrackingPoints
    with TableInfo<$TrackingPointsTable, TrackingPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackingPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<double> speed = GeneratedColumn<double>(
    'speed',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headingMeta = const VerificationMeta(
    'heading',
  );
  @override
  late final GeneratedColumn<double> heading = GeneratedColumn<double>(
    'heading',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _altitudeMeta = const VerificationMeta(
    'altitude',
  );
  @override
  late final GeneratedColumn<double> altitude = GeneratedColumn<double>(
    'altitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batteryMeta = const VerificationMeta(
    'battery',
  );
  @override
  late final GeneratedColumn<int> battery = GeneratedColumn<int>(
    'battery',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chargingMeta = const VerificationMeta(
    'charging',
  );
  @override
  late final GeneratedColumn<bool> charging = GeneratedColumn<bool>(
    'charging',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("charging" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _networkMeta = const VerificationMeta(
    'network',
  );
  @override
  late final GeneratedColumn<String> network = GeneratedColumn<String>(
    'network',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _movingMeta = const VerificationMeta('moving');
  @override
  late final GeneratedColumn<bool> moving = GeneratedColumn<bool>(
    'moving',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("moving" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    uuid,
    lat,
    lng,
    accuracy,
    speed,
    heading,
    altitude,
    battery,
    charging,
    network,
    orderId,
    moving,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracking_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackingPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    }
    if (data.containsKey('heading')) {
      context.handle(
        _headingMeta,
        heading.isAcceptableOrUnknown(data['heading']!, _headingMeta),
      );
    }
    if (data.containsKey('altitude')) {
      context.handle(
        _altitudeMeta,
        altitude.isAcceptableOrUnknown(data['altitude']!, _altitudeMeta),
      );
    }
    if (data.containsKey('battery')) {
      context.handle(
        _batteryMeta,
        battery.isAcceptableOrUnknown(data['battery']!, _batteryMeta),
      );
    }
    if (data.containsKey('charging')) {
      context.handle(
        _chargingMeta,
        charging.isAcceptableOrUnknown(data['charging']!, _chargingMeta),
      );
    }
    if (data.containsKey('network')) {
      context.handle(
        _networkMeta,
        network.isAcceptableOrUnknown(data['network']!, _networkMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('moving')) {
      context.handle(
        _movingMeta,
        moving.isAcceptableOrUnknown(data['moving']!, _movingMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  TrackingPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackingPointRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed'],
      ),
      heading: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heading'],
      ),
      altitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude'],
      ),
      battery: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battery'],
      ),
      charging: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}charging'],
      )!,
      network: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}network'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      ),
      moving: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}moving'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $TrackingPointsTable createAlias(String alias) {
    return $TrackingPointsTable(attachedDatabase, alias);
  }
}

class TrackingPointRow extends DataClass
    implements Insertable<TrackingPointRow> {
  final int seq;
  final String uuid;
  final double lat;
  final double lng;
  final double? accuracy;
  final double? speed;
  final double? heading;
  final double? altitude;
  final int? battery;
  final bool charging;
  final String network;
  final int? orderId;
  final bool moving;
  final DateTime recordedAt;
  const TrackingPointRow({
    required this.seq,
    required this.uuid,
    required this.lat,
    required this.lng,
    this.accuracy,
    this.speed,
    this.heading,
    this.altitude,
    this.battery,
    required this.charging,
    required this.network,
    this.orderId,
    required this.moving,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['uuid'] = Variable<String>(uuid);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    if (!nullToAbsent || speed != null) {
      map['speed'] = Variable<double>(speed);
    }
    if (!nullToAbsent || heading != null) {
      map['heading'] = Variable<double>(heading);
    }
    if (!nullToAbsent || altitude != null) {
      map['altitude'] = Variable<double>(altitude);
    }
    if (!nullToAbsent || battery != null) {
      map['battery'] = Variable<int>(battery);
    }
    map['charging'] = Variable<bool>(charging);
    map['network'] = Variable<String>(network);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<int>(orderId);
    }
    map['moving'] = Variable<bool>(moving);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  TrackingPointsCompanion toCompanion(bool nullToAbsent) {
    return TrackingPointsCompanion(
      seq: Value(seq),
      uuid: Value(uuid),
      lat: Value(lat),
      lng: Value(lng),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      speed: speed == null && nullToAbsent
          ? const Value.absent()
          : Value(speed),
      heading: heading == null && nullToAbsent
          ? const Value.absent()
          : Value(heading),
      altitude: altitude == null && nullToAbsent
          ? const Value.absent()
          : Value(altitude),
      battery: battery == null && nullToAbsent
          ? const Value.absent()
          : Value(battery),
      charging: Value(charging),
      network: Value(network),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      moving: Value(moving),
      recordedAt: Value(recordedAt),
    );
  }

  factory TrackingPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackingPointRow(
      seq: serializer.fromJson<int>(json['seq']),
      uuid: serializer.fromJson<String>(json['uuid']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      speed: serializer.fromJson<double?>(json['speed']),
      heading: serializer.fromJson<double?>(json['heading']),
      altitude: serializer.fromJson<double?>(json['altitude']),
      battery: serializer.fromJson<int?>(json['battery']),
      charging: serializer.fromJson<bool>(json['charging']),
      network: serializer.fromJson<String>(json['network']),
      orderId: serializer.fromJson<int?>(json['orderId']),
      moving: serializer.fromJson<bool>(json['moving']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'uuid': serializer.toJson<String>(uuid),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'accuracy': serializer.toJson<double?>(accuracy),
      'speed': serializer.toJson<double?>(speed),
      'heading': serializer.toJson<double?>(heading),
      'altitude': serializer.toJson<double?>(altitude),
      'battery': serializer.toJson<int?>(battery),
      'charging': serializer.toJson<bool>(charging),
      'network': serializer.toJson<String>(network),
      'orderId': serializer.toJson<int?>(orderId),
      'moving': serializer.toJson<bool>(moving),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  TrackingPointRow copyWith({
    int? seq,
    String? uuid,
    double? lat,
    double? lng,
    Value<double?> accuracy = const Value.absent(),
    Value<double?> speed = const Value.absent(),
    Value<double?> heading = const Value.absent(),
    Value<double?> altitude = const Value.absent(),
    Value<int?> battery = const Value.absent(),
    bool? charging,
    String? network,
    Value<int?> orderId = const Value.absent(),
    bool? moving,
    DateTime? recordedAt,
  }) => TrackingPointRow(
    seq: seq ?? this.seq,
    uuid: uuid ?? this.uuid,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    speed: speed.present ? speed.value : this.speed,
    heading: heading.present ? heading.value : this.heading,
    altitude: altitude.present ? altitude.value : this.altitude,
    battery: battery.present ? battery.value : this.battery,
    charging: charging ?? this.charging,
    network: network ?? this.network,
    orderId: orderId.present ? orderId.value : this.orderId,
    moving: moving ?? this.moving,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  TrackingPointRow copyWithCompanion(TrackingPointsCompanion data) {
    return TrackingPointRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      speed: data.speed.present ? data.speed.value : this.speed,
      heading: data.heading.present ? data.heading.value : this.heading,
      altitude: data.altitude.present ? data.altitude.value : this.altitude,
      battery: data.battery.present ? data.battery.value : this.battery,
      charging: data.charging.present ? data.charging.value : this.charging,
      network: data.network.present ? data.network.value : this.network,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      moving: data.moving.present ? data.moving.value : this.moving,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackingPointRow(')
          ..write('seq: $seq, ')
          ..write('uuid: $uuid, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracy: $accuracy, ')
          ..write('speed: $speed, ')
          ..write('heading: $heading, ')
          ..write('altitude: $altitude, ')
          ..write('battery: $battery, ')
          ..write('charging: $charging, ')
          ..write('network: $network, ')
          ..write('orderId: $orderId, ')
          ..write('moving: $moving, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    uuid,
    lat,
    lng,
    accuracy,
    speed,
    heading,
    altitude,
    battery,
    charging,
    network,
    orderId,
    moving,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackingPointRow &&
          other.seq == this.seq &&
          other.uuid == this.uuid &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.accuracy == this.accuracy &&
          other.speed == this.speed &&
          other.heading == this.heading &&
          other.altitude == this.altitude &&
          other.battery == this.battery &&
          other.charging == this.charging &&
          other.network == this.network &&
          other.orderId == this.orderId &&
          other.moving == this.moving &&
          other.recordedAt == this.recordedAt);
}

class TrackingPointsCompanion extends UpdateCompanion<TrackingPointRow> {
  final Value<int> seq;
  final Value<String> uuid;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double?> accuracy;
  final Value<double?> speed;
  final Value<double?> heading;
  final Value<double?> altitude;
  final Value<int?> battery;
  final Value<bool> charging;
  final Value<String> network;
  final Value<int?> orderId;
  final Value<bool> moving;
  final Value<DateTime> recordedAt;
  const TrackingPointsCompanion({
    this.seq = const Value.absent(),
    this.uuid = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.speed = const Value.absent(),
    this.heading = const Value.absent(),
    this.altitude = const Value.absent(),
    this.battery = const Value.absent(),
    this.charging = const Value.absent(),
    this.network = const Value.absent(),
    this.orderId = const Value.absent(),
    this.moving = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  TrackingPointsCompanion.insert({
    this.seq = const Value.absent(),
    required String uuid,
    required double lat,
    required double lng,
    this.accuracy = const Value.absent(),
    this.speed = const Value.absent(),
    this.heading = const Value.absent(),
    this.altitude = const Value.absent(),
    this.battery = const Value.absent(),
    this.charging = const Value.absent(),
    this.network = const Value.absent(),
    this.orderId = const Value.absent(),
    this.moving = const Value.absent(),
    required DateTime recordedAt,
  }) : uuid = Value(uuid),
       lat = Value(lat),
       lng = Value(lng),
       recordedAt = Value(recordedAt);
  static Insertable<TrackingPointRow> custom({
    Expression<int>? seq,
    Expression<String>? uuid,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? accuracy,
    Expression<double>? speed,
    Expression<double>? heading,
    Expression<double>? altitude,
    Expression<int>? battery,
    Expression<bool>? charging,
    Expression<String>? network,
    Expression<int>? orderId,
    Expression<bool>? moving,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (uuid != null) 'uuid': uuid,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracy != null) 'accuracy': accuracy,
      if (speed != null) 'speed': speed,
      if (heading != null) 'heading': heading,
      if (altitude != null) 'altitude': altitude,
      if (battery != null) 'battery': battery,
      if (charging != null) 'charging': charging,
      if (network != null) 'network': network,
      if (orderId != null) 'order_id': orderId,
      if (moving != null) 'moving': moving,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  TrackingPointsCompanion copyWith({
    Value<int>? seq,
    Value<String>? uuid,
    Value<double>? lat,
    Value<double>? lng,
    Value<double?>? accuracy,
    Value<double?>? speed,
    Value<double?>? heading,
    Value<double?>? altitude,
    Value<int?>? battery,
    Value<bool>? charging,
    Value<String>? network,
    Value<int?>? orderId,
    Value<bool>? moving,
    Value<DateTime>? recordedAt,
  }) {
    return TrackingPointsCompanion(
      seq: seq ?? this.seq,
      uuid: uuid ?? this.uuid,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracy: accuracy ?? this.accuracy,
      speed: speed ?? this.speed,
      heading: heading ?? this.heading,
      altitude: altitude ?? this.altitude,
      battery: battery ?? this.battery,
      charging: charging ?? this.charging,
      network: network ?? this.network,
      orderId: orderId ?? this.orderId,
      moving: moving ?? this.moving,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (speed.present) {
      map['speed'] = Variable<double>(speed.value);
    }
    if (heading.present) {
      map['heading'] = Variable<double>(heading.value);
    }
    if (altitude.present) {
      map['altitude'] = Variable<double>(altitude.value);
    }
    if (battery.present) {
      map['battery'] = Variable<int>(battery.value);
    }
    if (charging.present) {
      map['charging'] = Variable<bool>(charging.value);
    }
    if (network.present) {
      map['network'] = Variable<String>(network.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (moving.present) {
      map['moving'] = Variable<bool>(moving.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackingPointsCompanion(')
          ..write('seq: $seq, ')
          ..write('uuid: $uuid, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracy: $accuracy, ')
          ..write('speed: $speed, ')
          ..write('heading: $heading, ')
          ..write('altitude: $altitude, ')
          ..write('battery: $battery, ')
          ..write('charging: $charging, ')
          ..write('network: $network, ')
          ..write('orderId: $orderId, ')
          ..write('moving: $moving, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $OutboxOpsTable extends OutboxOps
    with TableInfo<$OutboxOpsTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxOpsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceTimeMeta = const VerificationMeta(
    'deviceTime',
  );
  @override
  late final GeneratedColumn<DateTime> deviceTime = GeneratedColumn<DateTime>(
    'device_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCodeMeta = const VerificationMeta(
    'lastCode',
  );
  @override
  late final GeneratedColumn<String> lastCode = GeneratedColumn<String>(
    'last_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    uuid,
    type,
    orderId,
    payload,
    deviceTime,
    status,
    attempts,
    lastError,
    lastCode,
    createdAt,
    nextAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('device_time')) {
      context.handle(
        _deviceTimeMeta,
        deviceTime.isAcceptableOrUnknown(data['device_time']!, _deviceTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceTimeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('last_code')) {
      context.handle(
        _lastCodeMeta,
        lastCode.isAcceptableOrUnknown(data['last_code']!, _lastCodeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      deviceTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}device_time'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      lastCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_code'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
    );
  }

  @override
  $OutboxOpsTable createAlias(String alias) {
    return $OutboxOpsTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String uuid;
  final String type;
  final int? orderId;
  final String payload;
  final DateTime deviceTime;

  /// `pending`, `sending`, `applied`, `rejected`, `conflict`.
  final String status;
  final int attempts;
  final String? lastError;
  final String? lastCode;
  final DateTime createdAt;
  final DateTime? nextAttemptAt;
  const OutboxRow({
    required this.seq,
    required this.uuid,
    required this.type,
    this.orderId,
    required this.payload,
    required this.deviceTime,
    required this.status,
    required this.attempts,
    this.lastError,
    this.lastCode,
    required this.createdAt,
    this.nextAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['uuid'] = Variable<String>(uuid);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<int>(orderId);
    }
    map['payload'] = Variable<String>(payload);
    map['device_time'] = Variable<DateTime>(deviceTime);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || lastCode != null) {
      map['last_code'] = Variable<String>(lastCode);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    return map;
  }

  OutboxOpsCompanion toCompanion(bool nullToAbsent) {
    return OutboxOpsCompanion(
      seq: Value(seq),
      uuid: Value(uuid),
      type: Value(type),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      payload: Value(payload),
      deviceTime: Value(deviceTime),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      lastCode: lastCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCode),
      createdAt: Value(createdAt),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      uuid: serializer.fromJson<String>(json['uuid']),
      type: serializer.fromJson<String>(json['type']),
      orderId: serializer.fromJson<int?>(json['orderId']),
      payload: serializer.fromJson<String>(json['payload']),
      deviceTime: serializer.fromJson<DateTime>(json['deviceTime']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      lastCode: serializer.fromJson<String?>(json['lastCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'uuid': serializer.toJson<String>(uuid),
      'type': serializer.toJson<String>(type),
      'orderId': serializer.toJson<int?>(orderId),
      'payload': serializer.toJson<String>(payload),
      'deviceTime': serializer.toJson<DateTime>(deviceTime),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'lastCode': serializer.toJson<String?>(lastCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
    };
  }

  OutboxRow copyWith({
    int? seq,
    String? uuid,
    String? type,
    Value<int?> orderId = const Value.absent(),
    String? payload,
    DateTime? deviceTime,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<String?> lastCode = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
  }) => OutboxRow(
    seq: seq ?? this.seq,
    uuid: uuid ?? this.uuid,
    type: type ?? this.type,
    orderId: orderId.present ? orderId.value : this.orderId,
    payload: payload ?? this.payload,
    deviceTime: deviceTime ?? this.deviceTime,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    lastCode: lastCode.present ? lastCode.value : this.lastCode,
    createdAt: createdAt ?? this.createdAt,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
  );
  OutboxRow copyWithCompanion(OutboxOpsCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      type: data.type.present ? data.type.value : this.type,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      payload: data.payload.present ? data.payload.value : this.payload,
      deviceTime: data.deviceTime.present
          ? data.deviceTime.value
          : this.deviceTime,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      lastCode: data.lastCode.present ? data.lastCode.value : this.lastCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('uuid: $uuid, ')
          ..write('type: $type, ')
          ..write('orderId: $orderId, ')
          ..write('payload: $payload, ')
          ..write('deviceTime: $deviceTime, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('lastCode: $lastCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('nextAttemptAt: $nextAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    uuid,
    type,
    orderId,
    payload,
    deviceTime,
    status,
    attempts,
    lastError,
    lastCode,
    createdAt,
    nextAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.uuid == this.uuid &&
          other.type == this.type &&
          other.orderId == this.orderId &&
          other.payload == this.payload &&
          other.deviceTime == this.deviceTime &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.lastCode == this.lastCode &&
          other.createdAt == this.createdAt &&
          other.nextAttemptAt == this.nextAttemptAt);
}

class OutboxOpsCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> uuid;
  final Value<String> type;
  final Value<int?> orderId;
  final Value<String> payload;
  final Value<DateTime> deviceTime;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String?> lastCode;
  final Value<DateTime> createdAt;
  final Value<DateTime?> nextAttemptAt;
  const OutboxOpsCompanion({
    this.seq = const Value.absent(),
    this.uuid = const Value.absent(),
    this.type = const Value.absent(),
    this.orderId = const Value.absent(),
    this.payload = const Value.absent(),
    this.deviceTime = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
  });
  OutboxOpsCompanion.insert({
    this.seq = const Value.absent(),
    required String uuid,
    required String type,
    this.orderId = const Value.absent(),
    required String payload,
    required DateTime deviceTime,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastCode = const Value.absent(),
    required DateTime createdAt,
    this.nextAttemptAt = const Value.absent(),
  }) : uuid = Value(uuid),
       type = Value(type),
       payload = Value(payload),
       deviceTime = Value(deviceTime),
       createdAt = Value(createdAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? uuid,
    Expression<String>? type,
    Expression<int>? orderId,
    Expression<String>? payload,
    Expression<DateTime>? deviceTime,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? lastCode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? nextAttemptAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (uuid != null) 'uuid': uuid,
      if (type != null) 'type': type,
      if (orderId != null) 'order_id': orderId,
      if (payload != null) 'payload': payload,
      if (deviceTime != null) 'device_time': deviceTime,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (lastCode != null) 'last_code': lastCode,
      if (createdAt != null) 'created_at': createdAt,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
    });
  }

  OutboxOpsCompanion copyWith({
    Value<int>? seq,
    Value<String>? uuid,
    Value<String>? type,
    Value<int?>? orderId,
    Value<String>? payload,
    Value<DateTime>? deviceTime,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String?>? lastCode,
    Value<DateTime>? createdAt,
    Value<DateTime?>? nextAttemptAt,
  }) {
    return OutboxOpsCompanion(
      seq: seq ?? this.seq,
      uuid: uuid ?? this.uuid,
      type: type ?? this.type,
      orderId: orderId ?? this.orderId,
      payload: payload ?? this.payload,
      deviceTime: deviceTime ?? this.deviceTime,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      lastCode: lastCode ?? this.lastCode,
      createdAt: createdAt ?? this.createdAt,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (deviceTime.present) {
      map['device_time'] = Variable<DateTime>(deviceTime.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (lastCode.present) {
      map['last_code'] = Variable<String>(lastCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOpsCompanion(')
          ..write('seq: $seq, ')
          ..write('uuid: $uuid, ')
          ..write('type: $type, ')
          ..write('orderId: $orderId, ')
          ..write('payload: $payload, ')
          ..write('deviceTime: $deviceTime, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('lastCode: $lastCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('nextAttemptAt: $nextAttemptAt')
          ..write(')'))
        .toString();
  }
}

class $KeyValuesTable extends KeyValues
    with TableInfo<$KeyValuesTable, KeyValueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'key_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeyValueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KeyValueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyValueRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $KeyValuesTable createAlias(String alias) {
    return $KeyValuesTable(attachedDatabase, alias);
  }
}

class KeyValueRow extends DataClass implements Insertable<KeyValueRow> {
  final String key;
  final String value;
  const KeyValueRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KeyValuesCompanion toCompanion(bool nullToAbsent) {
    return KeyValuesCompanion(key: Value(key), value: Value(value));
  }

  factory KeyValueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyValueRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KeyValueRow copyWith({String? key, String? value}) =>
      KeyValueRow(key: key ?? this.key, value: value ?? this.value);
  KeyValueRow copyWithCompanion(KeyValuesCompanion data) {
    return KeyValueRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyValueRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyValueRow &&
          other.key == this.key &&
          other.value == this.value);
}

class KeyValuesCompanion extends UpdateCompanion<KeyValueRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KeyValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeyValuesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KeyValueRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeyValuesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KeyValuesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeyValuesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $OrderMaterialsTable orderMaterials = $OrderMaterialsTable(this);
  late final $OrderPhotosTable orderPhotos = $OrderPhotosTable(this);
  late final $OrderSignaturesTable orderSignatures = $OrderSignaturesTable(
    this,
  );
  late final $OrderChecklistTable orderChecklist = $OrderChecklistTable(this);
  late final $OrderTimeLogsTable orderTimeLogs = $OrderTimeLogsTable(this);
  late final $OrderEventsTable orderEvents = $OrderEventsTable(this);
  late final $CatalogProductsTable catalogProducts = $CatalogProductsTable(
    this,
  );
  late final $TrackingPointsTable trackingPoints = $TrackingPointsTable(this);
  late final $OutboxOpsTable outboxOps = $OutboxOpsTable(this);
  late final $KeyValuesTable keyValues = $KeyValuesTable(this);
  late final Index ordersState = Index(
    'orders_state',
    'CREATE INDEX orders_state ON orders (state)',
  );
  late final Index ordersScheduled = Index(
    'orders_scheduled',
    'CREATE INDEX orders_scheduled ON orders (scheduled_start)',
  );
  late final Index materialsOrder = Index(
    'materials_order',
    'CREATE INDEX materials_order ON order_materials (order_id)',
  );
  late final Index photosOrder = Index(
    'photos_order',
    'CREATE INDEX photos_order ON order_photos (order_id)',
  );
  late final Index timelogsOrder = Index(
    'timelogs_order',
    'CREATE INDEX timelogs_order ON order_time_logs (order_id)',
  );
  late final Index eventsOrder = Index(
    'events_order',
    'CREATE INDEX events_order ON order_events (order_id)',
  );
  late final Index productsName = Index(
    'products_name',
    'CREATE INDEX products_name ON catalog_products (name)',
  );
  late final Index productsCode = Index(
    'products_code',
    'CREATE INDEX products_code ON catalog_products (default_code)',
  );
  late final Index productsBarcode = Index(
    'products_barcode',
    'CREATE INDEX products_barcode ON catalog_products (barcode)',
  );
  late final Index trackingRecorded = Index(
    'tracking_recorded',
    'CREATE INDEX tracking_recorded ON tracking_points (recorded_at)',
  );
  late final Index outboxStatus = Index(
    'outbox_status',
    'CREATE INDEX outbox_status ON outbox_ops (status)',
  );
  late final Index outboxOrder = Index(
    'outbox_order',
    'CREATE INDEX outbox_order ON outbox_ops (order_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    orders,
    orderMaterials,
    orderPhotos,
    orderSignatures,
    orderChecklist,
    orderTimeLogs,
    orderEvents,
    catalogProducts,
    trackingPoints,
    outboxOps,
    keyValues,
    ordersState,
    ordersScheduled,
    materialsOrder,
    photosOrder,
    timelogsOrder,
    eventsOrder,
    productsName,
    productsCode,
    productsBarcode,
    trackingRecorded,
    outboxStatus,
    outboxOrder,
  ];
}

typedef $$OrdersTableCreateCompanionBuilder =
    OrdersCompanion Function({
      Value<int> id,
      Value<String> name,
      required String state,
      required String serverState,
      Value<DateTime?> scheduledStart,
      Value<DateTime?> updatedAt,
      Value<int> priority,
      Value<bool> assigned,
      Value<bool> claimPending,
      Value<bool> removed,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> distanceKm,
      required String json,
    });
typedef $$OrdersTableUpdateCompanionBuilder =
    OrdersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> state,
      Value<String> serverState,
      Value<DateTime?> scheduledStart,
      Value<DateTime?> updatedAt,
      Value<int> priority,
      Value<bool> assigned,
      Value<bool> claimPending,
      Value<bool> removed,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> distanceKm,
      Value<String> json,
    });

class $$OrdersTableFilterComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverState => $composableBuilder(
    column: $table.serverState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledStart => $composableBuilder(
    column: $table.scheduledStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get assigned => $composableBuilder(
    column: $table.assigned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get claimPending => $composableBuilder(
    column: $table.claimPending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverState => $composableBuilder(
    column: $table.serverState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledStart => $composableBuilder(
    column: $table.scheduledStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get assigned => $composableBuilder(
    column: $table.assigned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get claimPending => $composableBuilder(
    column: $table.claimPending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get serverState => $composableBuilder(
    column: $table.serverState,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledStart => $composableBuilder(
    column: $table.scheduledStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get assigned =>
      $composableBuilder(column: $table.assigned, builder: (column) => column);

  GeneratedColumn<bool> get claimPending => $composableBuilder(
    column: $table.claimPending,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get removed =>
      $composableBuilder(column: $table.removed, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$OrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrdersTable,
          OrderRow,
          $$OrdersTableFilterComposer,
          $$OrdersTableOrderingComposer,
          $$OrdersTableAnnotationComposer,
          $$OrdersTableCreateCompanionBuilder,
          $$OrdersTableUpdateCompanionBuilder,
          (OrderRow, BaseReferences<_$AppDatabase, $OrdersTable, OrderRow>),
          OrderRow,
          PrefetchHooks Function()
        > {
  $$OrdersTableTableManager(_$AppDatabase db, $OrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> serverState = const Value.absent(),
                Value<DateTime?> scheduledStart = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> assigned = const Value.absent(),
                Value<bool> claimPending = const Value.absent(),
                Value<bool> removed = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
                Value<String> json = const Value.absent(),
              }) => OrdersCompanion(
                id: id,
                name: name,
                state: state,
                serverState: serverState,
                scheduledStart: scheduledStart,
                updatedAt: updatedAt,
                priority: priority,
                assigned: assigned,
                claimPending: claimPending,
                removed: removed,
                latitude: latitude,
                longitude: longitude,
                distanceKm: distanceKm,
                json: json,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                required String state,
                required String serverState,
                Value<DateTime?> scheduledStart = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> assigned = const Value.absent(),
                Value<bool> claimPending = const Value.absent(),
                Value<bool> removed = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
                required String json,
              }) => OrdersCompanion.insert(
                id: id,
                name: name,
                state: state,
                serverState: serverState,
                scheduledStart: scheduledStart,
                updatedAt: updatedAt,
                priority: priority,
                assigned: assigned,
                claimPending: claimPending,
                removed: removed,
                latitude: latitude,
                longitude: longitude,
                distanceKm: distanceKm,
                json: json,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrdersTable,
      OrderRow,
      $$OrdersTableFilterComposer,
      $$OrdersTableOrderingComposer,
      $$OrdersTableAnnotationComposer,
      $$OrdersTableCreateCompanionBuilder,
      $$OrdersTableUpdateCompanionBuilder,
      (OrderRow, BaseReferences<_$AppDatabase, $OrdersTable, OrderRow>),
      OrderRow,
      PrefetchHooks Function()
    >;
typedef $$OrderMaterialsTableCreateCompanionBuilder =
    OrderMaterialsCompanion Function({
      required String uuid,
      required int orderId,
      Value<int?> serverId,
      required int productId,
      Value<String> name,
      Value<String> defaultCode,
      Value<String> barcode,
      Value<double> qty,
      Value<String> uom,
      Value<double> unitPrice,
      Value<bool> billable,
      Value<String> note,
      Value<bool> consumed,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$OrderMaterialsTableUpdateCompanionBuilder =
    OrderMaterialsCompanion Function({
      Value<String> uuid,
      Value<int> orderId,
      Value<int?> serverId,
      Value<int> productId,
      Value<String> name,
      Value<String> defaultCode,
      Value<String> barcode,
      Value<double> qty,
      Value<String> uom,
      Value<double> unitPrice,
      Value<bool> billable,
      Value<String> note,
      Value<bool> consumed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$OrderMaterialsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderMaterialsTable> {
  $$OrderMaterialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultCode => $composableBuilder(
    column: $table.defaultCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uom => $composableBuilder(
    column: $table.uom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get billable => $composableBuilder(
    column: $table.billable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get consumed => $composableBuilder(
    column: $table.consumed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderMaterialsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderMaterialsTable> {
  $$OrderMaterialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCode => $composableBuilder(
    column: $table.defaultCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uom => $composableBuilder(
    column: $table.uom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get billable => $composableBuilder(
    column: $table.billable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get consumed => $composableBuilder(
    column: $table.consumed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderMaterialsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderMaterialsTable> {
  $$OrderMaterialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get defaultCode => $composableBuilder(
    column: $table.defaultCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<String> get uom =>
      $composableBuilder(column: $table.uom, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<bool> get billable =>
      $composableBuilder(column: $table.billable, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get consumed =>
      $composableBuilder(column: $table.consumed, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OrderMaterialsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderMaterialsTable,
          MaterialRow,
          $$OrderMaterialsTableFilterComposer,
          $$OrderMaterialsTableOrderingComposer,
          $$OrderMaterialsTableAnnotationComposer,
          $$OrderMaterialsTableCreateCompanionBuilder,
          $$OrderMaterialsTableUpdateCompanionBuilder,
          (
            MaterialRow,
            BaseReferences<_$AppDatabase, $OrderMaterialsTable, MaterialRow>,
          ),
          MaterialRow,
          PrefetchHooks Function()
        > {
  $$OrderMaterialsTableTableManager(
    _$AppDatabase db,
    $OrderMaterialsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderMaterialsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderMaterialsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderMaterialsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<int> orderId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> defaultCode = const Value.absent(),
                Value<String> barcode = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<String> uom = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<bool> billable = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> consumed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderMaterialsCompanion(
                uuid: uuid,
                orderId: orderId,
                serverId: serverId,
                productId: productId,
                name: name,
                defaultCode: defaultCode,
                barcode: barcode,
                qty: qty,
                uom: uom,
                unitPrice: unitPrice,
                billable: billable,
                note: note,
                consumed: consumed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required int orderId,
                Value<int?> serverId = const Value.absent(),
                required int productId,
                Value<String> name = const Value.absent(),
                Value<String> defaultCode = const Value.absent(),
                Value<String> barcode = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<String> uom = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<bool> billable = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> consumed = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OrderMaterialsCompanion.insert(
                uuid: uuid,
                orderId: orderId,
                serverId: serverId,
                productId: productId,
                name: name,
                defaultCode: defaultCode,
                barcode: barcode,
                qty: qty,
                uom: uom,
                unitPrice: unitPrice,
                billable: billable,
                note: note,
                consumed: consumed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderMaterialsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderMaterialsTable,
      MaterialRow,
      $$OrderMaterialsTableFilterComposer,
      $$OrderMaterialsTableOrderingComposer,
      $$OrderMaterialsTableAnnotationComposer,
      $$OrderMaterialsTableCreateCompanionBuilder,
      $$OrderMaterialsTableUpdateCompanionBuilder,
      (
        MaterialRow,
        BaseReferences<_$AppDatabase, $OrderMaterialsTable, MaterialRow>,
      ),
      MaterialRow,
      PrefetchHooks Function()
    >;
typedef $$OrderPhotosTableCreateCompanionBuilder =
    OrderPhotosCompanion Function({
      required String uuid,
      required int orderId,
      Value<int?> serverId,
      Value<String> kind,
      Value<String> caption,
      Value<DateTime?> takenAt,
      Value<String> thumbUrl,
      Value<String> url,
      Value<String?> filePath,
      Value<String> uploadState,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<int> rowid,
    });
typedef $$OrderPhotosTableUpdateCompanionBuilder =
    OrderPhotosCompanion Function({
      Value<String> uuid,
      Value<int> orderId,
      Value<int?> serverId,
      Value<String> kind,
      Value<String> caption,
      Value<DateTime?> takenAt,
      Value<String> thumbUrl,
      Value<String> url,
      Value<String?> filePath,
      Value<String> uploadState,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<int> rowid,
    });

class $$OrderPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $OrderPhotosTable> {
  $$OrderPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderPhotosTable> {
  $$OrderPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderPhotosTable> {
  $$OrderPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get thumbUrl =>
      $composableBuilder(column: $table.thumbUrl, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);
}

class $$OrderPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderPhotosTable,
          PhotoRow,
          $$OrderPhotosTableFilterComposer,
          $$OrderPhotosTableOrderingComposer,
          $$OrderPhotosTableAnnotationComposer,
          $$OrderPhotosTableCreateCompanionBuilder,
          $$OrderPhotosTableUpdateCompanionBuilder,
          (
            PhotoRow,
            BaseReferences<_$AppDatabase, $OrderPhotosTable, PhotoRow>,
          ),
          PhotoRow,
          PrefetchHooks Function()
        > {
  $$OrderPhotosTableTableManager(_$AppDatabase db, $OrderPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<int> orderId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<String> thumbUrl = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderPhotosCompanion(
                uuid: uuid,
                orderId: orderId,
                serverId: serverId,
                kind: kind,
                caption: caption,
                takenAt: takenAt,
                thumbUrl: thumbUrl,
                url: url,
                filePath: filePath,
                uploadState: uploadState,
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required int orderId,
                Value<int?> serverId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<String> thumbUrl = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderPhotosCompanion.insert(
                uuid: uuid,
                orderId: orderId,
                serverId: serverId,
                kind: kind,
                caption: caption,
                takenAt: takenAt,
                thumbUrl: thumbUrl,
                url: url,
                filePath: filePath,
                uploadState: uploadState,
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderPhotosTable,
      PhotoRow,
      $$OrderPhotosTableFilterComposer,
      $$OrderPhotosTableOrderingComposer,
      $$OrderPhotosTableAnnotationComposer,
      $$OrderPhotosTableCreateCompanionBuilder,
      $$OrderPhotosTableUpdateCompanionBuilder,
      (PhotoRow, BaseReferences<_$AppDatabase, $OrderPhotosTable, PhotoRow>),
      PhotoRow,
      PrefetchHooks Function()
    >;
typedef $$OrderSignaturesTableCreateCompanionBuilder =
    OrderSignaturesCompanion Function({
      Value<int> orderId,
      Value<String> signerName,
      Value<DateTime?> signedAt,
      Value<String> url,
      Value<String?> filePath,
      Value<String> uploadState,
    });
typedef $$OrderSignaturesTableUpdateCompanionBuilder =
    OrderSignaturesCompanion Function({
      Value<int> orderId,
      Value<String> signerName,
      Value<DateTime?> signedAt,
      Value<String> url,
      Value<String?> filePath,
      Value<String> uploadState,
    });

class $$OrderSignaturesTableFilterComposer
    extends Composer<_$AppDatabase, $OrderSignaturesTable> {
  $$OrderSignaturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signerName => $composableBuilder(
    column: $table.signerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get signedAt => $composableBuilder(
    column: $table.signedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderSignaturesTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderSignaturesTable> {
  $$OrderSignaturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signerName => $composableBuilder(
    column: $table.signerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get signedAt => $composableBuilder(
    column: $table.signedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderSignaturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderSignaturesTable> {
  $$OrderSignaturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get signerName => $composableBuilder(
    column: $table.signerName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get signedAt =>
      $composableBuilder(column: $table.signedAt, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => column,
  );
}

class $$OrderSignaturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderSignaturesTable,
          SignatureRow,
          $$OrderSignaturesTableFilterComposer,
          $$OrderSignaturesTableOrderingComposer,
          $$OrderSignaturesTableAnnotationComposer,
          $$OrderSignaturesTableCreateCompanionBuilder,
          $$OrderSignaturesTableUpdateCompanionBuilder,
          (
            SignatureRow,
            BaseReferences<_$AppDatabase, $OrderSignaturesTable, SignatureRow>,
          ),
          SignatureRow,
          PrefetchHooks Function()
        > {
  $$OrderSignaturesTableTableManager(
    _$AppDatabase db,
    $OrderSignaturesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderSignaturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderSignaturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderSignaturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> orderId = const Value.absent(),
                Value<String> signerName = const Value.absent(),
                Value<DateTime?> signedAt = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
              }) => OrderSignaturesCompanion(
                orderId: orderId,
                signerName: signerName,
                signedAt: signedAt,
                url: url,
                filePath: filePath,
                uploadState: uploadState,
              ),
          createCompanionCallback:
              ({
                Value<int> orderId = const Value.absent(),
                Value<String> signerName = const Value.absent(),
                Value<DateTime?> signedAt = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
              }) => OrderSignaturesCompanion.insert(
                orderId: orderId,
                signerName: signerName,
                signedAt: signedAt,
                url: url,
                filePath: filePath,
                uploadState: uploadState,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderSignaturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderSignaturesTable,
      SignatureRow,
      $$OrderSignaturesTableFilterComposer,
      $$OrderSignaturesTableOrderingComposer,
      $$OrderSignaturesTableAnnotationComposer,
      $$OrderSignaturesTableCreateCompanionBuilder,
      $$OrderSignaturesTableUpdateCompanionBuilder,
      (
        SignatureRow,
        BaseReferences<_$AppDatabase, $OrderSignaturesTable, SignatureRow>,
      ),
      SignatureRow,
      PrefetchHooks Function()
    >;
typedef $$OrderChecklistTableCreateCompanionBuilder =
    OrderChecklistCompanion Function({
      required int orderId,
      required int itemId,
      Value<String> name,
      Value<bool> required,
      Value<bool> done,
      Value<String> note,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$OrderChecklistTableUpdateCompanionBuilder =
    OrderChecklistCompanion Function({
      Value<int> orderId,
      Value<int> itemId,
      Value<String> name,
      Value<bool> required,
      Value<bool> done,
      Value<String> note,
      Value<int> position,
      Value<int> rowid,
    });

class $$OrderChecklistTableFilterComposer
    extends Composer<_$AppDatabase, $OrderChecklistTable> {
  $$OrderChecklistTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderChecklistTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderChecklistTable> {
  $$OrderChecklistTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderChecklistTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderChecklistTable> {
  $$OrderChecklistTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get required =>
      $composableBuilder(column: $table.required, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$OrderChecklistTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderChecklistTable,
          ChecklistRow,
          $$OrderChecklistTableFilterComposer,
          $$OrderChecklistTableOrderingComposer,
          $$OrderChecklistTableAnnotationComposer,
          $$OrderChecklistTableCreateCompanionBuilder,
          $$OrderChecklistTableUpdateCompanionBuilder,
          (
            ChecklistRow,
            BaseReferences<_$AppDatabase, $OrderChecklistTable, ChecklistRow>,
          ),
          ChecklistRow,
          PrefetchHooks Function()
        > {
  $$OrderChecklistTableTableManager(
    _$AppDatabase db,
    $OrderChecklistTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderChecklistTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderChecklistTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderChecklistTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> orderId = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> required = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderChecklistCompanion(
                orderId: orderId,
                itemId: itemId,
                name: name,
                required: required,
                done: done,
                note: note,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int orderId,
                required int itemId,
                Value<String> name = const Value.absent(),
                Value<bool> required = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderChecklistCompanion.insert(
                orderId: orderId,
                itemId: itemId,
                name: name,
                required: required,
                done: done,
                note: note,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderChecklistTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderChecklistTable,
      ChecklistRow,
      $$OrderChecklistTableFilterComposer,
      $$OrderChecklistTableOrderingComposer,
      $$OrderChecklistTableAnnotationComposer,
      $$OrderChecklistTableCreateCompanionBuilder,
      $$OrderChecklistTableUpdateCompanionBuilder,
      (
        ChecklistRow,
        BaseReferences<_$AppDatabase, $OrderChecklistTable, ChecklistRow>,
      ),
      ChecklistRow,
      PrefetchHooks Function()
    >;
typedef $$OrderTimeLogsTableCreateCompanionBuilder =
    OrderTimeLogsCompanion Function({
      required String uuid,
      required int orderId,
      Value<String> kind,
      Value<DateTime?> startedAt,
      Value<DateTime?> endedAt,
      Value<int> seconds,
      Value<String?> reason,
      Value<int> rowid,
    });
typedef $$OrderTimeLogsTableUpdateCompanionBuilder =
    OrderTimeLogsCompanion Function({
      Value<String> uuid,
      Value<int> orderId,
      Value<String> kind,
      Value<DateTime?> startedAt,
      Value<DateTime?> endedAt,
      Value<int> seconds,
      Value<String?> reason,
      Value<int> rowid,
    });

class $$OrderTimeLogsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderTimeLogsTable> {
  $$OrderTimeLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderTimeLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderTimeLogsTable> {
  $$OrderTimeLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderTimeLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderTimeLogsTable> {
  $$OrderTimeLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);
}

class $$OrderTimeLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderTimeLogsTable,
          TimeLogRow,
          $$OrderTimeLogsTableFilterComposer,
          $$OrderTimeLogsTableOrderingComposer,
          $$OrderTimeLogsTableAnnotationComposer,
          $$OrderTimeLogsTableCreateCompanionBuilder,
          $$OrderTimeLogsTableUpdateCompanionBuilder,
          (
            TimeLogRow,
            BaseReferences<_$AppDatabase, $OrderTimeLogsTable, TimeLogRow>,
          ),
          TimeLogRow,
          PrefetchHooks Function()
        > {
  $$OrderTimeLogsTableTableManager(_$AppDatabase db, $OrderTimeLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderTimeLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderTimeLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderTimeLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<int> orderId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderTimeLogsCompanion(
                uuid: uuid,
                orderId: orderId,
                kind: kind,
                startedAt: startedAt,
                endedAt: endedAt,
                seconds: seconds,
                reason: reason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required int orderId,
                Value<String> kind = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderTimeLogsCompanion.insert(
                uuid: uuid,
                orderId: orderId,
                kind: kind,
                startedAt: startedAt,
                endedAt: endedAt,
                seconds: seconds,
                reason: reason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderTimeLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderTimeLogsTable,
      TimeLogRow,
      $$OrderTimeLogsTableFilterComposer,
      $$OrderTimeLogsTableOrderingComposer,
      $$OrderTimeLogsTableAnnotationComposer,
      $$OrderTimeLogsTableCreateCompanionBuilder,
      $$OrderTimeLogsTableUpdateCompanionBuilder,
      (
        TimeLogRow,
        BaseReferences<_$AppDatabase, $OrderTimeLogsTable, TimeLogRow>,
      ),
      TimeLogRow,
      PrefetchHooks Function()
    >;
typedef $$OrderEventsTableCreateCompanionBuilder =
    OrderEventsCompanion Function({
      required String uuid,
      required int orderId,
      Value<String> fromState,
      required String toState,
      required DateTime at,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracy,
      Value<String> source,
      Value<String> by,
      Value<bool> local,
      Value<int> rowid,
    });
typedef $$OrderEventsTableUpdateCompanionBuilder =
    OrderEventsCompanion Function({
      Value<String> uuid,
      Value<int> orderId,
      Value<String> fromState,
      Value<String> toState,
      Value<DateTime> at,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracy,
      Value<String> source,
      Value<String> by,
      Value<bool> local,
      Value<int> rowid,
    });

class $$OrderEventsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderEventsTable> {
  $$OrderEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromState => $composableBuilder(
    column: $table.fromState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toState => $composableBuilder(
    column: $table.toState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get by => $composableBuilder(
    column: $table.by,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderEventsTable> {
  $$OrderEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromState => $composableBuilder(
    column: $table.fromState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toState => $composableBuilder(
    column: $table.toState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get by => $composableBuilder(
    column: $table.by,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderEventsTable> {
  $$OrderEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get fromState =>
      $composableBuilder(column: $table.fromState, builder: (column) => column);

  GeneratedColumn<String> get toState =>
      $composableBuilder(column: $table.toState, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get by =>
      $composableBuilder(column: $table.by, builder: (column) => column);

  GeneratedColumn<bool> get local =>
      $composableBuilder(column: $table.local, builder: (column) => column);
}

class $$OrderEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderEventsTable,
          EventRow,
          $$OrderEventsTableFilterComposer,
          $$OrderEventsTableOrderingComposer,
          $$OrderEventsTableAnnotationComposer,
          $$OrderEventsTableCreateCompanionBuilder,
          $$OrderEventsTableUpdateCompanionBuilder,
          (
            EventRow,
            BaseReferences<_$AppDatabase, $OrderEventsTable, EventRow>,
          ),
          EventRow,
          PrefetchHooks Function()
        > {
  $$OrderEventsTableTableManager(_$AppDatabase db, $OrderEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<int> orderId = const Value.absent(),
                Value<String> fromState = const Value.absent(),
                Value<String> toState = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> by = const Value.absent(),
                Value<bool> local = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderEventsCompanion(
                uuid: uuid,
                orderId: orderId,
                fromState: fromState,
                toState: toState,
                at: at,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
                source: source,
                by: by,
                local: local,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required int orderId,
                Value<String> fromState = const Value.absent(),
                required String toState,
                required DateTime at,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> by = const Value.absent(),
                Value<bool> local = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderEventsCompanion.insert(
                uuid: uuid,
                orderId: orderId,
                fromState: fromState,
                toState: toState,
                at: at,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
                source: source,
                by: by,
                local: local,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderEventsTable,
      EventRow,
      $$OrderEventsTableFilterComposer,
      $$OrderEventsTableOrderingComposer,
      $$OrderEventsTableAnnotationComposer,
      $$OrderEventsTableCreateCompanionBuilder,
      $$OrderEventsTableUpdateCompanionBuilder,
      (EventRow, BaseReferences<_$AppDatabase, $OrderEventsTable, EventRow>),
      EventRow,
      PrefetchHooks Function()
    >;
typedef $$CatalogProductsTableCreateCompanionBuilder =
    CatalogProductsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> defaultCode,
      Value<String> barcode,
      Value<double> price,
      Value<String> uom,
      Value<int?> uomId,
      Value<String> category,
      Value<String> imageUrl,
      Value<bool> billableDefault,
      Value<String> tracking,
      Value<double?> vanQty,
      Value<DateTime?> updatedAt,
    });
typedef $$CatalogProductsTableUpdateCompanionBuilder =
    CatalogProductsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> defaultCode,
      Value<String> barcode,
      Value<double> price,
      Value<String> uom,
      Value<int?> uomId,
      Value<String> category,
      Value<String> imageUrl,
      Value<bool> billableDefault,
      Value<String> tracking,
      Value<double?> vanQty,
      Value<DateTime?> updatedAt,
    });

class $$CatalogProductsTableFilterComposer
    extends Composer<_$AppDatabase, $CatalogProductsTable> {
  $$CatalogProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultCode => $composableBuilder(
    column: $table.defaultCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uom => $composableBuilder(
    column: $table.uom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uomId => $composableBuilder(
    column: $table.uomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get billableDefault => $composableBuilder(
    column: $table.billableDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tracking => $composableBuilder(
    column: $table.tracking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vanQty => $composableBuilder(
    column: $table.vanQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatalogProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $CatalogProductsTable> {
  $$CatalogProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCode => $composableBuilder(
    column: $table.defaultCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uom => $composableBuilder(
    column: $table.uom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uomId => $composableBuilder(
    column: $table.uomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get billableDefault => $composableBuilder(
    column: $table.billableDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tracking => $composableBuilder(
    column: $table.tracking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vanQty => $composableBuilder(
    column: $table.vanQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatalogProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CatalogProductsTable> {
  $$CatalogProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get defaultCode => $composableBuilder(
    column: $table.defaultCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get uom =>
      $composableBuilder(column: $table.uom, builder: (column) => column);

  GeneratedColumn<int> get uomId =>
      $composableBuilder(column: $table.uomId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get billableDefault => $composableBuilder(
    column: $table.billableDefault,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tracking =>
      $composableBuilder(column: $table.tracking, builder: (column) => column);

  GeneratedColumn<double> get vanQty =>
      $composableBuilder(column: $table.vanQty, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CatalogProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CatalogProductsTable,
          ProductRow,
          $$CatalogProductsTableFilterComposer,
          $$CatalogProductsTableOrderingComposer,
          $$CatalogProductsTableAnnotationComposer,
          $$CatalogProductsTableCreateCompanionBuilder,
          $$CatalogProductsTableUpdateCompanionBuilder,
          (
            ProductRow,
            BaseReferences<_$AppDatabase, $CatalogProductsTable, ProductRow>,
          ),
          ProductRow,
          PrefetchHooks Function()
        > {
  $$CatalogProductsTableTableManager(
    _$AppDatabase db,
    $CatalogProductsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> defaultCode = const Value.absent(),
                Value<String> barcode = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<String> uom = const Value.absent(),
                Value<int?> uomId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<bool> billableDefault = const Value.absent(),
                Value<String> tracking = const Value.absent(),
                Value<double?> vanQty = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CatalogProductsCompanion(
                id: id,
                name: name,
                defaultCode: defaultCode,
                barcode: barcode,
                price: price,
                uom: uom,
                uomId: uomId,
                category: category,
                imageUrl: imageUrl,
                billableDefault: billableDefault,
                tracking: tracking,
                vanQty: vanQty,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> defaultCode = const Value.absent(),
                Value<String> barcode = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<String> uom = const Value.absent(),
                Value<int?> uomId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<bool> billableDefault = const Value.absent(),
                Value<String> tracking = const Value.absent(),
                Value<double?> vanQty = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CatalogProductsCompanion.insert(
                id: id,
                name: name,
                defaultCode: defaultCode,
                barcode: barcode,
                price: price,
                uom: uom,
                uomId: uomId,
                category: category,
                imageUrl: imageUrl,
                billableDefault: billableDefault,
                tracking: tracking,
                vanQty: vanQty,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CatalogProductsTable,
      ProductRow,
      $$CatalogProductsTableFilterComposer,
      $$CatalogProductsTableOrderingComposer,
      $$CatalogProductsTableAnnotationComposer,
      $$CatalogProductsTableCreateCompanionBuilder,
      $$CatalogProductsTableUpdateCompanionBuilder,
      (
        ProductRow,
        BaseReferences<_$AppDatabase, $CatalogProductsTable, ProductRow>,
      ),
      ProductRow,
      PrefetchHooks Function()
    >;
typedef $$TrackingPointsTableCreateCompanionBuilder =
    TrackingPointsCompanion Function({
      Value<int> seq,
      required String uuid,
      required double lat,
      required double lng,
      Value<double?> accuracy,
      Value<double?> speed,
      Value<double?> heading,
      Value<double?> altitude,
      Value<int?> battery,
      Value<bool> charging,
      Value<String> network,
      Value<int?> orderId,
      Value<bool> moving,
      required DateTime recordedAt,
    });
typedef $$TrackingPointsTableUpdateCompanionBuilder =
    TrackingPointsCompanion Function({
      Value<int> seq,
      Value<String> uuid,
      Value<double> lat,
      Value<double> lng,
      Value<double?> accuracy,
      Value<double?> speed,
      Value<double?> heading,
      Value<double?> altitude,
      Value<int?> battery,
      Value<bool> charging,
      Value<String> network,
      Value<int?> orderId,
      Value<bool> moving,
      Value<DateTime> recordedAt,
    });

class $$TrackingPointsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackingPointsTable> {
  $$TrackingPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get battery => $composableBuilder(
    column: $table.battery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get charging => $composableBuilder(
    column: $table.charging,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moving => $composableBuilder(
    column: $table.moving,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackingPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackingPointsTable> {
  $$TrackingPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get battery => $composableBuilder(
    column: $table.battery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get charging => $composableBuilder(
    column: $table.charging,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moving => $composableBuilder(
    column: $table.moving,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackingPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackingPointsTable> {
  $$TrackingPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<double> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  GeneratedColumn<double> get heading =>
      $composableBuilder(column: $table.heading, builder: (column) => column);

  GeneratedColumn<double> get altitude =>
      $composableBuilder(column: $table.altitude, builder: (column) => column);

  GeneratedColumn<int> get battery =>
      $composableBuilder(column: $table.battery, builder: (column) => column);

  GeneratedColumn<bool> get charging =>
      $composableBuilder(column: $table.charging, builder: (column) => column);

  GeneratedColumn<String> get network =>
      $composableBuilder(column: $table.network, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<bool> get moving =>
      $composableBuilder(column: $table.moving, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$TrackingPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackingPointsTable,
          TrackingPointRow,
          $$TrackingPointsTableFilterComposer,
          $$TrackingPointsTableOrderingComposer,
          $$TrackingPointsTableAnnotationComposer,
          $$TrackingPointsTableCreateCompanionBuilder,
          $$TrackingPointsTableUpdateCompanionBuilder,
          (
            TrackingPointRow,
            BaseReferences<
              _$AppDatabase,
              $TrackingPointsTable,
              TrackingPointRow
            >,
          ),
          TrackingPointRow,
          PrefetchHooks Function()
        > {
  $$TrackingPointsTableTableManager(
    _$AppDatabase db,
    $TrackingPointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackingPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackingPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackingPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<double?> speed = const Value.absent(),
                Value<double?> heading = const Value.absent(),
                Value<double?> altitude = const Value.absent(),
                Value<int?> battery = const Value.absent(),
                Value<bool> charging = const Value.absent(),
                Value<String> network = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<bool> moving = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => TrackingPointsCompanion(
                seq: seq,
                uuid: uuid,
                lat: lat,
                lng: lng,
                accuracy: accuracy,
                speed: speed,
                heading: heading,
                altitude: altitude,
                battery: battery,
                charging: charging,
                network: network,
                orderId: orderId,
                moving: moving,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String uuid,
                required double lat,
                required double lng,
                Value<double?> accuracy = const Value.absent(),
                Value<double?> speed = const Value.absent(),
                Value<double?> heading = const Value.absent(),
                Value<double?> altitude = const Value.absent(),
                Value<int?> battery = const Value.absent(),
                Value<bool> charging = const Value.absent(),
                Value<String> network = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<bool> moving = const Value.absent(),
                required DateTime recordedAt,
              }) => TrackingPointsCompanion.insert(
                seq: seq,
                uuid: uuid,
                lat: lat,
                lng: lng,
                accuracy: accuracy,
                speed: speed,
                heading: heading,
                altitude: altitude,
                battery: battery,
                charging: charging,
                network: network,
                orderId: orderId,
                moving: moving,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackingPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackingPointsTable,
      TrackingPointRow,
      $$TrackingPointsTableFilterComposer,
      $$TrackingPointsTableOrderingComposer,
      $$TrackingPointsTableAnnotationComposer,
      $$TrackingPointsTableCreateCompanionBuilder,
      $$TrackingPointsTableUpdateCompanionBuilder,
      (
        TrackingPointRow,
        BaseReferences<_$AppDatabase, $TrackingPointsTable, TrackingPointRow>,
      ),
      TrackingPointRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxOpsTableCreateCompanionBuilder =
    OutboxOpsCompanion Function({
      Value<int> seq,
      required String uuid,
      required String type,
      Value<int?> orderId,
      required String payload,
      required DateTime deviceTime,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> lastCode,
      required DateTime createdAt,
      Value<DateTime?> nextAttemptAt,
    });
typedef $$OutboxOpsTableUpdateCompanionBuilder =
    OutboxOpsCompanion Function({
      Value<int> seq,
      Value<String> uuid,
      Value<String> type,
      Value<int?> orderId,
      Value<String> payload,
      Value<DateTime> deviceTime,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> lastCode,
      Value<DateTime> createdAt,
      Value<DateTime?> nextAttemptAt,
    });

class $$OutboxOpsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxOpsTable> {
  $$OutboxOpsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deviceTime => $composableBuilder(
    column: $table.deviceTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCode => $composableBuilder(
    column: $table.lastCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxOpsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxOpsTable> {
  $$OutboxOpsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deviceTime => $composableBuilder(
    column: $table.deviceTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCode => $composableBuilder(
    column: $table.lastCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxOpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxOpsTable> {
  $$OutboxOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get deviceTime => $composableBuilder(
    column: $table.deviceTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get lastCode =>
      $composableBuilder(column: $table.lastCode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );
}

class $$OutboxOpsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxOpsTable,
          OutboxRow,
          $$OutboxOpsTableFilterComposer,
          $$OutboxOpsTableOrderingComposer,
          $$OutboxOpsTableAnnotationComposer,
          $$OutboxOpsTableCreateCompanionBuilder,
          $$OutboxOpsTableUpdateCompanionBuilder,
          (
            OutboxRow,
            BaseReferences<_$AppDatabase, $OutboxOpsTable, OutboxRow>,
          ),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxOpsTableTableManager(_$AppDatabase db, $OutboxOpsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> deviceTime = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> lastCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
              }) => OutboxOpsCompanion(
                seq: seq,
                uuid: uuid,
                type: type,
                orderId: orderId,
                payload: payload,
                deviceTime: deviceTime,
                status: status,
                attempts: attempts,
                lastError: lastError,
                lastCode: lastCode,
                createdAt: createdAt,
                nextAttemptAt: nextAttemptAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String uuid,
                required String type,
                Value<int?> orderId = const Value.absent(),
                required String payload,
                required DateTime deviceTime,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> lastCode = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> nextAttemptAt = const Value.absent(),
              }) => OutboxOpsCompanion.insert(
                seq: seq,
                uuid: uuid,
                type: type,
                orderId: orderId,
                payload: payload,
                deviceTime: deviceTime,
                status: status,
                attempts: attempts,
                lastError: lastError,
                lastCode: lastCode,
                createdAt: createdAt,
                nextAttemptAt: nextAttemptAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxOpsTable,
      OutboxRow,
      $$OutboxOpsTableFilterComposer,
      $$OutboxOpsTableOrderingComposer,
      $$OutboxOpsTableAnnotationComposer,
      $$OutboxOpsTableCreateCompanionBuilder,
      $$OutboxOpsTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxOpsTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$KeyValuesTableCreateCompanionBuilder =
    KeyValuesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$KeyValuesTableUpdateCompanionBuilder =
    KeyValuesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$KeyValuesTableFilterComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeyValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeyValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KeyValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KeyValuesTable,
          KeyValueRow,
          $$KeyValuesTableFilterComposer,
          $$KeyValuesTableOrderingComposer,
          $$KeyValuesTableAnnotationComposer,
          $$KeyValuesTableCreateCompanionBuilder,
          $$KeyValuesTableUpdateCompanionBuilder,
          (
            KeyValueRow,
            BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValueRow>,
          ),
          KeyValueRow,
          PrefetchHooks Function()
        > {
  $$KeyValuesTableTableManager(_$AppDatabase db, $KeyValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeyValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeyValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeyValuesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => KeyValuesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeyValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KeyValuesTable,
      KeyValueRow,
      $$KeyValuesTableFilterComposer,
      $$KeyValuesTableOrderingComposer,
      $$KeyValuesTableAnnotationComposer,
      $$KeyValuesTableCreateCompanionBuilder,
      $$KeyValuesTableUpdateCompanionBuilder,
      (
        KeyValueRow,
        BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValueRow>,
      ),
      KeyValueRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$OrderMaterialsTableTableManager get orderMaterials =>
      $$OrderMaterialsTableTableManager(_db, _db.orderMaterials);
  $$OrderPhotosTableTableManager get orderPhotos =>
      $$OrderPhotosTableTableManager(_db, _db.orderPhotos);
  $$OrderSignaturesTableTableManager get orderSignatures =>
      $$OrderSignaturesTableTableManager(_db, _db.orderSignatures);
  $$OrderChecklistTableTableManager get orderChecklist =>
      $$OrderChecklistTableTableManager(_db, _db.orderChecklist);
  $$OrderTimeLogsTableTableManager get orderTimeLogs =>
      $$OrderTimeLogsTableTableManager(_db, _db.orderTimeLogs);
  $$OrderEventsTableTableManager get orderEvents =>
      $$OrderEventsTableTableManager(_db, _db.orderEvents);
  $$CatalogProductsTableTableManager get catalogProducts =>
      $$CatalogProductsTableTableManager(_db, _db.catalogProducts);
  $$TrackingPointsTableTableManager get trackingPoints =>
      $$TrackingPointsTableTableManager(_db, _db.trackingPoints);
  $$OutboxOpsTableTableManager get outboxOps =>
      $$OutboxOpsTableTableManager(_db, _db.outboxOps);
  $$KeyValuesTableTableManager get keyValues =>
      $$KeyValuesTableTableManager(_db, _db.keyValues);
}
