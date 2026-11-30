// DEVELOPMENT HELPER, NOT PART OF THE APP.
//
// A tiny in-memory fake of the Field Service API (API.md) so the app can be tried without an Odoo server:
//
//   dart run tool/fake_fsm_server.dart [port]          # default port 8190
//   flutter run --dart-define=SITE_URL=http://localhost:8190      (Android emulator: http://10.0.2.2:8190)
//
// Sign in with  tech@example.com / tech.  Data lives in memory and is lost when the server stops.
// It implements just enough of the contract to demo the offline flow: login, config, sync (all operation types),
// tracking batches, catalog lookup, customers, order details and small PDF / image answers.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

DateTime _now() => DateTime.now().toUtc();
String _iso(DateTime d) => '${d.toUtc().toIso8601String().split('.').first}Z';

final Map<int, Map<String, dynamic>> orders = {};
final List<Map<String, dynamic>> products = [];
int _nextOrderId = 100;
int _nextInvoiceId = 1;
final Set<String> _seenOps = {};
final Map<String, Map<String, dynamic>> _opResults = {};

const _transitions = {
  'assigned': ['en_route'],
  'en_route': ['arrived', 'in_progress'],
  'arrived': ['in_progress'],
  'in_progress': ['on_hold', 'completed'],
  'on_hold': ['in_progress'],
};

Map<String, dynamic> _config() => {
      'company': {
        'name': 'Demo Services',
        'currency': {'symbol': '\$', 'position': 'before', 'decimals': 2, 'code': 'USD'},
      },
      'features': {
        'signature_required': true,
        'photos_before_required': false,
        'photos_after_required': false,
        'checklist_required': false,
        'allow_create_orders': true,
        'allow_add_products': true,
        'allow_edit_price': false,
        'show_prices': true,
        'invoice': {'create': true, 'post': true, 'send': true},
        'allow_decline': true,
        'allow_release': true,
        'allow_negative_van_stock': true,
        'late_edit_hours': 24,
      },
      'hold_reasons': [
        {'id': 1, 'name': 'Waiting for parts', 'code': 'parts', 'requires_note': false, 'pauses_timer': true},
        {'id': 2, 'name': 'No access to the site', 'code': 'no_access', 'requires_note': true, 'pauses_timer': true},
        {'id': 3, 'name': 'Break', 'code': 'break', 'requires_note': false, 'pauses_timer': true},
      ],
      'service_types': [
        {'id': 1, 'name': 'Repair', 'color': '#2563eb', 'default_minutes': 90, 'billing_mode': 'time', 'checklist': []},
        {'id': 2, 'name': 'Installation', 'color': '#059669', 'default_minutes': 180, 'billing_mode': 'time', 'checklist': []},
      ],
      'tracking': {'mode': 'on_job', 'interval_moving_s': 30, 'interval_idle_s': 300, 'distance_filter_m': 25, 'low_battery_pct': 20, 'work_start': 7.0, 'work_end': 19.0, 'batch_size': 100, 'privacy_text': 'Your location is shared with your employer only while a job is under way.'},
      'geofence': {'enabled': true, 'radius_m': 120, 'action': 'prompt', 'dwell_s': 20},
      'sync': {'poll_interval_s': 60, 'photo_max_px': 1600, 'photo_quality': 70},
      'map': {'tile_url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', 'attribution': '© OpenStreetMap contributors'},
      'firebase': {'api_key': '', 'project_id': '', 'android_app_id': '', 'ios_app_id': '', 'sender_id': ''},
    };

