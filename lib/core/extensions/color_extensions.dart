import 'dart:ui';

extension ColorExtensions on Color {
  int toArgbInt() => toARGB32();

  String toHexString({bool includeAlpha = false}) {
    final argb = toARGB32();
    if (includeAlpha) {
      return '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
    }
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  Color darken([double amount = 0.12]) {
    final rVal = (r - amount).clamp(0.0, 1.0);
    final gVal = (g - amount).clamp(0.0, 1.0);
    final bVal = (b - amount).clamp(0.0, 1.0);
    return Color.from(alpha: a, red: rVal, green: gVal, blue: bVal);
  }

  Color lighten([double amount = 0.12]) {
    final rVal = (r + amount).clamp(0.0, 1.0);
    final gVal = (g + amount).clamp(0.0, 1.0);
    final bVal = (b + amount).clamp(0.0, 1.0);
    return Color.from(alpha: a, red: rVal, green: gVal, blue: bVal);
  }

  bool get isDark {
    return computeLuminance() < 0.4;
  }
}

Color colorFromArgb(int value) => Color(value);
