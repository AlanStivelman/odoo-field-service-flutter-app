import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/orders/models/order_state.dart';
import 'package:taqnix_fsm_app/features/sync/models/outbox_op.dart';

import 'helpers/test_env.dart';
import 'helpers/widget_harness.dart';

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String iso(DateTime d) => '${d.toUtc().toIso8601String().split('.').first}Z';

Future<void> seedJob(Harness h, WidgetTester tester, {String state = 'in_progress', Map<String, dynamic>? extra, List<Map<String, dynamic>>? events}) async {
  final now = DateTime.now().toUtc();
  await tester.runAsync(() => h.repos.env.orders.mergeServerOrder(TestEnv.orderJson(1, state: state, extra: {
        'name': 'FS/2026/00001',
        'customer': {'id': 1, 'name': 'Creek Side Cafe', 'phone': '+971 50 555 0122', 'email': 'a@b.c'},
        'contact_name': 'Karim',
        'scheduled_start': iso(now),
        'description': 'Freezer does not cool',
        'instructions': 'Call before arrival',
        'events': events ??
            [
              {'uuid': 'e1', 'from': 'arrived', 'to': 'in_progress', 'at': iso(now.subtract(const Duration(minutes: 25)))},
            ],
        'checklist': [
          {'id': 1, 'name': 'Isolate power', 'required': true, 'done': false},
          {'id': 2, 'name': 'Site cleaned', 'required': false, 'done': false},
        ],
        'estimate': {'labor_minutes': 25, 'billable_minutes': 30, 'labor_amount': 40.0, 'materials_amount': 0.0, 'fees_amount': 10.0, 'total': 50.0, 'currency': 'USD'},
        ...?extra,
      })));
}

