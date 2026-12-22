abstract final class AppConstants {
  static const String appName = 'Little Artist';
  static const String appTagline = 'Draw, Color & Imagine!';

  // Canvas dimensions (logical artwork coordinate space)
  static const double defaultCanvasWidth = 1024;
  static const double defaultCanvasHeight = 1024;

  // Raster fill resolution (512x512 enables <4ms zero-latency real-time fills
  // underneath crisp vector outlines)
  static const int fillBufferWidth = 512;
  static const int fillBufferHeight = 512;

  // History limits
  static const int maxUndoSteps = 80;

  // Autosave debounce
  static const Duration autosaveDebounce = Duration(seconds: 2);

  // Storage keys / Hive boxes
  static const String artworkBoxName = 'little_artist_artworks';
  static const String prefLastArtworkId = 'last_artwork_id';
  static const String prefRecentColors = 'recent_colors';
  static const String prefSoundEnabled = 'sound_enabled';
  static const String prefAutosaveEnabled = 'autosave_enabled';
  static const String prefShowGrid = 'show_grid';
  static const String prefThemeIndex = 'theme_index';
  static const String prefFillTolerance = 'fill_tolerance';
  static const String prefCompletedChallenges = 'completed_challenges';
  static const String prefParentPinEnabled = 'parent_pin_enabled';
  static const String prefArtworkFolder = 'little_artist_exports';
  static const String prefThumbsFolder = 'little_artist_thumbs';
  static const String prefDocsFolder = 'little_artist_docs';

  // Touch target sizing for kids
  static const double minKidTouchTarget = 48;
  static const double cardRadius = 24;
  static const double buttonRadius = 18;
}
