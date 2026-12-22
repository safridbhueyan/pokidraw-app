import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../core/widgets/playful_animations.dart';
import '../application/games_progress_controller.dart';

class _MemoryCard {
  _MemoryCard({
    required this.id,
    required this.emoji,
    required this.color,
  });

  final int id;
  final String emoji;
  final Color color;
  bool isFlipped = false;
  bool isMatched = false;
}

/// 3D flip-card memory matching game with cute animal & art stickers.
class MemoryMatchGameScreen extends ConsumerStatefulWidget {
  const MemoryMatchGameScreen({super.key});

  @override
  ConsumerState<MemoryMatchGameScreen> createState() =>
      _MemoryMatchGameScreenState();
}

class _MemoryMatchGameScreenState extends ConsumerState<MemoryMatchGameScreen> {
  static const _pool = [
    ('🐶', Color(0xFFFF8A80)),
    ('🐱', Color(0xFFFFB74D)),
    ('🦄', Color(0xFFCE93D8)),
    ('🐸', Color(0xFF81C784)),
    ('🦋', Color(0xFF64B5F6)),
    ('🎨', Color(0xFFFF80AB)),
    ('🚀', Color(0xFF4DD0E1)),
    ('🍓', Color(0xFFFF7043)),
  ];

  final math.Random _rng = math.Random();
  final ConfettiController _confetti = ConfettiController();

  List<_MemoryCard> _cards = [];
  int? _firstIdx;
  int _moves = 0;
  int _pairsFound = 0;
  int _totalPairs = 6;
  bool _busy = false;
  bool _won = false;
  bool _hardMode = false;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _newGame({bool? hard}) {
    if (hard != null) _hardMode = hard;
    _totalPairs = _hardMode ? 8 : 6;
    final chosen = _pool.take(_totalPairs).toList();
    final deck = <_MemoryCard>[];
    int id = 0;
    for (final item in chosen) {
      deck.add(_MemoryCard(id: id++, emoji: item.$1, color: item.$2));
      deck.add(_MemoryCard(id: id++, emoji: item.$1, color: item.$2));
    }
    deck.shuffle(_rng);
    setState(() {
      _cards = deck;
      _firstIdx = null;
      _moves = 0;
      _pairsFound = 0;
      _busy = false;
      _won = false;
    });
  }

  Future<void> _onCardTap(int idx) async {
    if (_busy || _won) return;
    final card = _cards[idx];
    if (card.isFlipped || card.isMatched) return;

    setState(() => card.isFlipped = true);

    if (_firstIdx == null) {
      _firstIdx = idx;
      return;
    }

    _moves++;
    final prevIdx = _firstIdx!;
    final prev = _cards[prevIdx];
    _firstIdx = null;

    if (prev.emoji == card.emoji) {
      setState(() {
        prev.isMatched = true;
        card.isMatched = true;
        _pairsFound++;
      });
      if (_pairsFound == _totalPairs) {
        _won = true;
        _confetti.burst();
        final stars = _moves <= _totalPairs + 4
            ? 3
            : _moves <= _totalPairs + 9
                ? 2
                : 1;
        ref.read(gamesProgressProvider.notifier).recordMemoryWin(
              _moves,
              starsEarned: stars,
            );
        setState(() {});
      }
    } else {
      _busy = true;
      await Future<void>.delayed(const Duration(milliseconds: 680));
      if (!mounted) return;
      setState(() {
        prev.isFlipped = false;
        card.isFlipped = false;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final starsEarned = _moves <= _totalPairs + 4
        ? 3
        : _moves <= _totalPairs + 9
            ? 2
            : 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const FloatingBackgroundBlobs(
            colors: [
              AppColors.lavender,
              AppColors.bubblegum,
              AppColors.sky,
              AppColors.accent,
              AppColors.secondary,
            ],
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Memory Match',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Restart',
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: _newGame,
                      ),
                    ],
                  ),
                ),

                // Stats & Mode Toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _StatPill(
                        label: 'Pairs',
                        value: '$_pairsFound/$_totalPairs',
                        color: AppColors.lavender,
                      ),
                      const SizedBox(width: 10),
                      _StatPill(
                        label: 'Moves',
                        value: '$_moves',
                        color: AppColors.primary,
                      ),
                      const Spacer(),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Easy')),
                          ButtonSegment(value: true, label: Text('Fun')),
                        ],
                        selected: {_hardMode},
                        onSelectionChanged: (s) => _newGame(hard: s.first),
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3D Flip Card Grid
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.86,
                        ),
                        itemCount: _cards.length,
                        itemBuilder: (_, i) {
                          final card = _cards[i];
                          return EntranceStagger(
                            delay: Duration(milliseconds: i * 35),
                            offsetY: 16,
                            beginScale: 0.72,
                            child: _FlipCardTile(
                              card: card,
                              onTap: () => _onCardTap(i),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_won)
            Container(
              color: Colors.black.withValues(alpha: 0.36),
              child: Center(
                child: EntranceStagger(
                  beginScale: 0.65,
                  child: Container(
                    margin: const EdgeInsets.all(28),
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🏆', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 8),
                        const Text(
                          'You Matched All!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            3,
                            (i) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                i < starsEarned ? '⭐' : '☆',
                                style: const TextStyle(fontSize: 38),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Finished in $_moves moves',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: BouncyButton(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSoft,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Arcade',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: BouncyButton(
                                onTap: _newGame,
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.lavender,
                                        Color(0xFF6C5CE7),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Play Again',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          ConfettiBurstOverlay(controller: _confetti),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlipCardTile extends StatelessWidget {
  const _FlipCardTile({required this.card, required this.onTap});

  final _MemoryCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showFront = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: card.isMatched ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: showFront ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutBack,
          builder: (_, val, _) {
            final angle = val * math.pi;
            final isBackVisible = angle < math.pi / 2;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0018)
                ..rotateY(angle),
              child: isBackVisible
                  ? Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9B87F5), Color(0xFF6C5CE7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.lavender.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '✨',
                          style: TextStyle(fontSize: 28),
                        ),
                      ),
                    )
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: Container(
                        decoration: BoxDecoration(
                          color: card.isMatched
                              ? card.color.withValues(alpha: 0.3)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: card.isMatched
                                ? AppColors.success
                                : card.color,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: card.color.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            card.emoji,
                            style: const TextStyle(fontSize: 36),
                          ),
                        ),
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}
