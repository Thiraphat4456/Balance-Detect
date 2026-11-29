import 'dart:ui' show PathMetric;

import 'package:balance_detect/core/theme/app_theme.dart';
import 'package:balance_detect/features/pose/presentation/camera_assessment/camera_colors.dart';
import 'package:flutter/material.dart';

/// Progress state of one of the set-up steps shown as squares in the header.
enum CameraStepState { done, current, future }

/// Colour tone of the header band.
enum CameraUserTone { pending, passed, paused }

/// What the large square next to the headline shows.
enum CameraStepBoxContent { none, check, count, reach, paused }

/// Step-by-step camera screen for the user (non-developer) view: a coloured
/// header with progress squares and one big instruction, the live camera with
/// a guide frame, and a single pause/resume button for the helper.
class CameraUserStepLayout extends StatelessWidget {
  const CameraUserStepLayout({
    required this.steps,
    required this.tone,
    required this.boxContent,
    required this.headline,
    required this.stepKey,
    required this.preview,
    required this.previewAspectRatio,
    required this.voiceEnabled,
    required this.onToggleVoice,
    super.key,
    this.count,
    this.semanticsLabel,
    this.guideComplete = false,
    this.onBack,
    this.paused = false,
    this.onTogglePause,
  });

  final List<CameraStepState> steps;
  final CameraUserTone tone;
  final CameraStepBoxContent boxContent;
  final int? count;
  final String headline;

  /// Changes whenever a new step is shown so the pop-in animation replays.
  final String stepKey;
  final String? semanticsLabel;
  final bool guideComplete;

  final Widget preview;
  final double previewAspectRatio;

  final bool voiceEnabled;
  final VoidCallback onToggleVoice;
  final VoidCallback? onBack;

  final bool paused;

  /// Null hides the pause button (e.g. while the reach is being measured).
  final VoidCallback? onTogglePause;

  Color get _bandColor => switch (tone) {
    CameraUserTone.pending => CameraUserColors.pendingBg,
    CameraUserTone.passed => CameraUserColors.passedBg,
    CameraUserTone.paused => CameraUserColors.pausedBg,
  };

  Color get _inkColor => switch (tone) {
    CameraUserTone.pending => CameraUserColors.pendingInk,
    CameraUserTone.passed => CameraUserColors.passedInk,
    CameraUserTone.paused => CameraUserColors.pausedInk,
  };

