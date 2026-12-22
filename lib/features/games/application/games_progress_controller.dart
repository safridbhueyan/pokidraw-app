import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/providers/app_providers.dart';

/// Persistent progress for the Kids Games Arcade.
class GamesProgressState {
  const GamesProgressState({
    this.totalStars = 0,
    this.colorPopBest = 0,
    this.memoryBestMoves = 0,
    this.starCatcherBest = 0,
    this.discoveredRecipes = const {},
  });

  final int totalStars;
  final int colorPopBest;
  final int memoryBestMoves; // 0 means not yet completed
  final int starCatcherBest;
  final Set<String> discoveredRecipes;

  GamesProgressState copyWith({
    int? totalStars,
    int? colorPopBest,
    int? memoryBestMoves,
    int? starCatcherBest,
    Set<String>? discoveredRecipes,
  }) {
    return GamesProgressState(
      totalStars: totalStars ?? this.totalStars,
      colorPopBest: colorPopBest ?? this.colorPopBest,
      memoryBestMoves: memoryBestMoves ?? this.memoryBestMoves,
      starCatcherBest: starCatcherBest ?? this.starCatcherBest,
      discoveredRecipes: discoveredRecipes ?? this.discoveredRecipes,
    );
  }
}

class GamesProgressController extends Notifier<GamesProgressState> {
  static const _kTotalStars = 'games_total_stars';
  static const _kColorPopBest = 'games_color_pop_best';
  static const _kMemoryBestMoves = 'games_memory_best_moves';
  static const _kStarCatcherBest = 'games_star_catcher_best';
  static const _kDiscoveredRecipes = 'games_discovered_recipes';

  SharedPreferences? _tryPrefs() {
    try {
      return ref.read(localStorageServiceProvider).prefs;
    } catch (_) {
      return null;
    }
  }

  @override
  GamesProgressState build() {
    final prefs = _tryPrefs();
    if (prefs == null) return const GamesProgressState();
    return GamesProgressState(
      totalStars: prefs.getInt(_kTotalStars) ?? 0,
      colorPopBest: prefs.getInt(_kColorPopBest) ?? 0,
      memoryBestMoves: prefs.getInt(_kMemoryBestMoves) ?? 0,
      starCatcherBest: prefs.getInt(_kStarCatcherBest) ?? 0,
      discoveredRecipes:
          prefs.getStringList(_kDiscoveredRecipes)?.toSet() ?? const {},
    );
  }

  Future<void> addStars(int amount) async {
    if (amount <= 0) return;
    final next = state.totalStars + amount;
    state = state.copyWith(totalStars: next);
    await _tryPrefs()?.setInt(_kTotalStars, next);
  }

  Future<void> recordColorPopScore(int score, {int starsEarned = 0}) async {
    final best = score > state.colorPopBest ? score : state.colorPopBest;
    final total = state.totalStars + starsEarned;
    state = state.copyWith(colorPopBest: best, totalStars: total);
    final prefs = _tryPrefs();
    if (prefs != null) {
      await prefs.setInt(_kColorPopBest, best);
      await prefs.setInt(_kTotalStars, total);
    }
  }

  Future<void> recordMemoryWin(int moves, {int starsEarned = 0}) async {
    final best = (state.memoryBestMoves == 0 || moves < state.memoryBestMoves)
        ? moves
        : state.memoryBestMoves;
    final total = state.totalStars + starsEarned;
    state = state.copyWith(memoryBestMoves: best, totalStars: total);
    final prefs = _tryPrefs();
    if (prefs != null) {
      await prefs.setInt(_kMemoryBestMoves, best);
      await prefs.setInt(_kTotalStars, total);
    }
  }

  Future<void> recordStarCatcherScore(int score, {int starsEarned = 0}) async {
    final best =
        score > state.starCatcherBest ? score : state.starCatcherBest;
    final total = state.totalStars + starsEarned;
    state = state.copyWith(starCatcherBest: best, totalStars: total);
    final prefs = _tryPrefs();
    if (prefs != null) {
      await prefs.setInt(_kStarCatcherBest, best);
      await prefs.setInt(_kTotalStars, total);
    }
  }

  Future<bool> discoverRecipe(String recipeId, {int starsEarned = 2}) async {
    if (state.discoveredRecipes.contains(recipeId)) return false;
    final updated = {...state.discoveredRecipes, recipeId};
    final total = state.totalStars + starsEarned;
    state = state.copyWith(discoveredRecipes: updated, totalStars: total);
    final prefs = _tryPrefs();
    if (prefs != null) {
      await prefs.setStringList(_kDiscoveredRecipes, updated.toList());
      await prefs.setInt(_kTotalStars, total);
    }
    return true;
  }
}

final gamesProgressProvider =
    NotifierProvider<GamesProgressController, GamesProgressState>(
  GamesProgressController.new,
);
