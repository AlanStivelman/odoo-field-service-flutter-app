import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/materials/screens/scanner_screen.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/sync/models/outbox_op.dart';
import 'package:taqnix_fsm_app/features/sync/models/sync_models.dart';

import 'helpers/test_env.dart';
import 'helpers/widget_harness.dart';

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<Harness> _start(WidgetTester tester, String lang, {Map<String, dynamic>? features, double filterStock = 3}) async {
  final h = await Harness.create(language: lang, config: sampleConfig(features: features));
  final env = h.repos.env;
  await tester.runAsync(() async {
    await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'in_progress', extra: {
      'name': 'FS/2026/00001',
      'customer': {'id': 1, 'name': 'Creek Side Cafe'},
    }));
    await env.catalog.applyDelta(CatalogDelta(products: [
      {'id': 4, 'name': 'HVAC air filter 20x25', 'default_code': 'HV-FLT', 'barcode': '6291003000011', 'price': 12.5, 'uom': 'Units', 'van_qty': filterStock},
      {'id': 5, 'name': 'Run capacitor 35 uF', 'default_code': 'HV-CAP', 'barcode': '6291003000028', 'price': 24.0, 'uom': 'Units', 'van_qty': 5.0},
    ]));
  });
  return h;
}

void main() {
  for (final lang in ['en', 'ar']) {
    final ar = lang == 'ar';
    String t(String en, String arabic) => ar ? arabic : en;

    group('materials ($lang)', () {
      testWidgets('search, add, change quantity, warn when the van runs out, remove', (tester) async {
        final h = await _start(tester, lang, filterStock: 2);
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1/materials/add');
        await settle(tester);
        expect(find.text('HVAC air filter 20x25'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'capac');
        await settle(tester);
        expect(find.text('HVAC air filter 20x25'), findsNothing);
        expect(find.text('Run capacitor 35 uF'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'filter');
        await settle(tester);
        await tester.tap(find.text('HVAC air filter 20x25'));
        await settle(tester);

        await h.goTo(tester, '/job/1/materials');
        await settle(tester);
        expect(find.text('HVAC air filter 20x25'), findsOneWidget);
        expect(find.textContaining(t('In van: 2', 'في السيارة: 2')), findsOneWidget);
        // 2 in the van: quantity 3 would go negative, which this server allows but warns about.
        await tester.tap(find.byIcon(Icons.add).first);
        await settle(tester);
        await tester.tap(find.byIcon(Icons.add).first);
        await settle(tester);
        expect(find.textContaining(t('Van stock would go negative', 'سيصبح مخزون السيارة سالبًا')), findsOneWidget);
        final ops = await h.repos.env.outbox.all();
        expect(ops.every((o) => o.type == OpType.materialSet), isTrue);
        expect(ops.last.payload['qty'], 3);
        expect(ops.last.payload.containsKey('unit_price'), isFalse, reason: 'prices are not editable on this server');
        // billable switch
        await tester.tap(find.byType(Switch).first);
        await settle(tester);
        expect((await h.repos.env.outbox.all()).last.payload['billable'], isFalse);
        // remove
        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await settle(tester);
        expect(find.text('HVAC air filter 20x25'), findsNothing);
        expect((await h.repos.env.outbox.all()).last.payload['deleted'], isTrue);
        await h.dispose(tester);
      });

      testWidgets('negative van stock is blocked when the server forbids it', (tester) async {
        final h = await _start(tester, lang, features: {'allow_negative_van_stock': false}, filterStock: 1);
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1/materials/add');
        await settle(tester);
        await tester.tap(find.text('HVAC air filter 20x25'));
        await settle(tester, frames: 15);
        await tester.tap(find.text('HVAC air filter 20x25'));
        await settle(tester, frames: 5);
        expect(find.textContaining(t('Not enough in the van', 'لا يكفي المخزون في السيارة')), findsOneWidget);
        final ops = await h.repos.env.outbox.all();
        expect(ops.length, 1, reason: 'the second add was refused');
        expect(ops.single.payload['qty'], 1);
        await h.dispose(tester);
      });

      testWidgets('prices are hidden when the server says so', (tester) async {
        final h = await _start(tester, lang, features: {'show_prices': false});
        await h.repos.env.orders.setMaterial(1, const OrderMaterial(uuid: 'm', productId: 4, name: 'HVAC air filter 20x25', qty: 2, unitPrice: 12.5));
        await tester.pumpWidget(h.app());
        await settle(tester, frames: 5);
        await h.goTo(tester, '/job/1/materials');
        await settle(tester);
        expect(find.textContaining('\$'), findsNothing);
        await h.dispose(tester);
      });

      testWidgets('scanner: a known barcode adds the part; manual entry works without a camera', (tester) async {
        final h = await _start(tester, lang);
        await tester.pumpWidget(h.appWith(const ScannerScreen(orderId: 1, enableCamera: false)));
        await settle(tester, frames: 5);
        expect(find.text(t('The camera is not available. Type the code below or search the catalog.', 'الكاميرا غير متاحة. اكتب الرمز أدناه أو ابحث في الكتالوج.')), findsWidgets);
        await tester.enterText(find.byType(TextField), '6291003000028');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settle(tester, frames: 15);
        expect(find.textContaining('Run capacitor 35 uF'), findsWidgets);
        // Unknown code while offline.
        await tester.enterText(find.byType(TextField), '0000000000000');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settle(tester, frames: 15);
        expect(find.textContaining('0000000000000'), findsWidgets);
        final ops = await h.repos.env.outbox.all();
        expect(ops.length, 1);
        expect(ops.single.payload['barcode'], '6291003000028');
        await h.dispose(tester);
      });
    });
  }
}

