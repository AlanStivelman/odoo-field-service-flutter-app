import '../../../core/utils/json_utils.dart';
import 'order_state.dart';

class PersonRef {
  const PersonRef({required this.id, required this.name});
  final int id;
  final String name;

  static PersonRef? fromJson(Object? raw) {
    final j = asMapOrNull(raw);
    if (j == null) return null;
    return PersonRef(id: asInt(j['id']), name: asString(j['name']));
  }
}

class ServiceTypeRef {
  const ServiceTypeRef({required this.id, required this.name, this.colorHex = ''});
  final int id;
  final String name;
  final String colorHex;

  static ServiceTypeRef? fromJson(Object? raw) {
    final j = asMapOrNull(raw);
    if (j == null) return null;
    return ServiceTypeRef(id: asInt(j['id']), name: asString(j['name']), colorHex: asString(j['color']));
  }
}

class Customer {
  const Customer({required this.id, required this.name, this.phone = '', this.mobile = '', this.email = ''});
  final int id;
  final String name;
  final String phone;
  final String mobile;
  final String email;

  /// Best number to call: mobile first, then phone.
  String get dialNumber => mobile.isNotEmpty ? mobile : phone;

  static Customer? fromJson(Object? raw) {
    final j = asMapOrNull(raw);
    if (j == null) return null;
    return Customer(
      id: asInt(j['id']),
      name: asString(j['name']),
      phone: asString(j['phone']),
      mobile: asString(j['mobile']),
      email: asString(j['email']),
    );
  }
}

class OrderAddress {
  const OrderAddress({this.text = '', this.street = '', this.street2 = '', this.city = '', this.zip = '', this.state = '', this.country = ''});
  final String text;
  final String street;
  final String street2;
  final String city;
  final String zip;
  final String state;
  final String country;

  /// `text` when the server sent it, otherwise the parts joined.
  String get display {
    if (text.isNotEmpty) return text;
    return [street, street2, city, zip, state, country].where((e) => e.isNotEmpty).join(', ');
  }

  factory OrderAddress.fromJson(Object? raw) {
    final j = asMap(raw);
    return OrderAddress(
      text: asString(j['text']),
      street: asString(j['street']),
      street2: asString(j['street2']),
      city: asString(j['city']),
      zip: asString(j['zip']),
      state: asString(j['state']),
      country: asString(j['country']),
    );
  }
}

class TimerInfo {
  const TimerInfo({this.running = false, this.workedSeconds = 0, this.runningSince});
  final bool running;
  final int workedSeconds;
  final DateTime? runningSince;

  factory TimerInfo.fromJson(Object? raw) {
    final j = asMap(raw);
    return TimerInfo(
      running: asBool(j['running']),
      workedSeconds: asInt(j['worked_seconds']),
      runningSince: parseDate(j['running_since']),
    );
  }
}

/// Records created on the server (dispatcher, web) may come without a `uuid`; a stable synthetic one is derived from
/// the record id so merging by uuid keeps working.
String _uuidOr(Object? uuid, String prefix, Object? id, [String extra = '']) {
  final u = asString(uuid);
  if (u.isNotEmpty) return u;
  return 'srv-$prefix-${asString(id)}$extra';
}

class TimeLog {
  const TimeLog({required this.uuid, required this.kind, this.startedAt, this.endedAt, this.seconds = 0, this.reason});
  final String uuid;

  /// `work` or `pause` (travel may be added by newer servers and is ignored by the timer).
  final String kind;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int seconds;
  final String? reason;

  factory TimeLog.fromJson(Map<String, dynamic> j) => TimeLog(
        uuid: _uuidOr(j['uuid'], 't', j['id'], asString(j['started_at'])),
        kind: asString(j['kind'], 'work'),
        startedAt: parseDate(j['started_at']),
        endedAt: parseDate(j['ended_at']),
        seconds: asInt(j['seconds']),
        reason: asStringOrNull(j['reason']),
      );
}

