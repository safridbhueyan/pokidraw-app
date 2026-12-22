import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../core/widgets/playful_animations.dart';
import '../application/games_progress_controller.dart';

class _PaintBottle {
  const _PaintBottle(this.id, this.name, this.color, this.emoji);
  final String id;
  final String name;
  final Color color;
  final String emoji;
}

class _ColorRecipe {
  const _ColorRecipe({
    required this.id,
    required this.a,
    required this.b,
    required this.name,
    required this.resultColor,
    required this.emoji,
  });

  final String id;
  final String a;
  final String b;
  final String name;
  final Color resultColor;
  final String emoji;

  bool matches(String x, String y) =>
      (x == a && y == b) || (x == b && y == a);
}

/// Interactive animated paint mixing lab where kids discover color recipes!
class ColorMixerGameScreen extends ConsumerStatefulWidget {
  const ColorMixerGameScreen({super.key});

  @override
  ConsumerState<ColorMixerGameScreen> createState() =>
      _ColorMixerGameScreenState();
}

class _ColorMixerGameScreenState extends ConsumerState<ColorMixerGameScreen>
    with SingleTickerProviderStateMixin {
  static const _bottles = [
    _PaintBottle('red', 'Red', Color(0xFFFF3B30), '🍓'),
    _PaintBottle('yellow', 'Yellow', Color(0xFFFFD93D), '🍋'),
    _PaintBottle('blue', 'Blue', Color(0xFF2196F3), '🫐'),
    _PaintBottle('white', 'White', Color(0xFFF5F5FA), '☁️'),
    _PaintBottle('black', 'Black', Color(0xFF2D2A4A), '🌙'),
  ];

  static const _recipes = [
    _ColorRecipe(
      id: 'orange',
      a: 'red',
      b: 'yellow',
      name: 'Orange',
      resultColor: Color(0xFFFF922B),
      emoji: '🍊',
    ),
    _ColorRecipe(
      id: 'green',
      a: 'blue',
      b: 'yellow',
      name: 'Green',
      resultColor: Color(0xFF51CF66),
      emoji: '🐸',
    ),
    _ColorRecipe(
      id: 'purple',
      a: 'red',
      b: 'blue',
      name: 'Purple',
      resultColor: Color(0xFF9B87F5),
      emoji: '🍇',
    ),
    _ColorRecipe(
      id: 'pink',
      a: 'red',
      b: 'white',
      name: 'Pink',
      resultColor: Color(0xFFFF7EB6),
      emoji: '🌸',
    ),
    _ColorRecipe(
      id: 'sky',
      a: 'blue',
      b: 'white',
      name: 'Sky Blue',
      resultColor: Color(0xFF74C0FC),
      emoji: '🦋',
    ),
    _ColorRecipe(
      id: 'cream',
      a: 'yellow',
      b: 'white',
      name: 'Lemon Cream',
      resultColor: Color(0xFFFFF3BF),
      emoji: '🍦',
    ),
    _ColorRecipe(
      id: 'gray',
      a: 'white',
      b: 'black',
      name: 'Gray',
      resultColor: Color(0xFF90A4AE),
      emoji: '🐘',
    ),
    _ColorRecipe(
      id: 'maroon',
      a: 'red',
      b: 'black',
      name: 'Plum',
      resultColor: Color(0xFF7A2848),
      emoji: '🍒',
    ),
    _ColorRecipe(
      id: 'navy',
      a: 'blue',
      b: 'black',
      name: 'Midnight',
      resultColor: Color(0xFF1A237E),
      emoji: '🌌',
    ),
  ];

  late final AnimationController _bubbleCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  final ConfettiController _confetti = ConfettiController();

  _PaintBottle? _first;
  _PaintBottle? _second;
  _ColorRecipe? _matchedRecipe;
  Color _mixedColor = const Color(0xFFE8E0F0);
  bool _isNewDiscovery = false;

  @override
  void dispose() {
    _bubbleCtrl.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _pickBottle(_PaintBottle bottle) {
    if (_first != null && _second != null) {
      // Start fresh mix with the newly tapped bottle
      setState(() {
        _first = bottle;
        _second = null;
        _matchedRecipe = null;
        _mixedColor = bottle.color;
        _isNewDiscovery = false;
      });
      return;
    }

    if (_first == null) {
      setState(() {
        _first = bottle;
        _mixedColor = bottle.color;
        _matchedRecipe = null;
        _isNewDiscovery = false;
      });
      return;
    }

    if (_first!.id == bottle.id) {
      // Allow same-color tap feedback gently without error
      return;
    }

    final match = _recipes.cast<_ColorRecipe?>().firstWhere(
          (r) => r!.matches(_first!.id, bottle.id),
          orElse: () => null,
        );

    final resultColor =
        match?.resultColor ?? Color.lerp(_first!.color, bottle.color, 0.5)!;

    setState(() {
      _second = bottle;
      _matchedRecipe = match;
      _mixedColor = resultColor;
      _isNewDiscovery = false;
    });

    if (match != null) {
      ref.read(gamesProgressProvider.notifier).discoverRecipe(match.id).then(
        (discovered) {
          if (!mounted) return;
          setState(() => _isNewDiscovery = discovered);
          _confetti.burst();
        },
      );
    }
  }

  void _clear() {
    setState(() {
      _first = null;
      _second = null;
      _matchedRecipe = null;
      _mixedColor = const Color(0xFFE8E0F0);
      _isNewDiscovery = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final discovered = ref.watch(gamesProgressProvider).discoveredRecipes;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const FloatingBackgroundBlobs(
            colors: [
              AppColors.secondary,
              AppColors.sky,
              AppColors.accent,
              AppColors.bubblegum,
              AppColors.lavender,
            ],
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Color Mixer Lab',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outline, width: 2),
                        ),
                        child: Text(
                          '${discovered.length}/${_recipes.length} Found',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main interactive beaker
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Column(
                      children: [
                        // Formula slots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _DropSlot(bottle: _first),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                '+',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            _DropSlot(bottle: _second),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                '=',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutBack,
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: _mixedColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _mixedColor.withValues(alpha: 0.45),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  _matchedRecipe?.emoji ?? '❓',
                                  style: const TextStyle(fontSize: 26),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Bubbling Magic Cauldron / Beaker
                        SizedBox(
                          height: 185,
                          width: 200,
                          child: AnimatedBuilder(
                            animation: _bubbleCtrl,
                            builder: (_, _) => CustomPaint(
                              painter: _BeakerPainter(
                                liquidColor: _mixedColor,
                                fillLevel: _first == null
                                    ? 0.18
                                    : (_second == null ? 0.50 : 0.80),
                                phase: _bubbleCtrl.value * 2 * math.pi,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Result label
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, anim) => ScaleTransition(
                            scale: CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOutBack,
                            ),
                            child: child,
                          ),
                          child: _matchedRecipe != null
                              ? Column(
                                  key: ValueKey(_matchedRecipe!.id),
                                  children: [
                                    Text(
                                      '${_matchedRecipe!.emoji} ${_matchedRecipe!.name}!',
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    if (_isNewDiscovery)
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: const Text(
                                          'NEW RECIPE! +2 ⭐',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                              : Text(
                                  _first == null
                                      ? 'Tap 2 paint bottles to mix!'
                                      : (_second == null
                                          ? 'Pick one more color!'
                                          : 'Cool custom mix!'),
                                  key: ValueKey(
                                    '${_first?.id}_${_second?.id}',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 14),

                        // Paint Bottles Row
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: _bottles.map((b) {
                            final selected =
                                _first?.id == b.id || _second?.id == b.id;
                            return BouncyButton(
                              onTap: () => _pickBottle(b),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 64,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: b.color,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.textPrimary
                                        : Colors.white,
                                    width: selected ? 4 : 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: b.color.withValues(alpha: 0.38),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      b.emoji,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      b.name,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: b.id == 'white' ||
                                                b.id == 'yellow'
                                            ? AppColors.textPrimary
                                            : Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),

                        if (_first != null)
                          TextButton.icon(
                            onPressed: _clear,
                            icon: const Icon(Icons.cleaning_services_rounded),
                            label: const Text('Empty Beaker'),
                          ),

                        const SizedBox(height: 12),

                        // Recipe Book
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Magic Recipe Book',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _recipes.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.28,
                          ),
                          itemBuilder: (_, i) {
                            final r = _recipes[i];
                            final found = discovered.contains(r.id);
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: found
                                    ? r.resultColor.withValues(alpha: 0.22)
                                    : Colors.white.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: found
                                      ? r.resultColor
                                      : AppColors.outline,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    found ? r.emoji : '🔒',
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    found ? r.name : '???',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: found
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          ConfettiBurstOverlay(controller: _confetti),
        ],
      ),
    );
  }
}

class _DropSlot extends StatelessWidget {
  const _DropSlot({required this.bottle});
  final _PaintBottle? bottle;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: bottle?.color ?? Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: bottle != null ? Colors.white : AppColors.outline,
          width: 3,
        ),
        boxShadow: bottle != null
            ? [
                BoxShadow(
                  color: bottle!.color.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          bottle?.emoji ?? '💧',
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}

class _BeakerPainter extends CustomPainter {
  const _BeakerPainter({
    required this.liquidColor,
    required this.fillLevel,
    required this.phase,
  });

  final Color liquidColor;
  final double fillLevel;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final flaskPath = Path()
      ..moveTo(cx - 28, 12)
      ..lineTo(cx - 28, 62)
      ..quadraticBezierTo(cx - 86, 118, cx - 72, 160)
      ..quadraticBezierTo(cx - 64, 178, cx, 178)
      ..quadraticBezierTo(cx + 64, 178, cx + 72, 160)
      ..quadraticBezierTo(cx + 86, 118, cx + 28, 62)
      ..lineTo(cx + 28, 12)
      ..close();

    // Soft glass background
    canvas.drawPath(
      flaskPath,
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );

    // Clip animated bubbling liquid inside flask
    canvas.save();
    canvas.clipPath(flaskPath);
    final topY = size.height * (1 - fillLevel);
    final wave = Path()..moveTo(0, size.height);
    wave.lineTo(0, topY);
    for (double x = 0; x <= size.width; x += 6) {
      final y = topY + math.sin((x / 28) + phase) * 5.5;
      wave.lineTo(x, y);
    }
    wave.lineTo(size.width, size.height);
    wave.close();
    canvas.drawPath(wave, Paint()..color = liquidColor);

    // Animated rising bubbles
    final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.48);
    for (int i = 0; i < 6; i++) {
      final progress = ((phase / (2 * math.pi)) + i * 0.17) % 1.0;
      final bx = cx + math.sin(i * 2.1 + phase) * 32;
      final by = size.height - 14 - progress * (size.height - topY - 12);
      final r = 4.0 + (i % 3) * 3.0;
      if (by > topY + 4) {
        canvas.drawCircle(Offset(bx, by), r, bubblePaint);
      }
    }
    canvas.restore();

    // Flask outline
    canvas.drawPath(
      flaskPath,
      Paint()
        ..color = AppColors.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Rim cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, 12), width: 68, height: 12),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors.textPrimary,
    );

    // Glass shine
    canvas.drawLine(
      Offset(cx - 18, 28),
      Offset(cx - 18, 60),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BeakerPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.liquidColor != liquidColor ||
      oldDelegate.fillLevel != fillLevel;
}
