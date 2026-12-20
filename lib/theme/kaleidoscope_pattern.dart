import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:pattern_box/pattern_box.dart';

import '../widgets/term_search_bar.dart' show kMediumAquamarine, kWisteria;

class AppKaleidoscopePattern extends StatefulWidget {
  final bool dark;
  final int segments;
  const AppKaleidoscopePattern({super.key, required this.dark, this.segments = 6});

  @override
  State<AppKaleidoscopePattern> createState() => _AppKaleidoscopePatternState();
}

class _AppKaleidoscopePatternState extends State<AppKaleidoscopePattern> {
  final _pointer = ValueNotifier<Offset>(const Offset(0.5, 0.5)); // 0..1 inside this widget
  late KaleidoscopePainter _painter = _makePainter();

  Color _tone(double darken, double alpha) =>
      Color.lerp(widget.dark ? kMediumAquamarine : kWisteria, const Color(0xFF000000), darken)!
          .withValues(alpha: alpha);

  KaleidoscopePainter _makePainter() => KaleidoscopePainter(
        colors: [
          _tone(0.15, 0.34),
          _tone(0.30, 0.38),
          _tone(0.45, 0.36),
          Color.lerp(_tone(0.20, 0.30), const Color(0xFFFFFFFF), 0.25)!,
        ],
        seed: widget.dark ? 7 : 11,
        repaint: true,
      );

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void didUpdateWidget(AppKaleidoscopePattern old) {
    super.didUpdateWidget(old);
    if (old.dark != widget.dark) _painter = _makePainter();
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _pointer.dispose();
    super.dispose();
  }

  void _onPointer(PointerEvent e) {
    if (e is! PointerHoverEvent && e is! PointerMoveEvent) return; 
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final local = box.globalToLocal(e.position);
    _pointer.value = Offset(
      (local.dx / box.size.width).clamp(0.0, 1.0),
      (local.dy / box.size.height).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: ValueListenableBuilder<Offset>(
          valueListenable: _pointer,
          builder: (context, target, _) => TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(end: target),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, p, _) => _rosette(p),
          ),
        ),
      );

  Widget _rosette(Offset p) {
    final angle = (p.dx - 0.5) * math.pi;
    final scale = 1.15 + (p.dy - 0.5) * 0.5;
    final shift = Offset((p.dx - 0.5) * -60, (p.dy - 0.5) * -60);
    final n = widget.segments;
    return Transform.translate(
      offset: shift,
      child: Stack(fit: StackFit.expand, children: [
        for (var k = 0; k < n; k++)
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..rotateZ((k.isEven ? angle : -angle) + k * 2 * math.pi / n)
              ..scale(k.isOdd ? -scale : scale, scale),
            child: RepaintBoundary(child: SizedBox.expand(child: CustomPaint(painter: _painter))),
          ),
      ]),
    );
  }
}
