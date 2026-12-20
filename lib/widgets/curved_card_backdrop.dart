import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import 'uneven_curved_nav_bar.dart';

class CurvedCardScope extends InheritedWidget {
  const CurvedCardScope({super.key, required super.child});

  static bool active(BuildContext context) =>
      context.getElementForInheritedWidgetOfExactType<CurvedCardScope>() != null;

  @override
  bool updateShouldNotify(CurvedCardScope oldWidget) => false;
}

class CurvedCardBackdrop extends StatelessWidget {
  final String? label;
  const CurvedCardBackdrop({super.key, this.label});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ValueListenableBuilder<bool>(
          valueListenable: AppState.dark,
          builder: (context, dark, _) {
            final bar = dark ? const Color(0xFFFF8A73) : const Color(0xFFB8693A);
            final other = dark ? const Color(0xFFF5DEB3) : const Color(0xFFFF7F6B);
            final text = label;
            return Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                widthFactor: 1,
                heightFactor: 0.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: _BorderPainter(bar: bar, other: other)),
                    if (text != null && text.isNotEmpty)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 5, left: 8, right: 8),
                          child: Text(
                            text.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: AppColors.light.withValues(alpha: 0.85),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

class _BorderPainter extends CustomPainter {
  final Color bar, other;
  const _BorderPainter({required this.bar, required this.other});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 40 || size.height < 12) return;

    final edge = unevenBarEdge(size, loc: 0.4, bottom: 0.45);
    final fill = Path.from(edge)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = bar.withValues(alpha: 0.40));

    final metrics = edge.computeMetrics().toList();
    final length = metrics.fold<double>(0, (a, m) => a + m.length);
    if (length <= 0) return;
    final baseD = (30 * size.width / 360).clamp(14.0, 38.0).clamp(0.0, size.height * 0.6).toDouble();
    const factors = <double>[0.7, 1.0, 0.82, 1.15, 0.62, 0.95, 1.08, 0.76];
    final count = (length / baseD).floor().clamp(10, 48);

    var radii = [for (var i = 0; i < count; i++) baseD * factors[i % factors.length] / 2];
    final sumD = radii.fold<double>(0, (a, r) => a + 2 * r);
    final scale = sumD > length * 0.95 ? length * 0.95 / sumD : 1.0;
    radii = [for (final r in radii) r * scale];
    final used = radii.fold<double>(0, (a, r) => a + 2 * r);
    final gap = (length - used) / count;

    var cursor = gap / 2;
    for (var i = 0; i < count; i++) {
      final r = radii[i];
      var dist = cursor + r; 
      cursor += 2 * r + gap;
      for (final m in metrics) {
        if (dist <= m.length) {
          final t = m.getTangentForOffset(dist);
          if (t != null) {
            final phase = (i % 8) / 8; 
            final litAlpha = 0.55 + 0.40 * ((i * 3) % 5) / 4; 
            _moon(canvas, t.position, r, phase, litAlpha, other, bar);
          }
          break;
        }
        dist -= m.length;
      }
    }
  }

  void _moon(Canvas c, Offset at, double r, double f, double litAlpha, Color lit, Color shade) {
    c.save();
    c.translate(at.dx, at.dy);
    c.drawCircle(Offset.zero, r, Paint()..color = shade.withValues(alpha: 0.22));

    final waning = f > 0.5;
    final w = waning ? 1 - f : f; 
    if (waning) c.scale(-1, 1);

    if (w > 0.01) {
      final k = math.cos(2 * math.pi * w); 
      final disc = Rect.fromCircle(center: Offset.zero, radius: r);
      final right = Path()
        ..moveTo(0, -r)
        ..arcTo(disc, -math.pi / 2, math.pi, false)
        ..close();
      final ex = k.abs() * r;
      Path litPath = right;
      if (ex >= 0.5) {
        final ellipse = Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 2 * ex, height: 2 * r));
        litPath = Path.combine(k > 0 ? ui.PathOperation.difference : ui.PathOperation.union, right, ellipse);
      }
      c.drawPath(litPath, Paint()..color = lit.withValues(alpha: litAlpha));
    }

    c.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = lit.withValues(alpha: 0.55),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _BorderPainter old) => old.bar != bar || old.other != other;
}