  @override
  Widget build(BuildContext context) {
    final doneCount = steps.where((s) => s == CameraStepState.done).length;
    return Scaffold(
      backgroundColor: _bandColor,
      body: SafeArea(
        bottom: false,
        child: ColoredBox(
          color: CameraUserColors.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: _bandColor,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _BackButton(
                          onPressed:
                              onBack ?? () => Navigator.of(context).maybePop(),
                        ),
                        Expanded(
                          child: Semantics(
                            label:
                                'ผ่านแล้ว $doneCount จาก ${steps.length} ขั้น',
                            excludeSemantics: true,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < steps.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  _StepSquare(state: steps[i]),
                                ],
                              ],
                            ),
                          ),
                        ),
                        _VoiceButton(
                          enabled: voiceEnabled,
                          onPressed: onToggleVoice,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      liveRegion: true,
                      label: semanticsLabel ?? headline,
                      excludeSemantics: true,
                      child: _AnimatedStep(
                        stepKey: stepKey,
                        child: _StepRow(
                          tone: tone,
                          boxContent: boxContent,
                          count: count,
                          headline: headline,
                          ink: _inkColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildCamera()),
              if (onTogglePause != null)
                Container(
                  color: CameraUserColors.screen,
                  padding: EdgeInsets.fromLTRB(
                    12,
                    10,
                    12,
                    14 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: _PauseButton(
                    paused: paused,
                    onPressed: onTogglePause!,
                  ),
                )
              else
                SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCamera() => ColoredBox(
    color: CameraUserColors.camera,
    child: Center(
      child: AspectRatio(
        aspectRatio: previewAspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            preview,
            // Frame sits left of centre so the right side stays free for the
            // forward reach (user always faces the same way). Width is sized
            // just wider than a side-on body (~20–25% of preview width).
            Align(
              alignment: const Alignment(-0.6, 0),
              child: FractionallySizedBox(
                widthFactor: 0.32,
                heightFactor: 0.87,
                child: CustomPaint(
                  painter: _GuideFramePainter(complete: guideComplete),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _ShadowedButton(
    child: TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.chevron_left_rounded, size: 30),
      label: const Text('กลับ'),
      style: TextButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: CameraUserColors.tealInk,
        minimumSize: const Size(112, 56),
        padding: const EdgeInsets.fromLTRB(8, 0, 18, 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CameraUserColors.teal, width: 2),
        ),
        textStyle: const TextStyle(
          fontFamily: AppFonts.button,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final fg = enabled ? CameraUserColors.teal : CameraUserColors.voiceOff;
    return Semantics(
      button: true,
      label: enabled
          ? 'เสียงคำแนะนำ เปิด แตะเพื่อปิด'
          : 'เสียงคำแนะนำ ปิด แตะเพื่อเปิด',
      excludeSemantics: true,
      child: _ShadowedButton(
        child: TextButton.icon(
          onPressed: onPressed,
          icon: Icon(
            enabled ? Icons.volume_up_outlined : Icons.volume_off_outlined,
            size: 28,
          ),
          label: Text(enabled ? 'เปิด' : 'ปิด'),
          style: TextButton.styleFrom(
            backgroundColor: enabled
                ? CameraUserColors.voiceOnBg
                : CameraUserColors.voiceOffBg,
            foregroundColor: fg,
            minimumSize: const Size(112, 56),
            padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: fg, width: 2),
            ),
            textStyle: const TextStyle(
              fontFamily: AppFonts.button,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShadowedButton extends StatelessWidget {
  const _ShadowedButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2E000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

class _StepSquare extends StatelessWidget {
  const _StepSquare({required this.state});

  final CameraStepState state;

  @override
  Widget build(BuildContext context) {
    final (border, fill) = switch (state) {
      CameraStepState.done => (CameraUserColors.green, CameraUserColors.green),
      CameraStepState.current => (CameraUserColors.orange, Colors.white),
      CameraStepState.future => (
        CameraUserColors.futureStep,
        Colors.transparent,
      ),
    };
    return Container(
      key: ValueKey('step-square-${state.name}'),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 3),
      ),
    );
  }
}

class _AnimatedStep extends StatelessWidget {
  const _AnimatedStep({required this.stepKey, required this.child});

  final String stepKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => current ?? const SizedBox.shrink(),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.1),
            end: Offset.zero,
          ).animate(animation),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
            child: child,
          ),
        ),
      ),
      child: KeyedSubtree(key: ValueKey(stepKey), child: child),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.tone,
    required this.boxContent,
    required this.count,
    required this.headline,
    required this.ink,
  });

  final CameraUserTone tone;
  final CameraStepBoxContent boxContent;
  final int? count;
  final String headline;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final boxBorder = switch (tone) {
      CameraUserTone.pending => CameraUserColors.orange,
      CameraUserTone.passed => CameraUserColors.green,
      CameraUserTone.paused => CameraUserColors.pausedInk,
    };
    final filled =
        tone == CameraUserTone.passed &&
        boxContent != CameraStepBoxContent.reach;
    final Widget? content = switch (boxContent) {
      CameraStepBoxContent.none => null,
      CameraStepBoxContent.check => const Icon(
        Icons.check_rounded,
        color: Colors.white,
        size: 64,
      ),
      CameraStepBoxContent.count => Text(
        '${count ?? ''}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 56,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      CameraStepBoxContent.reach => const Icon(
        Icons.arrow_forward_rounded,
        color: CameraUserColors.green,
        size: 60,
      ),
      CameraStepBoxContent.paused => const Icon(
        Icons.pause_rounded,
        color: CameraUserColors.pausedInk,
        size: 56,
      ),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 132),
      child: Row(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: filled ? CameraUserColors.green : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: boxBorder, width: 7),
            ),
            alignment: Alignment.center,
            child: content,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              headline,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ink,
                fontSize: 40,
                fontWeight: FontWeight.w700,
                height: 1.12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({required this.paused, required this.onPressed});

  final bool paused;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final bg = paused ? CameraUserColors.teal : Colors.white;
    final fg = paused ? Colors.white : CameraUserColors.pauseInk;
    return Semantics(
      toggled: paused,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(
          paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          size: 30,
        ),
        label: Text(paused ? 'ทำต่อ' : 'หยุดชั่วคราว'),
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          minimumSize: const Size.fromHeight(64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: bg, width: 2),
          ),
          textStyle: const TextStyle(
            fontFamily: AppFonts.button,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Rounded guide frame: orange dashed while setting up, solid green when every
/// check has passed.
class _GuideFramePainter extends CustomPainter {
  const _GuideFramePainter({required this.complete});

  final bool complete;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = complete ? 10.0 : 6.0;
    final paint = Paint()
      ..color = complete
          ? CameraUserColors.guideComplete
          : CameraUserColors.guidePending
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(30)));
    if (complete) {
      canvas.drawPath(path, paint);
      return;
    }
    const dash = 18.0;
    const gap = 12.0;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_GuideFramePainter oldDelegate) =>
      oldDelegate.complete != complete;
}
