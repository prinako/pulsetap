import 'package:pulsetap/models/click_script.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClickScript Phase 1-3 serialization', () {
    test('round-trips tap, swipe, pinch, colorMatch, imageMatch and branching',
        () {
      const original = ClickScript(
        id: 'script-1',
        name: 'Smart Farm Loop',
        folder: 'Games',
        overlayBarX: 48,
        overlayBarY: 320,
        mode: ScriptMode.multi,
        steps: [
          ClickStep(
            id: 's1',
            type: StepType.tap,
            x: 320,
            y: 640,
            delayAfterMs: 250,
            durationMs: 40,
            randomRadiusPx: 8,
            repeatCount: 2,
          ),
          ClickStep(
            id: 's2',
            type: StepType.swipe,
            x: 400,
            y: 900,
            endX: 400,
            endY: 300,
            delayAfterMs: 500,
            durationMs: 320,
          ),
          ClickStep(
            id: 's3',
            type: StepType.pinch,
            x: 300,
            y: 600,
            endX: 700,
            endY: 600,
            durationMs: 350,
          ),
          ClickStep(
            id: 's4',
            type: StepType.colorMatch,
            x: 500,
            y: 500,
            targetColorArgb: 0xFF38BDF8,
            colorTolerance: 18,
            timeoutMs: 4000,
            onMatchStepIndex: 0,
            onMissAction: MissAction.jump,
            onMissStepIndex: 4,
          ),
          ClickStep(
            id: 's5',
            type: StepType.imageMatch,
            templateImagePath: '/data/local/tmp/btn.png',
            matchThreshold: 0.9,
            timeoutMs: 6000,
            onMissAction: MissAction.stop,
          ),
        ],
        stopCondition: StopCondition(mode: StopMode.cycles, maxCycles: 25),
        markerSizeDp: 48,
        markerOpacity: 0.75,
        updatedAtMs: 1700000000000,
      );

      final decoded = ClickScript.fromJsonString(original.toPrettyJsonString());

      expect(decoded.id, original.id);
      expect(decoded.folder, 'Games');
      expect(decoded.overlayBarX, 48);
      expect(decoded.overlayBarY, 320);
      expect(decoded.requiresVision, isTrue);
      expect(decoded.steps.length, 5);
      expect(decoded.steps[2].type, StepType.pinch);
      expect(decoded.steps[3].type, StepType.colorMatch);
      expect(decoded.steps[3].targetColorArgb, 0xFF38BDF8);
      expect(decoded.steps[3].onMatchStepIndex, 0);
      expect(decoded.steps[3].onMissAction, MissAction.jump);
      expect(decoded.steps[3].onMissStepIndex, 4);
      expect(decoded.steps[4].type, StepType.imageMatch);
      expect(decoded.steps[4].templateImagePath, '/data/local/tmp/btn.png');
      expect(decoded.steps[4].matchThreshold, 0.9);
      expect(decoded.steps[4].onMissAction, MissAction.stop);
    });

    test('clamps invalid timing, threshold, and marker values safely', () {
      final decoded = ClickScript.fromJson({
        'id': 's',
        'name': 'Bad',
        'steps': [
          {
            'id': '1',
            'type': 'unknown_future_type',
            'delayAfterMs': -100,
            'durationMs': 0,
            'repeatCount': 0,
            'colorTolerance': 999,
            'matchThreshold': 5.0,
            'timeoutMs': 10,
          },
        ],
        'markerSizeDp': 10,
        'markerOpacity': 5.0,
      });

      expect(decoded.steps.first.type, StepType.tap);
      expect(decoded.steps.first.delayAfterMs, 10);
      expect(decoded.steps.first.durationMs, 1);
      expect(decoded.steps.first.repeatCount, 1);
      expect(decoded.steps.first.colorTolerance, 255);
      expect(decoded.steps.first.matchThreshold, 0.99);
      expect(decoded.steps.first.timeoutMs, 200);
      expect(decoded.markerSizeDp, 28);
      expect(decoded.markerOpacity, 1.0);
    });

    test('NotificationRule and ScheduledTask round-trip JSON', () {
      const rule = NotificationRule(
        id: 'r1',
        name: 'Auto Accept',
        packageFilter: 'com.example.game',
        titleContains: 'Ready',
        textContains: 'Match',
        scriptId: 'script-1',
        cooldownMs: 3000,
      );
      final rDecoded = NotificationRule.fromJson(rule.toJson());
      expect(rDecoded.packageFilter, 'com.example.game');
      expect(rDecoded.cooldownMs, 3000);

      const sched = ScheduledTask(
        id: 'sch1',
        name: 'Daily Reset',
        scriptId: 'script-1',
        hour: 8,
        minute: 5,
        daysMask: 127,
        autoStart: true,
      );
      final sDecoded = ScheduledTask.fromJson(sched.toJson());
      expect(sDecoded.formattedTime, '08:05');
      expect(sDecoded.daysMask, 127);
      expect(sDecoded.autoStart, isTrue);
    });
  });
}
