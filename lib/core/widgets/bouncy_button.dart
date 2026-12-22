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
    duration: const Duration(milliseconds: 110),
    lowerBound: widget.scaleDown,
    upperBound: 1.0,
    value: 1.0,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap != null) {
      _controller.reverse();
    }
  }

  void _onTapUp(TapUpDetails _) {
    _controller.forward();
  }

  void _onTapCancel() {
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _controller,
        child: widget.child,
      ),
    );
  }
}
