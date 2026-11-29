import 'package:balance_detect/features/pose/presentation/camera_assessment/camera_user_step_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildLayout({
    CameraUserTone tone = CameraUserTone.pending,
    CameraStepBoxContent box = CameraStepBoxContent.none,
    String headline = 'ถอยหลังให้เห็นทั้งตัว',
    int? count,
    bool voiceEnabled = true,
    bool paused = false,
    VoidCallback? onToggleVoice,
    VoidCallback? onTogglePause,
    bool hidePause = false,
  }) => MaterialApp(
    home: CameraUserStepLayout(
      steps: const [
        CameraStepState.done,
        CameraStepState.current,
        CameraStepState.future,
        CameraStepState.future,
      ],
      tone: tone,
      boxContent: box,
      count: count,
      headline: headline,
      stepKey: headline,
      preview: const ColoredBox(color: Colors.black),
      previewAspectRatio: 3 / 4,
      voiceEnabled: voiceEnabled,
      onToggleVoice: onToggleVoice ?? () {},
      paused: paused,
      onTogglePause: hidePause ? null : (onTogglePause ?? () {}),
    ),
  );

  testWidgets('shows back, progress squares, voice, headline and pause', (
    tester,
  ) async {
    await tester.pumpWidget(buildLayout());
    await tester.pumpAndSettle();

    expect(find.text('กลับ'), findsOneWidget);
    expect(find.text('เปิด'), findsOneWidget);
    expect(find.text('ถอยหลังให้เห็นทั้งตัว'), findsOneWidget);
    expect(find.text('หยุดชั่วคราว'), findsOneWidget);
    expect(find.byKey(const ValueKey('step-square-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('step-square-current')), findsOneWidget);
    expect(find.byKey(const ValueKey('step-square-future')), findsNWidgets(2));
  });

  testWidgets('voice and pause buttons call their callbacks', (tester) async {
    var voice = 0;
    var pause = 0;
    await tester.pumpWidget(
      buildLayout(onToggleVoice: () => voice++, onTogglePause: () => pause++),
    );
    await tester.tap(find.text('เปิด'));
    await tester.tap(find.text('หยุดชั่วคราว'));
    expect(voice, 1);
    expect(pause, 1);
  });

  testWidgets('voice off shows ปิด', (tester) async {
    await tester.pumpWidget(buildLayout(voiceEnabled: false));
    expect(find.text('ปิด'), findsOneWidget);
  });

  testWidgets('paused state shows resume button and pause headline', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildLayout(
        tone: CameraUserTone.paused,
        box: CameraStepBoxContent.paused,
        headline: 'หยุดไว้ก่อน',
        paused: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('หยุดไว้ก่อน'), findsOneWidget);
    expect(find.text('ทำต่อ'), findsOneWidget);
    expect(find.text('หยุดชั่วคราว'), findsNothing);
  });

  testWidgets('countdown shows the number in the step box', (tester) async {
    await tester.pumpWidget(
      buildLayout(
        tone: CameraUserTone.passed,
        box: CameraStepBoxContent.count,
        count: 3,
        headline: 'เริ่มวัดใน',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('เริ่มวัดใน'), findsOneWidget);
  });

  testWidgets('pause button is hidden while measuring', (tester) async {
    await tester.pumpWidget(
      buildLayout(
        tone: CameraUserTone.passed,
        box: CameraStepBoxContent.reach,
        headline: 'เอื้อมไปข้างหน้า',
        hidePause: true,
      ),
    );
    expect(find.text('หยุดชั่วคราว'), findsNothing);
    expect(find.text('ทำต่อ'), findsNothing);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
  });
}
