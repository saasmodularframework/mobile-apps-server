import 'dart:math' as math;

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

  final int beadCount;
  const CurvedCardBackdrop({super.key, this.label, this.beadCount = 12}) : assert(beadCount >= 10);

  static const double _w = 360, _h = 75; 

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ValueListenableBuilder<bool>(
          valueListenable: AppState.dark,
          builder: (context, dark, _) {
            final bar = dark ? const Color(0xFFFF8A73) : const Color(0xFFB8693A);
            final button = dark ? const Color(0xFFF5DEB3) : const Color(0xFFFF7F6B);
            final text = label;
            return Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                widthFactor: 1,
                heightFactor: 0.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.fill,
                      child: SizedBox(
                        width: _w,
                        height: _h,
                 
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(size: const Size(_w, _h)),
                          child: UnevenCurvedNavigationBar(
                            key: ValueKey(dark),
                            index: 0,
                            height: _h,
                            showButton: false,
                            items: const [CurvedNavigationBarItem(child: SizedBox(width: 22, height: 22))],
                            color: bar.withValues(alpha: 0.40),
                            buttonBackgroundColor: button.withValues(alpha: 0.60),
                            backgroundColor: const Color(0x00000000),
                            letIndexChange: (_) => false,
                          ),
                        ),
                      ),
                    ),
                    CustomPaint(
                      painter: _YinYangBeadsPainter(
                        upper: button,
                        lower: bar,
                        edge: AppColors.light,
                        beadCount: beadCount,
                      ),
                    ),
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


class _YinYangBeadsPainter extends CustomPainter {
  final Color upper, lower, edge;
  final int beadCount;

  const _YinYangBeadsPainter({
    required this.upper,
    required this.lower,
    required this.edge,
    required this.beadCount,
  });


  static const double _bead = 29;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w <= 0 || h <= 0) return;

    final d = _bead * math.min(w / 360, h / 75);
    final r = d / 2;
    final rx = (w - 2 * (r + 4)) / 4; 
    if (rx <= 0) return;
    final x0 = r + 4;

    final ry = math.max(1.0, (0.78 * h - d) / 2);
    final cy = 0.06 * h + ry + r;

    final perArc = (beadCount / 2).ceil();
    final fill = Paint();
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = edge.withValues(alpha: 0.55);

    void bead(Offset c, double radius, Color color) {
      canvas.drawCircle(c, radius, fill..color = color.withValues(alpha: 0.92));
      canvas.drawCircle(c, radius, outline);
    }

    final total = perArc * 2;
    for (var arc = 0; arc < 2; arc++) {
      for (var j = 0; j < perArc; j++) {
        final t = math.pi * (j + 0.5) / perArc;
        final x = x0 + 2 * rx * arc + rx * (1 - math.cos(t));
        final y = arc == 0 ? cy - ry * math.sin(t) : cy + ry * math.sin(t);
        final i = arc * perArc + j;
        bead(Offset(x, y), r, Color.lerp(upper, lower, i / (total - 1))!);
      }
    }

    bead(Offset(x0 + rx, cy - ry * 0.5), r * 0.5, upper);
    bead(Offset(x0 + 3 * rx, cy + ry * 0.5), r * 0.5, lower);
  }

  @override
  bool shouldRepaint(_YinYangBeadsPainter old) =>
      old.upper != upper || old.lower != lower || old.edge != edge || old.beadCount != beadCount;
}