class OrderEvent {
  const OrderEvent({
    required this.uuid,
    required this.from,
    required this.to,
    required this.at,
    this.latitude,
    this.longitude,
    this.accuracy,
    this.source = 'manual',
    this.by = '',
    this.local = false,
  });

  final String uuid;
  final String from;
  final String to;
  final DateTime at;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final String source;
  final String by;

  /// True for events created on this device whose operation the server has not acknowledged yet.
  final bool local;

  factory OrderEvent.fromJson(Map<String, dynamic> j) => OrderEvent(
        uuid: _uuidOr(j['uuid'], 'e', j['id'], '-${asString(j['to'])}-${asString(j['at'])}'),
        from: asString(j['from']),
        to: asString(j['to']),
        at: parseDate(j['at']) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        latitude: asDoubleOrNull(j['latitude']),
        longitude: asDoubleOrNull(j['longitude']),
        accuracy: asDoubleOrNull(j['accuracy']),
        source: asString(j['source'], 'manual'),
        by: asString(j['by']),
      );
}

class OrderMaterial {
  const OrderMaterial({
    required this.uuid,
    this.serverId,
    required this.productId,
    this.name = '',
    this.defaultCode = '',
    this.barcode = '',
    this.qty = 1,
    this.uom = '',
    this.unitPrice = 0,
    this.billable = true,
    this.note = '',
    this.consumed = false,
  });

  final String uuid;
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

  double get subtotal => billable ? qty * unitPrice : 0;

  OrderMaterial copyWith({double? qty, double? unitPrice, bool? billable, String? note}) => OrderMaterial(
        uuid: uuid,
        serverId: serverId,
        productId: productId,
        name: name,
        defaultCode: defaultCode,
        barcode: barcode,
        qty: qty ?? this.qty,
        uom: uom,
        unitPrice: unitPrice ?? this.unitPrice,
        billable: billable ?? this.billable,
        note: note ?? this.note,
        consumed: consumed,
      );

  factory OrderMaterial.fromJson(Map<String, dynamic> j) => OrderMaterial(
        uuid: _uuidOr(j['uuid'], 'm', j['id']),
        serverId: asIntOrNull(j['id']),
        productId: asInt(j['product_id']),
        name: asString(j['name']),
        defaultCode: asString(j['default_code']),
        barcode: asString(j['barcode']),
        qty: asDouble(j['qty'], 1),
        uom: asString(j['uom']),
        unitPrice: asDouble(j['unit_price']),
        billable: asBool(j['billable'], true),
        note: asString(j['note']),
        consumed: asBool(j['consumed']),
      );
}

/// Upload progress of a photo or signature that was taken on this device.
enum UploadState {
  /// Waiting in the outbox.
  pending,

  /// Being sent right now.
  sending,

  /// The server has it.
  uploaded,

  /// The server rejected it or it failed too often (see "Sync issues").
  failed;

  static UploadState parse(String? s) => values.firstWhere((e) => e.name == s, orElse: () => uploaded);
}

class OrderPhoto {
  const OrderPhoto({
    required this.uuid,
    this.serverId,
    this.kind = 'other',
    this.caption = '',
    this.takenAt,
    this.thumbUrl = '',
    this.url = '',
    this.filePath,
    this.uploadState = UploadState.uploaded,
    this.latitude,
    this.longitude,
  });

  final String uuid;
  final int? serverId;
  final String kind;
  final String caption;
  final DateTime? takenAt;
  final String thumbUrl;
  final String url;

  /// Local file (photos taken on this device). Null for photos that only exist on the server.
  final String? filePath;
  final UploadState uploadState;
  final double? latitude;
  final double? longitude;

  factory OrderPhoto.fromJson(Map<String, dynamic> j) => OrderPhoto(
        uuid: _uuidOr(j['uuid'], 'p', j['id']),
        serverId: asIntOrNull(j['id']),
        kind: asString(j['kind'], 'other'),
        caption: asString(j['caption']),
        takenAt: parseDate(j['taken_at']),
        thumbUrl: asString(j['thumb_url']),
        url: asString(j['url']),
      );
}

