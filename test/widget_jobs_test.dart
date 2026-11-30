import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/sync/models/outbox_op.dart';

import 'helpers/test_env.dart';
import 'helpers/widget_harness.dart';

Future<void> _seed(Harness h, WidgetTester tester) async {
  final env = h.repos.env;
  final now = DateTime.now().toUtc();
  String iso(DateTime d) => '${d.toIso8601String().split('.').first}Z';
  await tester.runAsync(() async {
    await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'in_progress', extra: {
      'name': 'FS/2026/00001',
      'priority': 2,
      'customer': {'id': 1, 'name': 'Creek Side Cafe', 'phone': '+971 50 555 0122', 'email': 'a@b.c'},
      'address': {'text': 'Al Seef Road, Dubai'},
      'scheduled_start': iso(now),
      'scheduled_end': iso(now.add(const Duration(hours: 1))),
      'events': [
        {'uuid': 'e1', 'from': 'arrived', 'to': 'in_progress', 'at': iso(now.subtract(const Duration(minutes: 25)))},
      ],
    }));
    await env.orders.mergeServerOrder(TestEnv.orderJson(2, state: 'assigned', extra: {
      'name': 'FS/2026/00002',
      'customer': {'id': 2, 'name': 'Marina Heights'},
      'scheduled_start': iso(now.add(const Duration(minutes: 30))),
    }));
    await env.orders.mergeServerOrder(TestEnv.orderJson(3, state: 'assigned', extra: {
      'name': 'FS/2026/00003',
      'customer': {'id': 3, 'name': 'Future Villa'},
      'scheduled_start': iso(now.add(const Duration(days: 3))),
    }));
    await env.orders.mergeServerOrder(TestEnv.orderJson(4, state: 'completed', extra: {'name': 'FS/2026/00004', 'customer': {'id': 4, 'name': 'Done Clinic'}}));
    await env.orders.mergeOffers([
      TestEnv.orderJson(10, state: 'draft', extra: {'name': 'FS/2026/00010', 'customer': {'id': 5, 'name': 'Sunrise Bakery'}, 'distance_km': 7.85, 'assignment_mode': 'pool'}),
    ]);
  });
}

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final lang in ['en', 'ar']) {
    final ar = lang == 'ar';
    group('jobs list ($lang)', () {
      testWidgets('tabs, grouping, search and empty states', (tester) async {
        final h = await Harness.create(language: lang);
        await _seed(h, tester);
        await tester.pumpWidget(h.app());
        await settle(tester);

        expect(Directionality.of(tester.element(find.byType(Scaffold).first)), ar ? TextDirection.rtl : TextDirection.ltr);
        expect(find.text(ar ? 'اليوم' : 'Today'), findsWidgets);
        expect(find.text(ar ? 'العروض' : 'Offers'), findsOneWidget);
        // Today: the in-progress job and the job planned later today, grouped by state.
        expect(find.text('Creek Side Cafe'), findsOneWidget);
        expect(find.text('Marina Heights'), findsOneWidget);
        expect(find.text('Future Villa'), findsNothing);
        expect(find.text('Done Clinic'), findsNothing);
        expect(find.textContaining(ar ? 'قيد التنفيذ' : 'In progress'), findsWidgets);
        expect(find.text(ar ? 'عاجلة' : 'Urgent'), findsOneWidget, reason: 'priority badge');

        // Upcoming
        await tester.tap(find.text(ar ? 'القادمة' : 'Upcoming'));
        await settle(tester);
        expect(find.text('Future Villa'), findsOneWidget);
        expect(find.text('Creek Side Cafe'), findsNothing);

        // History
        await tester.tap(find.text(ar ? 'السجل' : 'History'));
        await settle(tester);
        expect(find.text('Done Clinic'), findsOneWidget);

        await h.dispose(tester);
      });

      testWidgets('offers: accept shows the waiting state and queues a claim', (tester) async {
        final h = await Harness.create(language: lang);
        await _seed(h, tester);
        await tester.pumpWidget(h.app());
        await settle(tester);
        await tester.tap(find.text(ar ? 'العروض' : 'Offers'));
        await settle(tester);
        expect(find.text('Sunrise Bakery'), findsOneWidget);
        expect(find.text(ar ? 'قبول المهمة' : 'Accept job'), findsOneWidget);
        expect(find.textContaining('7'), findsWidgets, reason: 'distance is shown');

        await tester.tap(find.text(ar ? 'قبول المهمة' : 'Accept job'));
        await settle(tester);
        expect(find.text(ar ? 'بانتظار الخادم…' : 'Waiting for the server…'), findsOneWidget);
        final ops = await tester.runAsync(() => h.repos.env.outbox.all());
        expect(ops!.single.type, OpType.claim);
        expect(ops.single.orderId, 10);
        await h.dispose(tester);
      });

      testWidgets('search filters the list', (tester) async {
        final h = await Harness.create(language: lang);
        await _seed(h, tester);
        await tester.pumpWidget(h.app());
        await settle(tester);
        await tester.tap(find.byIcon(Icons.search));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'marina');
        await settle(tester);
        expect(find.text('Marina Heights'), findsOneWidget);
        expect(find.text('Creek Side Cafe'), findsNothing);
        await h.dispose(tester);
      });

      testWidgets('empty state when there is nothing today', (tester) async {
        final h = await Harness.create(language: lang);
        await tester.pumpWidget(h.app());
        await settle(tester);
        expect(find.text(ar ? 'لا مهام مخطّطة اليوم' : 'Nothing planned for today'), findsOneWidget);
        await h.dispose(tester);
      });
    });
  }
}