Map<String, dynamic> _order(int id, String name, String state, String customer, double lat, double lng, {int hoursFromNow = 1, bool offer = false}) {
  final start = _now().add(Duration(hours: hoursFromNow));
  return {
    'id': id,
    'name': name,
    'state': state,
    'state_label': state,
    'priority': id % 3 == 0 ? 1 : 0,
    'service_type': {'id': 1, 'name': 'Repair', 'color': '#2563eb'},
    'customer': {'id': id, 'name': customer, 'phone': '+971 4 000 000$id', 'mobile': '', 'email': 'customer$id@example.com'},
    'contact_name': 'Front desk',
    'contact_phone': '+971 50 000 000$id',
    'address': {'text': '$id Demo Street, Dubai, UAE', 'street': '$id Demo Street', 'city': 'Dubai'},
    'latitude': lat,
    'longitude': lng,
    'geofence_radius_m': 120,
    'description': 'Demo job $name',
    'instructions': 'Call before arrival',
    'scheduled_start': _iso(start),
    'scheduled_end': _iso(start.add(const Duration(minutes: 90))),
    'planned_minutes': 90,
    'assigned_to': offer ? null : {'id': 1, 'name': 'Demo Technician'},
    'team': 'Demo team',
    'assignment_mode': offer ? 'pool' : 'direct',
    'offered_until': null,
    'timer': {'running': false, 'worked_seconds': 0, 'running_since': null},
    'time_logs': [],
    'events': [],
    'materials': [],
    'photos': [],
    'signature': null,
    'checklist': [
      {'id': id * 10 + 1, 'name': 'Check the unit', 'required': true, 'done': false, 'note': ''},
      {'id': id * 10 + 2, 'name': 'Clean the site', 'required': false, 'done': false, 'note': ''},
    ],
    'technician_notes': '',
    'customer_feedback': '',
    'invoice': null,
    'estimate': {'labor_minutes': 0, 'billable_minutes': 0, 'labor_amount': 0.0, 'materials_amount': 0.0, 'fees_amount': 25.0, 'total': 25.0, 'currency': 'USD'},
    'required': {'signature': true, 'photos_before': false, 'photos_after': false, 'checklist': false},
    'travel_km': 0.0,
    'updated_at': _iso(_now()),
    if (offer) 'distance_km': 4.2,
  };
}

void _seed() {
  orders[1] = _order(1, 'DEMO/0001', 'assigned', 'Creek Side Cafe', 25.2048, 55.2708);
  orders[2] = _order(2, 'DEMO/0002', 'assigned', 'Marina Heights', 25.0805, 55.1403, hoursFromNow: 3);
  orders[3] = _order(3, 'DEMO/0003', 'assigned', 'Palm Villa', 25.1124, 55.1390, hoursFromNow: 30);
  orders[10] = _order(10, 'DEMO/0010', 'draft', 'Sunrise Bakery', 25.113, 55.2, offer: true);
  const names = ['HVAC air filter', 'Run capacitor 35 uF', 'Digital thermostat', 'Copper pipe 15 mm', 'PTFE tape', 'Circuit breaker 20 A'];
  for (var i = 0; i < names.length; i++) {
    products.add({
      'id': i + 1,
      'name': names[i],
      'default_code': 'DEMO-${i + 1}',
      'barcode': '629100300${1000 + i}',
      'uom': 'Units',
      'uom_id': 1,
      'price': 10.0 + i * 7.5,
      'category': 'Parts',
      'image_url': '',
      'billable_default': true,
      'tracking': 'none',
      'van_qty': i < 3 ? 5.0 : 0.0,
      'updated_at': _iso(_now()),
    });
  }
}

