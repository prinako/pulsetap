import 'package:pulsetap/models/click_script.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClickScript serialization', () {
    test('round-trips tap and swipe steps with stop condition', () {
      const original = ClickScript(
        id: 'script-1',
        name: 'Farm Loop',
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
        ],
        stopCondition: StopCondition(mode: StopMode.cycles, maxCycles: 25),
        markerSizeDp: 48,
        markerOpacity: 0.75,
        updatedAtMs: 1700000000000,
      );

      final decoded = ClickScript.fromJsonString(original.toJsonString());

      expect(decoded.id, original.id);
      expect(decoded.name, original.name);
      expect(decoded.mode, ScriptMode.multi);
      expect(decoded.steps.length, 2);
      expect(decoded.steps[0].type, StepType.tap);
      expect(decoded.steps[0].randomRadiusPx, 8);
      expect(decoded.steps[0].repeatCount, 2);
      expect(decoded.steps[1].type, StepType.swipe);
      expect(decoded.steps[1].endY, 300);
      expect(decoded.stopCondition.mode, StopMode.cycles);
      expect(decoded.stopCondition.maxCycles, 25);
      expect(decoded.markerSizeDp, 48);
      expect(decoded.markerOpacity, 0.75);
    });

    test('clamps invalid timing and marker values safely', () {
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
          },
        ],
        'markerSizeDp': 10,
        'markerOpacity': 5.0,
      });

      expect(decoded.steps.first.type, StepType.tap);
      expect(decoded.steps.first.delayAfterMs, 10);
      expect(decoded.steps.first.durationMs, 1);
      expect(decoded.steps.first.repeatCount, 1);
      expect(decoded.markerSizeDp, 28);
      expect(decoded.markerOpacity, 1.0);
    });
  });
}
