import '../../../core/constants/app_config.dart';
import '../../../core/utils/json_utils.dart';

/// Server-side configuration (`config` of API.md section 1). Every reader is tolerant: a missing block falls
/// back to a sensible default so the app keeps working with an older or partial server.
class RemoteConfig {
  const RemoteConfig({
    this.companyName = '',
    this.currency = const CurrencyConfig(),
    this.features = const FeaturesConfig(),
    this.holdReasons = const [],
    this.serviceTypes = const [],
    this.tracking = const TrackingConfig(),
    this.geofence = const GeofenceConfig(),
    this.sync = const SyncConfig(),
    this.map = const MapConfig(),
    this.firebase = const FirebaseConfig(),
  });

  final String companyName;
  final CurrencyConfig currency;
  final FeaturesConfig features;
  final List<HoldReason> holdReasons;
  final List<ServiceTypeConfig> serviceTypes;
  final TrackingConfig tracking;
  final GeofenceConfig geofence;
  final SyncConfig sync;
  final MapConfig map;
  final FirebaseConfig firebase;

  static const RemoteConfig defaults = RemoteConfig();

  factory RemoteConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    final company = asMap(j['company']);
    return RemoteConfig(
      companyName: asString(company['name']),
      currency: CurrencyConfig.fromJson(company['currency']),
      features: FeaturesConfig.fromJson(j['features']),
      holdReasons: asMapList(j['hold_reasons']).map(HoldReason.fromJson).toList(growable: false),
      serviceTypes: asMapList(j['service_types']).map(ServiceTypeConfig.fromJson).toList(growable: false),
      tracking: TrackingConfig.fromJson(j['tracking']),
      geofence: GeofenceConfig.fromJson(j['geofence']),
      sync: SyncConfig.fromJson(j['sync']),
      map: MapConfig.fromJson(j['map']),
      firebase: FirebaseConfig.fromJson(j['firebase']),
    );
  }

  ServiceTypeConfig? serviceType(int? id) {
    if (id == null) return null;
    for (final s in serviceTypes) {
      if (s.id == id) return s;
    }
    return null;
  }

  HoldReason? holdReason(int? id) {
    if (id == null) return null;
    for (final r in holdReasons) {
      if (r.id == id) return r;
    }
    return null;
  }
}

class CurrencyConfig {
  const CurrencyConfig({this.symbol = '\$', this.before = true, this.decimals = 2, this.code = ''});

  final String symbol;
  final bool before;
  final int decimals;
  final String code;

  factory CurrencyConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    return CurrencyConfig(
      symbol: asString(j['symbol'], '\$'),
      before: asString(j['position'], 'before') != 'after',
      decimals: asInt(j['decimals'], 2).clamp(0, 6),
      code: asString(j['code']),
    );
  }
}

class FeaturesConfig {
  const FeaturesConfig({
    this.signatureRequired = false,
    this.photosBeforeRequired = false,
    this.photosAfterRequired = false,
    this.checklistRequired = false,
    this.allowCreateOrders = false,
    this.allowAddProducts = true,
    this.allowEditPrice = false,
    this.showPrices = true,
    this.invoiceCreate = false,
    this.invoicePost = false,
    this.invoiceSend = false,
    this.allowDecline = true,
    this.allowRelease = true,
    this.allowNegativeVanStock = true,
    this.lateEditHours = 24,
  });

  final bool signatureRequired;
  final bool photosBeforeRequired;
  final bool photosAfterRequired;
  final bool checklistRequired;
  final bool allowCreateOrders;
  final bool allowAddProducts;
  final bool allowEditPrice;
  final bool showPrices;
  final bool invoiceCreate;
  final bool invoicePost;
  final bool invoiceSend;
  final bool allowDecline;

  /// A job that was started (en route, on site, working) may be handed back.
  final bool allowRelease;
  final bool allowNegativeVanStock;
  final int lateEditHours;

