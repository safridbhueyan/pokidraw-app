import 'package:material_ui/material_ui.dart';

/// Child-friendly tactile button that gently scales down on press.
class BouncyButton extends StatefulWidget {
  const BouncyButton({
    super.key,
    required this.onTap,
    required this.child,
    this.scaleDown = 0.94,
    this.borderRadius,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double scaleDown;
  final BorderRadius? borderRadius;

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1.0,
  );

  double _currentScale = 1.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) {
        setState(() {
          _currentScale = _controller.value;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap != null) {
      _controller.animateTo(
        widget.scaleDown,
        duration: const Duration(milliseconds: 95),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onTapUp(TapUpDetails _) {
    _controller.animateTo(
      1.0,
      duration: const Duration(milliseconds: 240),
      curve: Curves.elasticOut,
    );
  }

  void _onTapCancel() {
    _controller.animateTo(
      1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: Transform.scale(
        scale: _currentScale,
        child: widget.child,
      ),
    );
  }
}
