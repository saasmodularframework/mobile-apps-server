import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class FallbackStage extends StatefulWidget {
  final String label;
  const FallbackStage({super.key, required this.label});

  @override
  State<FallbackStage> createState() => _FallbackStageState();
}

class _FallbackStageState extends State<FallbackStage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _FallbackPainter(_c.value * 2 * math.pi, widget.label)),
        child: const SizedBox.expand(),
      );
}

class _FallbackPainter extends CustomPainter {
  final double angle;
  final String label;
  _FallbackPainter(this.angle, this.label);

  static const _faces = [
    [0, 1, 2], [0, 1, 3], [0, 2, 3], [1, 2, 3],
  ];
  static const _colors = [Color(0xFF14305E), Color(0xFF14502F), Color(0xFF3E1F5C), Color(0xFF8C5A2B)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0C0E12));

    final r = size.shortestSide * 0.24;
    final cx = size.width / 2, cy = size.height * 0.40;
    final verts = <List<double>>[];
    for (final v in const [[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]]) {
      final x = v[0] * math.cos(angle) + v[2] * math.sin(angle);
      var z = -v[0] * math.sin(angle) + v[2] * math.cos(angle);
      final y = v[1] * math.cos(angle * 0.5) - z * math.sin(angle * 0.5);
      z = v[1] * math.sin(angle * 0.5) + z * math.cos(angle * 0.5);
      final k = 4 / (4 - z * 0.6);
      verts.add([cx + x * r * k * 0.8, cy + y * r * k * 0.8, z]);
    }
    final order = List.generate(4, (i) => i)
      ..sort((a, b) {
        double zf(int f) => _faces[f].map((i) => verts[i][2]).reduce((p, q) => p + q);
        return zf(a).compareTo(zf(b));
      });
    for (final f in order) {
      final path = Path()
        ..moveTo(verts[_faces[f][0]][0], verts[_faces[f][0]][1])
        ..lineTo(verts[_faces[f][1]][0], verts[_faces[f][1]][1])
        ..lineTo(verts[_faces[f][2]][0], verts[_faces[f][2]][1])
        ..close();
      canvas.drawPath(path, Paint()..color = _colors[f]);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0x88FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_FallbackPainter old) => old.angle != angle;
}
