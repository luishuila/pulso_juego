import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Vibración: HapticFeedback nativo + patrones con `vibration`. Desactivable.
class Haptics {
  bool enabled = true;

  void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (enabled) HapticFeedback.heavyImpact();
  }

  void fail() => _pattern(const [0, 80, 40, 120]);

  void celebration() => _pattern(const [0, 40, 60, 40, 60, 40, 60, 160]);

  void _pattern(List<int> p) {
    if (!enabled) return;
    Vibration.vibrate(pattern: p).catchError((_) => HapticFeedback.heavyImpact());
  }
}