  factory FeaturesConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    final inv = asMap(j['invoice']);
    return FeaturesConfig(
      signatureRequired: asBool(j['signature_required']),
      photosBeforeRequired: asBool(j['photos_before_required']),
      photosAfterRequired: asBool(j['photos_after_required']),
      checklistRequired: asBool(j['checklist_required']),
      allowCreateOrders: asBool(j['allow_create_orders']),
      allowAddProducts: asBool(j['allow_add_products'], true),
      allowEditPrice: asBool(j['allow_edit_price']),
      showPrices: asBool(j['show_prices'], true),
      invoiceCreate: asBool(inv['create']),
      invoicePost: asBool(inv['post']),
      invoiceSend: asBool(inv['send']),
      allowDecline: asBool(j['allow_decline'], true),
      allowRelease: asBool(j['allow_release'], asBool(j['allow_decline'], true)),
      allowNegativeVanStock: asBool(j['allow_negative_van_stock'], true),
      lateEditHours: asInt(j['late_edit_hours'], 24),
    );
  }
}

class HoldReason {
  const HoldReason({required this.id, required this.name, this.code = '', this.requiresNote = false, this.pausesTimer = true});

  final int id;
  final String name;
  final String code;
  final bool requiresNote;
  final bool pausesTimer;

  factory HoldReason.fromJson(Map<String, dynamic> j) => HoldReason(
        id: asInt(j['id']),
        name: asString(j['name']),
        code: asString(j['code']),
        requiresNote: asBool(j['requires_note']),
        pausesTimer: asBool(j['pauses_timer'], true),
      );
}

class ServiceTypeConfig {
  const ServiceTypeConfig({
    required this.id,
    required this.name,
    this.colorHex = '',
    this.defaultMinutes = 60,
    this.billingMode = 'time',
    this.checklist = const [],
  });

  final int id;
  final String name;
  final String colorHex;
  final int defaultMinutes;
  final String billingMode;
  final List<ChecklistTemplate> checklist;

  factory ServiceTypeConfig.fromJson(Map<String, dynamic> j) => ServiceTypeConfig(
        id: asInt(j['id']),
        name: asString(j['name']),
        colorHex: asString(j['color']),
        defaultMinutes: asInt(j['default_minutes'], 60),
        billingMode: asString(j['billing_mode'], 'time'),
        checklist: asMapList(j['checklist']).map(ChecklistTemplate.fromJson).toList(growable: false),
      );
}

class ChecklistTemplate {
  const ChecklistTemplate({required this.id, required this.name, this.required = false});

  final int id;
  final String name;
  final bool required;

  factory ChecklistTemplate.fromJson(Map<String, dynamic> j) =>
      ChecklistTemplate(id: asInt(j['id']), name: asString(j['name']), required: asBool(j['required']));
}

enum TrackingMode { off, onJob, onShift }

class TrackingConfig {
  const TrackingConfig({
    this.mode = TrackingMode.off,
    this.intervalMovingSeconds = 30,
    this.intervalIdleSeconds = 300,
    this.distanceFilterMeters = 25,
    this.lowBatteryPercent = 20,
    this.workStart = 7.0,
    this.workEnd = 19.0,
    this.batchSize = AppConfig.defaultTrackingBatchSize,
    this.privacyText = '',
  });

  final TrackingMode mode;
  final int intervalMovingSeconds;
  final int intervalIdleSeconds;
  final int distanceFilterMeters;
  final int lowBatteryPercent;

  /// Work hours as decimal hours of the local day (7.5 = 07:30).
  final double workStart;
  final double workEnd;
  final int batchSize;
  final String privacyText;

  factory TrackingConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    final mode = switch (asString(j['mode'], 'off')) {
      'on_job' => TrackingMode.onJob,
      'on_shift' => TrackingMode.onShift,
      _ => TrackingMode.off,
    };
    return TrackingConfig(
      mode: mode,
      intervalMovingSeconds: asInt(j['interval_moving_s'], 30).clamp(5, 3600),
      intervalIdleSeconds: asInt(j['interval_idle_s'], 300).clamp(10, 7200),
      distanceFilterMeters: asInt(j['distance_filter_m'], 25).clamp(0, 5000),
      lowBatteryPercent: asInt(j['low_battery_pct'], 20).clamp(0, 100),
      workStart: asDouble(j['work_start'], 7),
      workEnd: asDouble(j['work_end'], 19),
      batchSize: asInt(j['batch_size'], AppConfig.defaultTrackingBatchSize).clamp(1, 500),
      privacyText: asString(j['privacy_text']),
    );
  }

  bool get enabled => mode != TrackingMode.off;

  /// True when [now] (local time) lies in the configured work hours.
  bool isWithinWorkHours(DateTime now) {
    final hour = now.hour + now.minute / 60.0;
    if (workStart <= workEnd) return hour >= workStart && hour < workEnd;
    return hour >= workStart || hour < workEnd; // overnight shift
  }
}

