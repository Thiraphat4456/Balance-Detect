import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:balance_detect/core/services/voice_guidance_service.dart';
import 'package:balance_detect/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Shows the "please turn your sound on" reminder over the current screen.
///
/// The screen behind is blurred and dimmed. Only the OK button (or the system
/// back gesture) closes it, so the reminder is not dismissed by a stray tap.
Future<void> showSoundReminderDialog(BuildContext context) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'ปิดหน้าต่างแจ้งเตือนเสียง',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, _, _) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
        child: ColoredBox(
          color: AppColors.ink.withValues(alpha: .62),
          child: const SafeArea(child: Center(child: _SoundReminderCard())),
        ),
      ),
      transitionBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );

class _SoundReminderCard extends StatefulWidget {
  const _SoundReminderCard();

  @override
  State<_SoundReminderCard> createState() => _SoundReminderCardState();
}

class _SoundReminderCardState extends State<_SoundReminderCard>
    with SingleTickerProviderStateMixin {
  static const _title = 'กรุณาเปิดเสียง\nขณะใช้งาน';
  static const _sample = 'นี่คือเสียงตัวอย่าง หากได้ยินชัดเจน กดตกลงได้เลย';
  static const _playingDuration = Duration(seconds: 3);

  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  VoiceGuidanceService? _voice;
  Timer? _playingTimer;
  bool _playing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wave
        ..stop()
        ..value = 0;
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _playingTimer?.cancel();
    _wave.dispose();
    unawaited(_voice?.dispose());
    super.dispose();
  }

  void _testSound() {
    final voice = _voice ??= VoiceGuidanceService();
    unawaited(voice.announce(_sample, force: true));
    _playingTimer?.cancel();
    setState(() => _playing = true);
    _playingTimer = Timer(_playingDuration, () {
      if (mounted) setState(() => _playing = false);
    });
  }

  /// Opacity of one wave arc: pulses 0.25 → 1 → 0.25 per cycle, shifted by
  /// [delay] (fraction of a cycle). Fully opaque when motion is reduced.
  double _waveOpacity(double delay) {
    if (!_wave.isAnimating) return 1;
    final t = (_wave.value - delay) % 1.0;
    final eased = (1 - math.cos(t * 2 * math.pi)) / 2;
    return .25 + .75 * eased;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: _title.replaceAll('\n', ''),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: .25),
                  offset: const Offset(0, 12),
                  blurRadius: 32,
                ),
              ],
            ),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ExcludeSemantics(
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: AnimatedBuilder(
                            animation: _wave,
                            builder: (context, _) => CustomPaint(
                              size: const Size.square(64),
                              painter: _SpeakerPainter(
                                wave1Opacity: _waveOpacity(0),
                                wave2Opacity: _waveOpacity(.25 / 1.6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 29,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const ExcludeSemantics(
                            child: CustomPaint(
                              size: Size.square(44),
                              painter: _PhoneVolumePainter(),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text.rich(
                              const TextSpan(
                                children: [
                                  TextSpan(text: 'กดปุ่ม '),
                                  TextSpan(
                                    text: 'เพิ่มเสียง',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' ที่ข้างโทรศัพท์ จนได้ยินชัด',
                                  ),
                                ],
                              ),
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 18,
                                height: 1.45,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: _testSound,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(200, 60),
                          backgroundColor: AppColors.primaryContainer
                              .withValues(alpha: .6),
                          foregroundColor: AppColors.primaryDark,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                          shape: const StadiumBorder(),
                          textStyle: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.volume_down_rounded, size: 26),
                        label: Semantics(
                          liveRegion: true,
                          child: Text(
                            _playing ? 'กำลังเล่นเสียง…' : 'ทดลองฟังเสียง',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 68),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        textStyle: textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('ตกลง'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Speaker with a filled cone and two sound-wave arcs, drawn on a 24×24 grid.
class _SpeakerPainter extends CustomPainter {
  const _SpeakerPainter({
    required this.wave1Opacity,
    required this.wave2Opacity,
  });

  final double wave1Opacity;
  final double wave2Opacity;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final cone = Path()
      ..moveTo(4, 9.5)
      ..lineTo(7.2, 9.5)
      ..lineTo(12, 5.5)
      ..lineTo(12, 18.5)
      ..lineTo(7.2, 14.5)
      ..lineTo(4, 14.5)
      ..close();
    canvas
      ..drawPath(cone, Paint()..color = AppColors.primaryDark)
      ..drawPath(cone, stroke);
    // Inner wave: arc from (15.5, 9) to (15.5, 15), radius 4.
    canvas.drawPath(
      Path()
        ..moveTo(15.5, 9)
        ..arcToPoint(const Offset(15.5, 15), radius: const Radius.circular(4)),
      Paint.from(stroke)
        ..color = AppColors.primaryDark.withValues(alpha: wave1Opacity),
    );
    // Outer wave: arc from (18.2, 6.5) to (18.2, 17.5), radius 7.6.
    canvas.drawPath(
      Path()
        ..moveTo(18.2, 6.5)
        ..arcToPoint(
          const Offset(18.2, 17.5),
          radius: const Radius.circular(7.6),
        ),
      Paint.from(stroke)
        ..color = AppColors.primaryDark.withValues(alpha: wave2Opacity),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpeakerPainter oldDelegate) =>
      oldDelegate.wave1Opacity != wave1Opacity ||
      oldDelegate.wave2Opacity != wave2Opacity;
}

/// Phone outline with its volume-up side button highlighted (24×24 grid).
class _PhoneVolumePainter extends CustomPainter {
  const _PhoneVolumePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(6, 2.5, 17, 21.5, const Radius.circular(2.5)),
        stroke,
      )
      ..drawLine(const Offset(10.5, 18.5), const Offset(12.5, 18.5), stroke)
      ..drawLine(
        const Offset(19.5, 6),
        const Offset(19.5, 10),
        Paint.from(stroke)..strokeWidth = 2.6,
      )
      ..drawLine(
        const Offset(19.5, 11.5),
        const Offset(19.5, 14),
        Paint.from(stroke)
          ..strokeWidth = 2.6
          ..color = AppColors.primaryDark.withValues(alpha: .45),
      );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PhoneVolumePainter oldDelegate) => false;
}
