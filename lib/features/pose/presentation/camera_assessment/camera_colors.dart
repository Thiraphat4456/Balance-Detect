import 'package:flutter/material.dart';

/// Palette for the full-screen camera assessment layout.
abstract final class CameraColors {
  static const headerBackground = Color(0xFFFFE79A);
  static const headerPill = Color(0xFFFFF7DA);
  static const headerInk = Color(0xFF3A2606);
  static const guidanceIconBackground = Color(0xFF3D1F0A);

  static const cameraBackground = Color(0xFF2B3534);
  static const bottomBackground = Color(0xFF141A19);
  static const chipBackground = Color(0xFF2E2A1C);
  static const chipPending = Color(0xFFFFCB1F);
  static const chipPassed = Color(0xFF3CC46E);
  static const chipLabel = Colors.white;
  static const chipMetric = Color(0xFFD8CFA8);
  static const caption = Color(0xFFE7EDEC);

  static const devBar = Color(0xFF3A1F70);
  static const devPanel = Color(0xFF211B33);
  static const devKey = Color(0xFFC9BEF0);
  static const devValue = Colors.white;
  static const devAccent = Color(0xFFBBA8FF);
  static const devBad = Color(0xFFFF8A80);
  static const devGood = Color(0xFF69E39A);
  static const fpsBadge = Color(0xFF8B2020);
}

/// Palette for the step-by-step user-view camera screen.
abstract final class CameraUserColors {
  static const screen = Color(0xFF111816);
  static const camera = Color(0xFF2A3633);

  static const pendingBg = Color(0xFFFDE68A);
  static const pendingInk = Color(0xFF422006);
  static const passedBg = Color(0xFFBBF7D0);
  static const passedInk = Color(0xFF14532D);
  static const pausedBg = Color(0xFFE2E8F0);
  static const pausedInk = Color(0xFF1E293B);

  static const orange = Color(0xFFC2410C);
  static const green = Color(0xFF15803D);
  static const futureStep = Color(0xFF6B6146);

  static const guidePending = Color(0xFFFB923C);
  static const guideComplete = Color(0xFF4ADE80);

  static const teal = Color(0xFF0E5A53);
  static const tealInk = Color(0xFF0A4A44);
  static const voiceOnBg = Color(0xFFE4F0ED);
  static const voiceOffBg = Color(0xFFFEF3F2);
  static const voiceOff = Color(0xFFB42318);
  static const pauseInk = Color(0xFF13302D);
}
