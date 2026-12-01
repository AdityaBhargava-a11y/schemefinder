import 'package:material_ui/material_ui.dart';

/// Adds a subtle spring press response and optional staggered slide-fade entry
/// for list cards and interactive panels.
class BouncyCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final int index;
  final bool animateEntry;

  const BouncyCard({
    super.key,
    required this.child,
    this.onTap,
    this.index = 0,
    this.animateEntry = true,
  });

  @override
  State<BouncyCard> createState() => _BouncyCardState();
}

class _BouncyCardState extends State<BouncyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );

    final curved = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutBack,
    );

    _opacity = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(curved);

    if (widget.animateEntry) {
      final delayMs = (widget.index.clamp(0, 8)) * 40;
      Future.delayed(Duration(milliseconds: delayMs), () {
        if (mounted) {
          _entryController.forward();
        }
      });
    } else {
      _entryController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressScale = _isPressed ? 0.982 : 1.0;

    Widget content = AnimatedScale(
      scale: pressScale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: widget.child,
    );

    if (widget.onTap != null) {
      content = GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: content,
      );
    }

    if (!widget.animateEntry) return content;

    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: content,
      ),
    );
  }
}