Map<String, dynamic> _applyOp(Map<String, dynamic> op) {
  final uuid = op['uuid'] as String;
  if (_seenOps.contains(uuid)) return {..._opResults[uuid]!, 'status': 'duplicate'};
  final type = op['type'] as String;
  final payload = Map<String, dynamic>.from(op['payload'] as Map? ?? {});
  final orderId = op['order_id'] as int?;
  final order = orderId == null ? null : orders[orderId];
  Map<String, dynamic> result(String status, {String? code, String? message, Map<String, dynamic> data = const {}}) =>
      {'uuid': uuid, 'status': status, 'order_id': orderId, 'code': code, 'message': message, 'data': data};

  Map<String, dynamic> done(Map<String, dynamic> r) {
    _seenOps.add(uuid);
    _opResults[uuid] = r;
    if (order != null) order['updated_at'] = _iso(_now());
    return r;
  }

  if (type == 'order_create') {
    final id = _nextOrderId++;
    final o = _order(id, 'DEMO/${id.toString().padLeft(4, '0')}', 'assigned', (payload['customer'] as Map?)?['name'] as String? ?? 'Customer ${payload['customer_id']}', (payload['lat'] as num?)?.toDouble() ?? 25.2, (payload['lng'] as num?)?.toDouble() ?? 55.27);
    o['description'] = payload['description'] ?? '';
    orders[id] = o;
    return done(result('applied', data: {'order_id': id}));
  }
  if (order == null) return done(result('rejected', code: 'not_found', message: 'Order not found'));

  switch (type) {
    case 'transition':
      final from = order['state'] as String;
      final to = payload['to'] as String;
      if (!(_transitions[from]?.contains(to) ?? false) && to != 'assigned') {
        return done(result('conflict', code: 'invalid_transition', message: 'Cannot go from $from to $to'));
      }
      if (to == 'completed' && order['signature'] == null) {
        return done(result('rejected', code: 'missing_requirement', message: 'signature'));
      }
      order['state'] = to;
      order['state_label'] = to;
      (order['events'] as List).add({
        'uuid': uuid,
        'from': from,
        'to': to,
        'at': op['device_time'],
        'latitude': payload['lat'],
        'longitude': payload['lng'],
        'accuracy': payload['accuracy'],
        'source': payload['source'] ?? 'manual',
        'by': 'Demo Technician',
      });
      _recomputeTimer(order);
      return done(result('applied'));
    case 'claim':
      if (order['assigned_to'] != null) return done(result('rejected', code: 'already_taken', message: 'Taken'));
      order['assigned_to'] = {'id': 1, 'name': 'Demo Technician'};
      order['state'] = 'assigned';
      order.remove('distance_km');
      return done(result('applied'));
    case 'decline':
      order['assigned_to'] = null;
      order['state'] = 'draft';
      return done(result('applied'));
    case 'material_set':
      final lines = order['materials'] as List;
      lines.removeWhere((m) => (m as Map)['uuid'] == payload['line_uuid']);
      if (payload['deleted'] != true) {
        final p = products.firstWhere((p) => p['id'] == payload['product_id'], orElse: () => {'name': 'Unknown', 'price': 0.0, 'default_code': ''});
        lines.add({
          'uuid': payload['line_uuid'],
          'id': Random().nextInt(100000),
          'product_id': payload['product_id'],
          'name': p['name'],
          'default_code': p['default_code'],
          'barcode': p['barcode'] ?? '',
          'qty': payload['qty'],
          'uom': 'Units',
          'unit_price': p['price'],
          'billable': payload['billable'] ?? true,
          'subtotal': (payload['qty'] as num) * (p['price'] as num),
          'note': payload['note'] ?? '',
          'consumed': false,
        });
      }
      final sum = lines.fold<double>(0, (s, m) => s + ((m as Map)['billable'] == true ? (m['subtotal'] as num).toDouble() : 0));
      final est = order['estimate'] as Map<String, dynamic>;
      est['materials_amount'] = sum;
      est['total'] = sum + (est['labor_amount'] as num) + (est['fees_amount'] as num);
      return done(result('applied'));
    case 'photo_add':
      (order['photos'] as List).add({
        'uuid': payload['photo_uuid'],
        'id': Random().nextInt(100000),
        'kind': payload['kind'],
        'caption': payload['caption'] ?? '',
        'taken_at': payload['taken_at'],
        'thumb_url': '/api/fsm/v1/photos/1?size=thumb',
        'url': '/api/fsm/v1/photos/1',
      });
      return done(result('applied'));
    case 'signature_set':
      order['signature'] = {'signer_name': payload['signer_name'], 'signed_at': payload['signed_at'], 'url': '/api/fsm/v1/orders/$orderId/signature'};
      return done(result('applied'));
    case 'notes_set':
      if (payload.containsKey('technician_notes')) order['technician_notes'] = payload['technician_notes'];
      if (payload.containsKey('customer_feedback')) order['customer_feedback'] = payload['customer_feedback'];
      return done(result('applied'));
    case 'checklist_set':
      for (final item in order['checklist'] as List) {
        if ((item as Map)['id'] == payload['item_id']) {
          item['done'] = payload['done'];
          if (payload['note'] != null) item['note'] = payload['note'];
        }
      }
      return done(result('applied'));
    case 'invoice':
      if (order['state'] != 'completed') return done(result('rejected', code: 'order_closed', message: 'Complete the order first'));
      final action = payload['action'];
      var invoice = order['invoice'] as Map<String, dynamic>?;
      if (action == 'create' || invoice == null) {
        invoice ??= {
          'id': _nextInvoiceId,
          'name': 'INV/DEMO/${(_nextInvoiceId++).toString().padLeft(4, '0')}',
          'state': 'draft',
          'amount_total': (order['estimate'] as Map)['total'],
          'currency': 'USD',
          'sent_at': null,
          'pdf_url': '/api/fsm/v1/orders/$orderId/invoice.pdf',
        };
        order['invoice'] = invoice;
      }
      if (action == 'post' || action == 'send') invoice['state'] = 'posted';
      if (action == 'send') invoice['sent_at'] = _iso(_now());
      return done(result('applied', data: {'invoice_id': invoice['id'], 'name': invoice['name'], 'state': invoice['state'], 'amount_total': invoice['amount_total'], 'sent': action == 'send'}));
  }
  return done(result('rejected', code: 'invalid_payload', message: 'Unknown operation $type'));
}