enum GeofenceAction { prompt, autoArrived, autoStart }

class GeofenceConfig {
  const GeofenceConfig({this.enabled = false, this.radiusMeters = 100, this.action = GeofenceAction.prompt, this.dwellSeconds = 30});

  final bool enabled;
  final int radiusMeters;
  final GeofenceAction action;
  final int dwellSeconds;

  factory GeofenceConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    return GeofenceConfig(
      enabled: asBool(j['enabled']),
      radiusMeters: asInt(j['radius_m'], 100).clamp(10, 5000),
      action: GeofenceActionX.parse(asString(j['action'], 'prompt')),
      dwellSeconds: asInt(j['dwell_s'], 30).clamp(0, 3600),
    );
  }
}

extension GeofenceActionX on GeofenceAction {
  static GeofenceAction parse(String s) => switch (s) {
        'auto_arrived' => GeofenceAction.autoArrived,
        'auto_start' => GeofenceAction.autoStart,
        _ => GeofenceAction.prompt,
      };
}

class SyncConfig {
  const SyncConfig({
    this.pollIntervalSeconds = AppConfig.defaultPollIntervalSeconds,
    this.photoMaxPx = AppConfig.defaultPhotoMaxPx,
    this.photoQuality = AppConfig.defaultPhotoQuality,
  });

  final int pollIntervalSeconds;
  final int photoMaxPx;
  final int photoQuality;

  factory SyncConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    return SyncConfig(
      pollIntervalSeconds: asInt(j['poll_interval_s'], AppConfig.defaultPollIntervalSeconds).clamp(15, 3600),
      photoMaxPx: asInt(j['photo_max_px'], AppConfig.defaultPhotoMaxPx).clamp(320, 6000),
      photoQuality: asInt(j['photo_quality'], AppConfig.defaultPhotoQuality).clamp(10, 100),
    );
  }
}

class MapConfig {
  const MapConfig({
    this.tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    this.attribution = '© OpenStreetMap contributors',
  });

  final String tileUrl;
  final String attribution;

  factory MapConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    final defaults = const MapConfig();
    final url = asString(j['tile_url']);
    return MapConfig(
      tileUrl: url.contains('{z}') ? url : defaults.tileUrl,
      attribution: asString(j['attribution'], defaults.attribution),
    );
  }
}

class FirebaseConfig {
  const FirebaseConfig({this.apiKey = '', this.projectId = '', this.androidAppId = '', this.iosAppId = '', this.senderId = ''});

  final String apiKey;
  final String projectId;
  final String androidAppId;
  final String iosAppId;
  final String senderId;

  factory FirebaseConfig.fromJson(Object? raw) {
    final j = asMap(raw);
    return FirebaseConfig(
      apiKey: asString(j['api_key']).trim(),
      projectId: asString(j['project_id']).trim(),
      androidAppId: asString(j['android_app_id']).trim(),
      iosAppId: asString(j['ios_app_id']).trim(),
      senderId: asString(j['sender_id']).trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'api_key': apiKey,
        'project_id': projectId,
        'android_app_id': androidAppId,
        'ios_app_id': iosAppId,
        'sender_id': senderId,
      };

  String appIdFor(String platform) => platform == 'ios' ? iosAppId : androidAppId;

  /// An app id looks like `1:123456789:android:abcdef`; the platform segment must match the running platform.
  bool isUsableOn(String platform) {
    final id = appIdFor(platform);
    if (apiKey.isEmpty || projectId.isEmpty || senderId.isEmpty || id.isEmpty) return false;
    final parts = id.split(':');
    return parts.length == 4 && parts[2] == platform;
  }
}
