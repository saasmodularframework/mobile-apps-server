import 'package:flutter/widgets.dart';

import '../data/history.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';

class DurationScale extends StatelessWidget {
  final HistoryEntry entry;
  final bool showYears;

  const DurationScale({super.key, required this.entry, this.showYears = true});

  @override
  Widget build(BuildContext context) {
    final years = historyYears;
    return Semantics(
      label: '${entry.display} active ${entry.period}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 16,
              child: CustomPaint(
                painter: _ScalePainter(
                  years: years,
                  start: entry.startYear,
                  end: entry.lastYear,
                  active: AppColors.bronze,
                  idle: AppColors.light,
                  hollow: AppColors.navy,
                ),
              ),
            ),
            if (showYears)
              Row(
                children: [
                  for (final y in years)
                    Expanded(
                      child: txt(
                        '$y',
                        size: 9,
                        spacing: 0.5,
                        align: TextAlign.center,
                        maxLines: 1,
                        weight: entry.activeIn(y) ? FontWeight.w700 : FontWeight.w400,
                        color: entry.activeIn(y) ? AppColors.cream : AppColors.light,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ScalePainter extends CustomPainter {
  final List<int> years;
  final int start, end;
  final Color active, idle, hollow;

  const _ScalePainter({
    required this.years,
    required this.start,
    required this.end,
    required this.active,
    required this.idle,
    required this.hollow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (years.isEmpty) return;
    final cell = size.width / years.length;
    double x(int year) => (years.indexOf(year) + 0.5) * cell;
    final y = size.height / 2;

    final thin = Paint()
      ..color = idle.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(x(years.first), y), Offset(x(years.last), y), thin);

    if (years.contains(start) && years.contains(end)) {
      final thick = Paint()
        ..color = active
        ..strokeWidth = 4;
      canvas.drawLine(Offset(x(start), y), Offset(x(end), y), thick);
    }

    final filled = Paint()..color = active;
    final hollowFill = Paint()..color = hollow;
    final hollowEdge = Paint()
      ..color = idle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final ring = Paint()
      ..color = idle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final year in years) {
      final c = Offset(x(year), y);
      if (year >= start && year <= end) {
        canvas.drawCircle(c, 5, filled);
        canvas.drawCircle(c, 5, ring);
      } else {
        canvas.drawCircle(c, 3.5, hollowFill);
        canvas.drawCircle(c, 3.5, hollowEdge);
      }
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) =>
      old.start != start || old.end != end || old.active != active || old.idle != idle || old.hollow != hollow || old.years.length != years.length;
}
