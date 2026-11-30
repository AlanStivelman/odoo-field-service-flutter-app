import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_http.dart';
import 'helpers/test_env.dart';

Future<void> _fill(TestEnv env, int n, {int cap = 20000}) async {
  for (var i = 0; i < n; i++) {
    await env.tracking.add(lat: 25 + i / 100000, lng: 55, recordedAt: DateTime.utc(2026, 10, 26, 9).add(Duration(seconds: i)), battery: 80, network: 'wifi', orderId: 3, cap: cap);
  }
}

void main() {
  late TestEnv env;
  setUp(() => env = TestEnv());
  tearDown(() => env.dispose());

  test('the queue keeps the newest points when it grows beyond the cap (oldest first removed)', () async {
    await _fill(env, 30, cap: 20);
    expect(await env.tracking.count(), 20);
    final batch = await env.tracking.nextBatch(100);
    expect(batch.first.lat, closeTo(25 + 10 / 100000, 1e-9), reason: 'points 0..9 were dropped');
    expect(batch.last.lat, closeTo(25 + 29 / 100000, 1e-9));
  });

  test('points are sent in batches of the configured size and deleted after the acknowledgement', () async {
    await _fill(env, 250);
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.ok({'accepted': (r.body['points'] as List).length, 'duplicates': 0, 'rejected': 0, 'geofence': null, 'next_interval_s': 30}));
    final result = await env.uploader.flush(batchSize: 100);
    expect(result.ok, isTrue);
    expect(result.sent, 250);
    final sizes = env.http.where('POST', '/tracking/batch').map((r) => (r.body['points'] as List).length).toList();
    expect(sizes, [100, 100, 50]);
    expect(await env.tracking.count(), 0);
    final first = (env.http.requests.first.body['points'] as List).first as Map;
    expect(first.keys, containsAll(['uuid', 'lat', 'lng', 'accuracy', 'speed', 'heading', 'altitude', 'battery', 'charging', 'network', 'order_id', 'moving', 'recorded_at']));
    expect(first['network'], 'wifi');
    expect(first['order_id'], 3);
    expect(first['recorded_at'], '2026-10-26T09:00:00Z');
  });

  test('a failed batch stays in the queue; the next flush sends it again with the same uuids', () async {
    await _fill(env, 5);
    env.http.offline = true;
    var result = await env.uploader.flush(batchSize: 100);
    expect(result.offline, isTrue);
    expect(await env.tracking.count(), 5);
    final before = (await env.tracking.nextBatch(10)).map((p) => p.uuid).toList();
    env.http.offline = false;
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.ok({'accepted': 5, 'duplicates': 0, 'rejected': 0, 'geofence': null}));
    result = await env.uploader.flush(batchSize: 100);
    expect(result.ok, isTrue);
    expect((env.http.requests.single.body['points'] as List).map((p) => (p as Map)['uuid']).toList(), before);
    expect(await env.tracking.count(), 0);
  });

  test('a server error keeps the queue and reports the message', () async {
    await _fill(env, 3);
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.error(500, 'server_error', 'down'));
    final result = await env.uploader.flush();
    expect(result.error, 'down');
    expect(await env.tracking.count(), 3);
  });

  test('the answer carries the server geofence hint', () async {
    await _fill(env, 1);
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.ok({'accepted': 1, 'duplicates': 0, 'rejected': 0, 'geofence': {'order_id': 12, 'action': 'prompt'}, 'next_interval_s': 30}));
    final result = await env.uploader.flush();
    expect(result.lastAnswer!.geofenceOrderId, 12);
    expect(result.lastAnswer!.geofenceAction, 'prompt');
    expect(result.lastAnswer!.nextIntervalSeconds, 30);
  });

  test('a batch the server refuses as malformed is dropped so it cannot block the queue', () async {
    await _fill(env, 2);
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.error(400, 'bad_request', 'nope'));
    final result = await env.uploader.flush();
    expect(result.ok, isTrue);
    expect(await env.tracking.count(), 0);
  });
}
