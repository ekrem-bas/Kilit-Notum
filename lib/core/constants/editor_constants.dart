/// Not editörü ve widget ayarları için sayısal sınır ve süre sabitleri.
abstract final class EditorConstants {
  static const double minFontSize = 12.0;
  static const double maxFontSize = 24.0;
  static const double defaultFontSize = 16.0;
  static const double fontSizeStep = 2.0;

  static const double minWidgetOpacity = 0.10;
  static const double maxWidgetOpacity = 0.90;
  static const double defaultWidgetOpacity = 0.40;

  static const Duration saveFeedbackDuration = Duration(seconds: 2);
  static const Duration autoSaveDebounce = Duration(milliseconds: 1500);
  static const Duration splashMinDuration = Duration(milliseconds: 900);
}
