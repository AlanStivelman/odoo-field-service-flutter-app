import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/orders/domain/state_machine.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/orders/models/order_state.dart';
import 'package:taqnix_fsm_app/features/session/models/remote_config.dart';

Order _order({List<OrderPhoto> photos = const [], SignatureInfo? signature, List<ChecklistItem> checklist = const [], RequiredFlags required = const RequiredFlags()}) =>
    Order(id: 1, state: OrderState.inProgress, photos: photos, signature: signature, checklist: checklist, required: required);

void main() {
  group('transitions (API.md section 3)', () {
    test('the happy path is allowed', () {
      expect(OrderStateMachine.canTransition(OrderState.assigned, OrderState.enRoute), isTrue);
      expect(OrderStateMachine.canTransition(OrderState.enRoute, OrderState.arrived), isTrue);
      expect(OrderStateMachine.canTransition(OrderState.arrived, OrderState.inProgress), isTrue);
      expect(OrderStateMachine.canTransition(OrderState.inProgress, OrderState.completed), isTrue);
    });

    test('en_route may start work directly, pause and resume work', () {
      expect(OrderStateMachine.canTransition(OrderState.enRoute, OrderState.inProgress), isTrue);
      expect(OrderStateMachine.canTransition(OrderState.inProgress, OrderState.onHold), isTrue);
      expect(OrderStateMachine.canTransition(OrderState.onHold, OrderState.inProgress), isTrue);
    });

    test('invalid jumps are refused', () {
      expect(OrderStateMachine.canTransition(OrderState.assigned, OrderState.inProgress), isFalse);
      expect(OrderStateMachine.canTransition(OrderState.assigned, OrderState.completed), isFalse);
      expect(OrderStateMachine.canTransition(OrderState.arrived, OrderState.completed), isFalse);
      expect(OrderStateMachine.canTransition(OrderState.onHold, OrderState.completed), isFalse);
      expect(OrderStateMachine.canTransition(OrderState.completed, OrderState.inProgress), isFalse);
      expect(OrderStateMachine.canTransition(OrderState.cancelled, OrderState.assigned), isFalse);
    });

    test('technicians cannot cancel or assign', () {
      for (final from in OrderState.values) {
        expect(OrderStateMachine.canTransition(from, OrderState.cancelled, allowRelease: true), isFalse);
      }
      expect(OrderStateMachine.canTransition(OrderState.draft, OrderState.assigned, allowRelease: true), isFalse);
    });

    test('releasing a job needs the server setting', () {
      expect(OrderStateMachine.canTransition(OrderState.inProgress, OrderState.assigned), isFalse);
      expect(OrderStateMachine.canTransition(OrderState.inProgress, OrderState.assigned, allowRelease: true), isTrue);
      expect(OrderStateMachine.canTransition(OrderState.completed, OrderState.assigned, allowRelease: true), isFalse);
    });

    test('one-tap button per state', () {
      expect(OrderStateMachine.primaryAction(OrderState.assigned), JobAction.startTravel);
      expect(OrderStateMachine.primaryAction(OrderState.enRoute), JobAction.arrive);
      expect(OrderStateMachine.primaryAction(OrderState.arrived), JobAction.startWork);
      expect(OrderStateMachine.primaryAction(OrderState.inProgress), JobAction.complete);
      expect(OrderStateMachine.primaryAction(OrderState.onHold), JobAction.resume);
      expect(OrderStateMachine.primaryAction(OrderState.completed), isNull);
    });

    test('actions offered per state', () {
      expect(OrderStateMachine.actions(OrderState.inProgress), [JobAction.complete, JobAction.pause]);
      expect(OrderStateMachine.actions(OrderState.enRoute), [JobAction.arrive, JobAction.startWork]);
      expect(OrderStateMachine.actions(OrderState.inProgress, allowRelease: true), [JobAction.complete, JobAction.pause, JobAction.release]);
      expect(OrderStateMachine.actions(OrderState.assigned, allowDecline: true), [JobAction.startTravel, JobAction.release]);
      expect(OrderStateMachine.actions(OrderState.assigned), [JobAction.startTravel]);
      expect(OrderStateMachine.actions(OrderState.completed), isEmpty);
    });

    test('every offered action leads to an allowed transition', () {
      for (final s in OrderState.values) {
        for (final a in OrderStateMachine.actions(s, allowRelease: true, allowDecline: true)) {
          // decline of an assigned job is its own operation, not a transition
          if (s == OrderState.assigned && a == JobAction.release) continue;
          expect(OrderStateMachine.canTransition(s, OrderStateMachine.targetOf(a), allowRelease: true), isTrue, reason: '$s -> $a');
        }
      }
    });

    test('replay applies pending transitions in order and skips invalid ones', () {
      expect(OrderStateMachine.replay(OrderState.assigned, [OrderState.enRoute, OrderState.arrived, OrderState.inProgress]), OrderState.inProgress);
      expect(OrderStateMachine.replay(OrderState.assigned, [OrderState.inProgress, OrderState.enRoute]), OrderState.enRoute);
      expect(OrderStateMachine.replay(OrderState.completed, [OrderState.inProgress]), OrderState.completed);
    });
  });

  group('requirements before completing', () {
    test('nothing required: nothing missing', () {
      expect(OrderStateMachine.missingForCompletion(_order()), isEmpty);
    });

    test('signature required by the order or by the feature flag', () {
      expect(OrderStateMachine.missingForCompletion(_order(required: const RequiredFlags(signature: true))), [Requirement.signature]);
      expect(OrderStateMachine.missingForCompletion(_order(), features: const FeaturesConfig(signatureRequired: true)), [Requirement.signature]);
      expect(
        OrderStateMachine.missingForCompletion(_order(signature: const SignatureInfo(signerName: 'A'), required: const RequiredFlags(signature: true))),
        isEmpty,
      );
    });

    test('photos before and after are checked by kind', () {
      const before = OrderPhoto(uuid: 'a', kind: 'before');
      const after = OrderPhoto(uuid: 'b', kind: 'after');
      const req = RequiredFlags(photosBefore: true, photosAfter: true);
      expect(OrderStateMachine.missingForCompletion(_order(required: req)), [Requirement.photosBefore, Requirement.photosAfter]);
      expect(OrderStateMachine.missingForCompletion(_order(required: req, photos: [before])), [Requirement.photosAfter]);
      expect(OrderStateMachine.missingForCompletion(_order(required: req, photos: [before, after])), isEmpty);
    });

    test('checklist: required items, or every item when none is marked', () {
      const req = RequiredFlags(checklist: true);
      final items = [
        const ChecklistItem(id: 1, name: 'a', required: true, done: true),
        const ChecklistItem(id: 2, name: 'b', required: false, done: false),
        const ChecklistItem(id: 3, name: 'c', required: true, done: false),
      ];
      expect(OrderStateMachine.missingForCompletion(_order(required: req, checklist: items)), [Requirement.checklist]);
      expect(OrderStateMachine.missingForCompletion(_order(required: req, checklist: [items[0], items[1]])), isEmpty);
      expect(OrderStateMachine.missingForCompletion(_order(required: req, checklist: [const ChecklistItem(id: 9, name: 'x', done: false)])), [Requirement.checklist]);
      // The flag off: unticked items do not block.
      expect(OrderStateMachine.missingForCompletion(_order(checklist: items)), isEmpty);
    });
  });
}
