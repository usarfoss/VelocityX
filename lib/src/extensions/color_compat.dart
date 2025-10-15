import 'dart:ui';

/// Compatibility extensions for older Flutter/Dart SDKs that don't provide
/// Color.r/g/b/a and Color.withValues.
extension VxColorCompatExtension on Color {
  /// Red channel as 0-255 double
  double get r => red.toDouble();

  /// Green channel as 0-255 double
  double get g => green.toDouble();

  /// Blue channel as 0-255 double
  double get b => blue.toDouble();

  /// Alpha channel as 0-255 double
  double get a => alpha.toDouble();

  /// Returns a color with selectively overridden channel values.
  /// For compatibility, values may be provided as 0..1 (fraction) or 0..255.
  Color withValues({double? alpha, double? red, double? green, double? blue}) {
    int to255(double v) {
      final double scaled = v <= 1.0 && v >= 0.0 ? v * 255.0 : v;
      final int rounded = scaled.round();
      return rounded.clamp(0, 255);
    }

    final int aNew = alpha != null ? to255(alpha) : this.alpha;
    final int rNew = red != null ? to255(red) : this.red;
    final int gNew = green != null ? to255(green) : this.green;
    final int bNew = blue != null ? to255(blue) : this.blue;
    return Color.fromARGB(aNew, rNew, gNew, bNew);
  }
}