class SignatureInfo {
  const SignatureInfo({this.signerName = '', this.signedAt, this.url = '', this.filePath, this.uploadState = UploadState.uploaded});
  final String signerName;
  final DateTime? signedAt;
  final String url;
  final String? filePath;
  final UploadState uploadState;

  static SignatureInfo? fromJson(Object? raw) {
    final j = asMapOrNull(raw);
    if (j == null || j.isEmpty) return null;
    final signedAt = parseDate(j['signed_at']);
    if (signedAt == null && asString(j['url']).isEmpty) return null;
    return SignatureInfo(signerName: asString(j['signer_name']), signedAt: signedAt, url: asString(j['url']));
  }
}

class ChecklistItem {
  const ChecklistItem({required this.id, required this.name, this.required = false, this.done = false, this.note = ''});
  final int id;
  final String name;
  final bool required;
  final bool done;
  final String note;

  ChecklistItem copyWith({bool? done, String? note}) =>
      ChecklistItem(id: id, name: name, required: required, done: done ?? this.done, note: note ?? this.note);

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: asInt(j['id']),
        name: asString(j['name']),
        required: asBool(j['required']),
        done: asBool(j['done']),
        note: asString(j['note']),
      );
}

class InvoiceInfo {
  const InvoiceInfo({
    required this.id,
    this.name = '',
    this.state = 'draft',
    this.amountTotal = 0,
    this.currency = '',
    this.sentAt,
    this.pdfUrl = '',
  });
  final int id;
  final String name;
  final String state;
  final double amountTotal;
  final String currency;
  final DateTime? sentAt;
  final String pdfUrl;

  bool get isPosted => state == 'posted' || state == 'paid';