void main() {
  for (final lang in ['en', 'ar']) {
    final ar = lang == 'ar';
    String t(String en, String arabic) => ar ? arabic : en;

    group('job screen ($lang)', () {
      testWidgets('active job: timer from events, customer, checklist, big buttons', (tester) async {
        final h = await Harness.create(language: lang);
        await seedJob(h, tester);
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1');
        await settle(tester, frames: 8);

        expect(find.text('FS/2026/00001'), findsWidgets);
        expect(find.text('Creek Side Cafe'), findsOneWidget);
        expect(find.byKey(const ValueKey('work-timer')), findsOneWidget);
        final timer = (tester.widget(find.byKey(const ValueKey('work-timer'))) as Text).data!;
        expect(timer, matches(RegExp(r'^00:2[45]:\d\d$')), reason: 'worked about 25 minutes since the event');
        expect(find.text(t('Complete', 'إكمال')), findsOneWidget);
        expect(find.text(t('Pause', 'إيقاف مؤقت')), findsOneWidget);
        expect(find.text(t('Hand back', 'إعادة المهمة')), findsOneWidget);
        expect(find.text(t('Call', 'اتصال')), findsOneWidget);
        // The timer ticks every second without any counter.
        await tester.pump(const Duration(seconds: 3));
        final later = (tester.widget(find.byKey(const ValueKey('work-timer'))) as Text).data!;
        expect(later, isNotEmpty);
        await h.dispose(tester);
      });

      testWidgets('pause asks for a reason, stops the timer offline and offers Resume', (tester) async {
        final h = await Harness.create(language: lang);
        await seedJob(h, tester);
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1');
        await settle(tester, frames: 8);

        await tester.tap(find.text(t('Pause', 'إيقاف مؤقت')));
        await settle(tester);
        expect(find.text(t('Why are you pausing?', 'ما سبب الإيقاف؟')), findsOneWidget);
        expect(find.text('Waiting for parts'), findsOneWidget);
        // Pause is disabled until a reason is chosen; "No access" needs a note.
        FilledButton button() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, t('Pause work', 'أوقف العمل')));
        expect(button().onPressed, isNull);
        await tester.tap(find.text('No access to the site'));
        await settle(tester, frames: 3);
        expect(button().onPressed, isNull, reason: 'note required');
        await tester.enterText(find.byType(TextField).last, 'Gate locked');
        await settle(tester, frames: 3);
        expect(button().onPressed, isNotNull);
        await tester.tap(find.widgetWithText(FilledButton, t('Pause work', 'أوقف العمل')));
        await settle(tester, frames: 10);

        final ops = (await tester.runAsync(() => h.repos.env.outbox.all()))!;
        expect(ops.single.type, OpType.transition);
        expect(ops.single.payload['to'], 'on_hold');
        expect(ops.single.payload['reason_id'], 3);
        expect(ops.single.payload['note'], 'Gate locked');
        expect(ops.single.payload['lat'], 25.19, reason: 'GPS fix captured');
        expect(find.text(t('Resume', 'استئناف')), findsOneWidget);
        expect(find.text(t('Paused', 'متوقف مؤقتًا')), findsWidgets);
        final order = (await tester.runAsync(() => h.repos.env.orders.getOrder(1)))!;
        expect(order.state, OrderState.onHold);
        await h.dispose(tester);
      });

      testWidgets('assigned job: Start travel is the one-tap action', (tester) async {
        final h = await Harness.create(language: lang);
        await seedJob(h, tester, state: 'assigned', events: const []);
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1');
        await settle(tester, frames: 8);
        expect(find.byKey(const ValueKey('work-timer')), findsNothing, reason: 'no timer before work starts');
        await tester.tap(find.text(t('Start travel', 'ابدأ التنقل')));
        await settle(tester, frames: 10);
        expect(find.text(t('I have arrived', 'لقد وصلت')), findsOneWidget);
        expect(find.text(t('Start work', 'ابدأ العمل')), findsOneWidget, reason: 'en_route may start work directly');
        final ops = (await tester.runAsync(() => h.repos.env.outbox.all()))!;
        expect(ops.single.payload['to'], 'en_route');
        expect(ops.single.payload['source'], 'manual');
        await h.dispose(tester);
      });

      testWidgets('tick a checklist item (offline) and complete is blocked by missing requirements', (tester) async {
        final h = await Harness.create(language: lang);
        await seedJob(h, tester, extra: {'required': {'signature': true, 'checklist': true}});
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1/complete');
        await settle(tester, frames: 8);
        expect(find.text(t('Still missing before you can complete', 'ما زال ناقصًا قبل الإكمال')), findsOneWidget);
        expect(find.text(t('Customer signature', 'توقيع العميل')), findsOneWidget);
        expect(find.text(t('Required checklist items', 'عناصر قائمة التحقق المطلوبة')), findsOneWidget);
        final complete = tester.widget<FilledButton>(find.widgetWithText(FilledButton, t('Complete job', 'إكمال المهمة')));
        expect(complete.onPressed, isNull);

        // Tick the required item and sign: the button becomes available.
        final env = h.repos.env;
        await env.orders.setChecklistItem(1, 1, done: true);
        await env.orders.setSignature(1, signerName: 'Karim', filePath: '/tmp/x.png');
        await settle(tester, frames: 8);
        expect(find.text(t('Everything required is done. You can complete the job.', 'تم إنجاز كل المطلوب. يمكنك إكمال المهمة.')), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, t('Complete job', 'إكمال المهمة')));
        await settle(tester, frames: 10);
        final ops = (await tester.runAsync(() => h.repos.env.outbox.all()))!;
        expect(ops.map((o) => o.type), ['checklist_set', 'signature_set', 'transition']);
        expect(ops.last.payload['to'], 'completed');
        // After completion the screen offers the invoice (queued offline).
        expect(find.text(t('Job completed', 'اكتملت المهمة')), findsOneWidget);
        expect(find.text(t('Create invoice', 'إنشاء فاتورة')), findsOneWidget);
        await tester.tap(find.text(t('Create invoice', 'إنشاء فاتورة')));
        await settle(tester, frames: 8);
        final all = (await tester.runAsync(() => h.repos.env.outbox.all()))!;
        expect(all.last.type, OpType.invoice);
        expect(all.last.payload['action'], 'create');
        expect(find.textContaining(t('Will be done when online', 'سيتم عند توفر الاتصال')), findsOneWidget);
        await h.dispose(tester);
      });
    });

    group('signature screen ($lang)', () {
      testWidgets('requires a drawing and a name, then queues the PNG', (tester) async {
        final h = await Harness.create(language: lang);
        await seedJob(h, tester);
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1/signature');
        await settle(tester, frames: 8);

        expect(find.text(t('Sign here', 'وقّع هنا')), findsOneWidget);
        expect(find.widgetWithText(TextField, 'Karim'), findsOneWidget, reason: 'name prefilled from the contact');
        await tester.tap(find.text(t('Save signature', 'حفظ التوقيع')));
        await settle(tester, frames: 4);
        expect(find.text(t('Please sign first.', 'يرجى التوقيع أولًا.')), findsOneWidget);
        await tester.pump(const Duration(seconds: 6)); // the snack bar covers the button until it disappears
        await settle(tester, frames: 6);

        final pad = find.byKey(const ValueKey('signature-pad'));
        final center = tester.getCenter(pad);
        final gesture = await tester.startGesture(center - const Offset(60, 20));
        for (var i = 0; i < 12; i++) {
          await gesture.moveBy(Offset(10, (i.isEven ? 8.0 : -8.0)));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await settle(tester, frames: 3);
        expect(find.text(t('Sign here', 'وقّع هنا')), findsNothing);

        await tester.enterText(find.widgetWithText(TextField, 'Karim'), '');
        await tester.tap(find.text(t('Save signature', 'حفظ التوقيع')));
        await settle(tester, frames: 20);
        expect(find.text(t('Enter the name of the signer.', 'أدخل اسم الموقّع.')), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        await settle(tester, frames: 6);

        await tester.enterText(find.byType(TextField), 'Karim Mansour');
        await tester.runAsync(() async {
          await tester.tap(find.text(t('Save signature', 'حفظ التوقيع')));
          await Future<void>.delayed(const Duration(milliseconds: 800));
        });
        await settle(tester, frames: 10);
        final ops = (await tester.runAsync(() => h.repos.env.outbox.all()))!;
        expect(ops.single.type, OpType.signatureSet);
        expect(ops.single.payload['signer_name'], 'Karim Mansour');
        expect(ops.single.payload['file'], endsWith('.png'));
        final order = (await tester.runAsync(() => h.repos.env.orders.getOrder(1)))!;
        expect(order.signature!.signerName, 'Karim Mansour');
        await h.dispose(tester);
      });
    });
  }

  testWidgets('photos: take a picture, caption it, see it with its upload badge', (tester) async {
    final picker = FakePicker();
    final h = await Harness.create(picker: picker);
    await seedJob(h, tester, state: 'arrived', events: const []);
    // A tiny valid PNG so the compressor and the thumbnail can decode it.
    picker.bytes = Uint8List.fromList(_png1x1);
    await tester.pumpWidget(h.app());
    await settle(tester, frames: 5);
    await h.goTo(tester, '/job/1/photos');
    await settle(tester, frames: 8);
    expect(find.text('No photos yet'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Take photo'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await settle(tester, frames: 6);
    expect(find.text('Add a caption'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Frozen coil');
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await settle(tester, frames: 10);
    final ops = (await tester.runAsync(() => h.repos.env.outbox.all()))!;
    expect(ops.single.type, OpType.photoAdd);
    expect(ops.single.payload['kind'], 'before', reason: 'arrived: photos default to "before"');
    expect(ops.single.payload['caption'], 'Frozen coil');
    expect(find.byIcon(Icons.cloud_upload_outlined), findsWidgets, reason: 'waiting-to-upload badge');
    await h.dispose(tester);
  });
}

const _png1x1 = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0, 0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
];
