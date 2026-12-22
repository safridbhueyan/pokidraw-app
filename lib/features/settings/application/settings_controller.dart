import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/providers/app_providers.dart';

class AppSettingsState {
  const AppSettingsState({
    this.soundEnabled = true,
    this.autosaveEnabled = true,
    this.showGrid = false,
    this.themeIndex = 0,
    this.fillTolerance = 40,
    this.recentColors = const [
      0xFFFF3B30,
      0xFFFFD93D,
      0xFF4ECDC4,
      0xFF9B87F5,
      0xFF6BCB77,
      0xFFFF7EB6,
    ],
    this.completedChallenges = const {},
  });

  final bool soundEnabled;
  final bool autosaveEnabled;
  final bool showGrid;
  final int themeIndex;
  final int fillTolerance;
  final List<int> recentColors;
  final Set<String> completedChallenges;

  static const List<Color> themeSeeds = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.lavender,
    AppColors.tangerine,
    AppColors.bubblegum,
  ];

  Color get themeSeedColor =>
      themeSeeds[themeIndex.clamp(0, themeSeeds.length - 1)];

  AppSettingsState copyWith({
    bool? soundEnabled,
    bool? autosaveEnabled,
    bool? showGrid,
    int? themeIndex,
    int? fillTolerance,
    List<int>? recentColors,
    Set<String>? completedChallenges,
  }) {
    return AppSettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      autosaveEnabled: autosaveEnabled ?? this.autosaveEnabled,
      showGrid: showGrid ?? this.showGrid,
      themeIndex: themeIndex ?? this.themeIndex,
      fillTolerance: fillTolerance ?? this.fillTolerance,
      recentColors: recentColors ?? this.recentColors,
      completedChallenges: completedChallenges ?? this.completedChallenges,
    );
  }
}

class AppSettingsController extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() {
    final prefs = ref.watch(localStorageServiceProvider).prefs;
    final recentRaw = prefs.getStringList(AppConstants.prefRecentColors);
    final recentColors = recentRaw != null
        ? recentRaw.map(int.tryParse).whereType<int>().toList()
        : const [
            0xFFFF3B30,
            0xFFFFD93D,
            0xFF4ECDC4,
            0xFF9B87F5,
            0xFF6BCB77,
            0xFFFF7EB6,
          ];
    final challenges =
        prefs.getStringList(AppConstants.prefCompletedChallenges)?.toSet() ??
            <String>{};

    return AppSettingsState(
      soundEnabled: prefs.getBool(AppConstants.prefSoundEnabled) ?? true,
      autosaveEnabled: prefs.getBool(AppConstants.prefAutosaveEnabled) ?? true,
      showGrid: prefs.getBool(AppConstants.prefShowGrid) ?? false,
      themeIndex: prefs.getInt(AppConstants.prefThemeIndex) ?? 0,
      fillTolerance: prefs.getInt(AppConstants.prefFillTolerance) ?? 40,
      recentColors: recentColors,
      completedChallenges: challenges,
    );
  }

  Future<void> setSoundEnabled(bool value) async {
    state = state.copyWith(soundEnabled: value);
    await ref
        .read(localStorageServiceProvider)
        .prefs
        .setBool(AppConstants.prefSoundEnabled, value);
  }

  Future<void> setAutosaveEnabled(bool value) async {
    state = state.copyWith(autosaveEnabled: value);
    await ref
        .read(localStorageServiceProvider)
        .prefs
        .setBool(AppConstants.prefAutosaveEnabled, value);
  }

  Future<void> setShowGrid(bool value) async {
    state = state.copyWith(showGrid: value);
    await ref
        .read(localStorageServiceProvider)
        .prefs
        .setBool(AppConstants.prefShowGrid, value);
  }

  Future<void> setThemeIndex(int index) async {
    final clamped = index.clamp(0, AppSettingsState.themeSeeds.length - 1);
    state = state.copyWith(themeIndex: clamped);
    await ref
        .read(localStorageServiceProvider)
        .prefs
        .setInt(AppConstants.prefThemeIndex, clamped);
  }

  Future<void> setFillTolerance(int tolerance) async {
    final clamped = tolerance.clamp(8, 120);
    state = state.copyWith(fillTolerance: clamped);
    await ref
        .read(localStorageServiceProvider)
        .prefs
        .setInt(AppConstants.prefFillTolerance, clamped);
  }

  Future<void> recordRecentColor(int colorValue) async {
    final updated = [
      colorValue,
      ...state.recentColors.where((c) => c != colorValue),
    ].take(12).toList();
    state = state.copyWith(recentColors: updated);
    await ref.read(localStorageServiceProvider).prefs.setStringList(
          AppConstants.prefRecentColors,
          updated.map((e) => e.toString()).toList(),
        );
  }

  Future<void> markChallengeCompleted(String id) async {
    final updated = {...state.completedChallenges, id};
    state = state.copyWith(completedChallenges: updated);
    await ref.read(localStorageServiceProvider).prefs.setStringList(
          AppConstants.prefCompletedChallenges,
          updated.toList(),
        );
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettingsState>(
  AppSettingsController.new,
);