  static InvoiceInfo? fromJson(Object? raw) {
    final j = asMapOrNull(raw);
    if (j == null || j['id'] == null || j['id'] == false) return null;
    return InvoiceInfo(
      id: asInt(j['id']),
      name: asString(j['name']),
      state: asString(j['state'], 'draft'),
      amountTotal: asDouble(j['amount_total']),
      currency: asString(j['currency']),
      sentAt: parseDate(j['sent_at']),
      pdfUrl: asString(j['pdf_url']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'state': state,
        'amount_total': amountTotal,
        'currency': currency,
        'sent_at': sentAt == null ? null : formatApiDate(sentAt!),
        'pdf_url': pdfUrl,
      };
}

class Estimate {
  const Estimate({
    this.laborMinutes = 0,
    this.billableMinutes = 0,
    this.laborAmount = 0,
    this.materialsAmount = 0,
    this.feesAmount = 0,
    this.total = 0,
    this.currency = '',
  });
  final int laborMinutes;
  final int billableMinutes;
  final double laborAmount;
  final double materialsAmount;
  final double feesAmount;
  final double total;
  final String currency;

  Estimate withMaterials(double materials) => Estimate(
        laborMinutes: laborMinutes,
        billableMinutes: billableMinutes,
        laborAmount: laborAmount,
        materialsAmount: materials,
        feesAmount: feesAmount,
        total: laborAmount + materials + feesAmount,
        currency: currency,
      );

  static Estimate? fromJson(Object? raw) {
    final j = asMapOrNull(raw);
    if (j == null) return null;
    return Estimate(
      laborMinutes: asInt(j['labor_minutes']),
      billableMinutes: asInt(j['billable_minutes']),
      laborAmount: asDouble(j['labor_amount']),
      materialsAmount: asDouble(j['materials_amount']),
      feesAmount: asDouble(j['fees_amount']),
      total: asDouble(j['total']),
      currency: asString(j['currency']),
    );
  }
}

class RequiredFlags {
  const RequiredFlags({this.signature = false, this.photosBefore = false, this.photosAfter = false, this.checklist = false});
  final bool signature;
  final bool photosBefore;
  final bool photosAfter;
  final bool checklist;

  bool get any => signature || photosBefore || photosAfter || checklist;

  factory RequiredFlags.fromJson(Object? raw) {
    final j = asMap(raw);
    return RequiredFlags(
      signature: asBool(j['signature']),
      photosBefore: asBool(j['photos_before']),
      photosAfter: asBool(j['photos_after']),
      checklist: asBool(j['checklist']),
    );
  }
}

/// A field-service order as the UI sees it: the server JSON plus the merged local data (materials, photos,
/// signature, checklist, events) and the local flags.
class Order {
  const Order({
    required this.id,
    this.name = '',
    this.state = OrderState.draft,
    this.serverState = OrderState.draft,
    this.stateLabel = '',
    this.priority = 0,
    this.serviceType,
    this.customer,
    this.contactName = '',
    this.contactPhone = '',
    this.address = const OrderAddress(),
    this.latitude,
    this.longitude,
    this.geofenceRadiusM,
    this.description = '',
    this.instructions = '',
    this.scheduledStart,
    this.scheduledEnd,
    this.plannedMinutes = 0,
    this.assignedTo,
    this.team = '',
    this.assignmentMode = '',
    this.offeredUntil,
    this.timer = const TimerInfo(),
    this.timeLogs = const [],
    this.events = const [],
    this.materials = const [],
    this.photos = const [],
    this.signature,
    this.checklist = const [],
    this.technicianNotes = '',
    this.customerFeedback = '',
    this.invoice,
    this.estimate,
    this.required = const RequiredFlags(),
    this.travelKm = 0,
    this.updatedAt,
    this.distanceKm,
    this.assigned = true,
    this.claimPending = false,
    this.removed = false,
  });

  final int id;
  final String name;

  /// Effective state: the server state with the technician's pending local transitions applied.
  final OrderState state;

  /// State as last confirmed by the server.
  final OrderState serverState;
  final String stateLabel;
  final int priority;
  final ServiceTypeRef? serviceType;
  final Customer? customer;
  final String contactName;
  final String contactPhone;
  final OrderAddress address;
  final double? latitude;
  final double? longitude;
  final int? geofenceRadiusM;
  final String description;
  final String instructions;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;
  final int plannedMinutes;
  final PersonRef? assignedTo;
  final String team;
  final String assignmentMode;
  final DateTime? offeredUntil;
  final TimerInfo timer;
  final List<TimeLog> timeLogs;
  final List<OrderEvent> events;
  final List<OrderMaterial> materials;
  final List<OrderPhoto> photos;
  final SignatureInfo? signature;
  final List<ChecklistItem> checklist;
  final String technicianNotes;
  final String customerFeedback;
  final InvoiceInfo? invoice;
  final Estimate? estimate;
  final RequiredFlags required;
  final double travelKm;
  final DateTime? updatedAt;
  final double? distanceKm;

  // Local flags (not from the server).
  /// True for my orders, false for open offers.
  final bool assigned;

  /// I tapped "Accept" and the answer from the server is still pending.
  final bool claimPending;

  /// The server says this order is no longer mine (reassigned or cancelled by the dispatcher).
  final bool removed;

  bool get hasLocation => latitude != null && longitude != null && !(latitude == 0 && longitude == 0);
  bool get isLocalDraft => id < 0;
  bool get isOffer => !assigned;
  bool get pendingStateChange => state != serverState;

  Order copyWith({
    OrderState? state,
    OrderState? serverState,
    TimerInfo? timer,
    List<TimeLog>? timeLogs,
    List<OrderEvent>? events,
    List<OrderMaterial>? materials,
    List<OrderPhoto>? photos,
    SignatureInfo? signature,
    bool clearSignature = false,
    List<ChecklistItem>? checklist,
    String? technicianNotes,
    String? customerFeedback,
    InvoiceInfo? invoice,
    Estimate? estimate,
    bool? assigned,
    bool? claimPending,
    bool? removed,
    double? distanceKm,
  }) =>
      Order(
        id: id,
        name: name,
        state: state ?? this.state,
        serverState: serverState ?? this.serverState,
        stateLabel: stateLabel,
        priority: priority,
        serviceType: serviceType,
        customer: customer,
        contactName: contactName,
        contactPhone: contactPhone,
        address: address,
        latitude: latitude,
        longitude: longitude,
        geofenceRadiusM: geofenceRadiusM,
        description: description,
        instructions: instructions,
        scheduledStart: scheduledStart,
        scheduledEnd: scheduledEnd,
        plannedMinutes: plannedMinutes,
        assignedTo: assignedTo,
        team: team,
        assignmentMode: assignmentMode,
        offeredUntil: offeredUntil,
        timer: timer ?? this.timer,
        timeLogs: timeLogs ?? this.timeLogs,
        events: events ?? this.events,
        materials: materials ?? this.materials,
        photos: photos ?? this.photos,
        signature: clearSignature ? null : (signature ?? this.signature),
        checklist: checklist ?? this.checklist,
        technicianNotes: technicianNotes ?? this.technicianNotes,
        customerFeedback: customerFeedback ?? this.customerFeedback,
        invoice: invoice ?? this.invoice,
        estimate: estimate ?? this.estimate,
        required: required,
        travelKm: travelKm,
        updatedAt: updatedAt,
        distanceKm: distanceKm ?? this.distanceKm,
        assigned: assigned ?? this.assigned,
        claimPending: claimPending ?? this.claimPending,
        removed: removed ?? this.removed,
      );

  /// Parses an order object of API.md section 2. Missing or mistyped fields never throw.
  factory Order.fromJson(Map<String, dynamic> j) {
    final state = OrderState.parse(asStringOrNull(j['state']));
    return Order(
      id: asInt(j['id']),
      name: asString(j['name']),
      state: state,
      serverState: state,
      stateLabel: asString(j['state_label']),
      priority: asInt(j['priority']).clamp(0, 2),
      serviceType: ServiceTypeRef.fromJson(j['service_type']),
      customer: Customer.fromJson(j['customer']),
      contactName: asString(j['contact_name']),
      contactPhone: asString(j['contact_phone']),
      address: OrderAddress.fromJson(j['address']),
      latitude: asDoubleOrNull(j['latitude']),
      longitude: asDoubleOrNull(j['longitude']),
      geofenceRadiusM: asIntOrNull(j['geofence_radius_m']),
      description: asString(j['description']),
      instructions: asString(j['instructions']),
      scheduledStart: parseDate(j['scheduled_start']),
      scheduledEnd: parseDate(j['scheduled_end']),
      plannedMinutes: asInt(j['planned_minutes']),
      assignedTo: PersonRef.fromJson(j['assigned_to']),
      team: asString(j['team']),
      assignmentMode: asString(j['assignment_mode']),
      offeredUntil: parseDate(j['offered_until']),
      timer: TimerInfo.fromJson(j['timer']),
      timeLogs: asMapList(j['time_logs']).map(TimeLog.fromJson).toList(growable: false),
      events: asMapList(j['events']).map(OrderEvent.fromJson).toList(growable: false),
      materials: asMapList(j['materials']).map(OrderMaterial.fromJson).toList(growable: false),
      photos: asMapList(j['photos']).map(OrderPhoto.fromJson).toList(growable: false),
      signature: SignatureInfo.fromJson(j['signature']),
      checklist: asMapList(j['checklist']).map(ChecklistItem.fromJson).toList(growable: false),
      technicianNotes: asString(j['technician_notes']),
      customerFeedback: asString(j['customer_feedback']),
      invoice: InvoiceInfo.fromJson(j['invoice']),
      estimate: Estimate.fromJson(j['estimate']),
      required: RequiredFlags.fromJson(j['required']),
      travelKm: asDouble(j['travel_km']),
      updatedAt: parseDate(j['updated_at']),
      distanceKm: asDoubleOrNull(j['distance_km']),
    );
  }
}