void _recomputeTimer(Map<String, dynamic> order) {
  final events = (order['events'] as List).cast<Map<String, dynamic>>();
  var worked = 0;
  DateTime? since;
  for (var i = 0; i < events.length; i++) {
    final at = DateTime.parse(events[i]['at'] as String);
    final end = i + 1 < events.length ? DateTime.parse(events[i + 1]['at'] as String) : _now();
    if (events[i]['to'] == 'in_progress') {
      worked += end.difference(at).inSeconds;
      if (i + 1 == events.length) since = at;
    }
  }
  order['timer'] = {'running': since != null, 'worked_seconds': worked, 'running_since': since == null ? null : _iso(since)};
}

Future<void> _handle(HttpRequest req) async {
  final path = req.uri.path.replaceFirst('/api/fsm/v1', '');
  Map<String, dynamic> body = {};
  if (req.method == 'POST') {
    final text = await utf8.decoder.bind(req).join();
    if (text.isNotEmpty) body = jsonDecode(text) as Map<String, dynamic>;
  }

  void send(int status, Object json) {
    req.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(json));
    req.response.close();
  }

  void error(int status, String code, String message) => send(status, {'error': {'code': code, 'message': message}});

  if (path == '/ping') return send(200, {'ok': true, 'api_version': 1, 'server_time': _iso(_now())});
  if (path == '/auth/login') {
    if (body['login'] == 'tech@example.com' && body['password'] == 'tech') {
      return send(200, {
        'token': 'fake-token',
        'user': {'id': 1, 'name': 'Demo Technician', 'email': 'tech@example.com', 'employee_id': 1, 'team_ids': [1], 'image_url': ''},
        'config': _config(),
      });
    }
    return error(401, 'unauthorized', 'Wrong login or password');
  }
  if (req.headers.value('authorization') != 'Bearer fake-token') return error(401, 'unauthorized', 'Sign in first');

  switch (path) {
    case '/auth/logout':
    case '/auth/push-token':
      return send(200, {'ok': true});
    case '/auth/me':
      return send(200, {'user': {'id': 1, 'name': 'Demo Technician'}, 'config': _config()});
    case '/config':
      return send(200, _config());
    case '/sync':
      final results = [for (final op in (body['ops'] as List? ?? [])) _applyOp(op as Map<String, dynamic>)];
      final mine = orders.values.where((o) => o['assigned_to'] != null).toList();
      final offers = orders.values.where((o) => o['assigned_to'] == null && o['state'] == 'draft').toList();
      return send(200, {
        'server_time': _iso(_now()),
        'cursor': _iso(_now()),
        'results': results,
        'orders': mine,
        'removed_order_ids': [],
        'offers': offers,
        if (body['include_catalog'] == true) 'catalog': {'products': products, 'deleted_ids': [], 'cursor': _iso(_now())},
        'van_stock': [for (final p in products) if ((p['van_qty'] as num) > 0) {'product_id': p['id'], 'qty': p['van_qty']}],
      });
    case '/tracking/batch':
      final points = body['points'] as List? ?? [];
      return send(200, {'accepted': points.length, 'duplicates': 0, 'rejected': 0, 'geofence': null, 'next_interval_s': 30});
    case '/catalog/lookup':
      final code = req.uri.queryParameters['barcode'];
      final hit = products.where((p) => p['barcode'] == code).toList();
      return hit.isEmpty ? error(404, 'not_found', 'Unknown barcode') : send(200, {'product': hit.first});
    case '/customers':
      return send(200, {
        'customers': [
          {'id': 1, 'name': 'Creek Side Cafe', 'phone': '+971 4 000 0001', 'email': 'a@example.com', 'city': 'Dubai'},
          {'id': 2, 'name': 'Marina Heights', 'phone': '+971 4 000 0002', 'email': 'b@example.com', 'city': 'Dubai'},
        ],
      });
    case '/van-stock':
      return send(200, {'location': {'id': 1, 'name': 'Van'}, 'lines': []});
  }
  final order = RegExp(r'^/orders/(\d+)$').firstMatch(path);
  if (order != null) {
    final o = orders[int.parse(order.group(1)!)];
    return o == null ? error(404, 'not_found', 'Order not found') : send(200, o);
  }
  if (RegExp(r'^/orders/\d+/(invoice|report)\.pdf$').hasMatch(path)) {
    req.response
      ..headers.contentType = ContentType('application', 'pdf')
      ..add(utf8.encode('%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 300 200]>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF'));
    return req.response.close();
  }
  error(404, 'not_found', 'No such endpoint: $path');
}

Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.parse(args.first) : 8190;
  _seed();
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('Fake Field Service API on http://localhost:$port/api/fsm/v1   (login tech@example.com / tech)');
  await for (final request in server) {
    try {
      await _handle(request);
    } catch (e) {
      request.response
        ..statusCode = 500
        ..write(jsonEncode({'error': {'code': 'server_error', 'message': '$e'}}));
      await request.response.close();
    }
  }
}
