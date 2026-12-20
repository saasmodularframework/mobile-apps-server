import 'package:flutter/widgets.dart';
import 'package:flutter_timeline_plus/flutter_timeline.dart' as ftp;
import 'package:vertical_timeline_widget/vertical_timeline_widget.dart' as vtw;

import '../data/applications_sequence.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/curved_color_inserts.dart' show kInsertPalette;
import '../widgets/page_shell.dart';
import '../widgets/sequence_image_cards.dart';

const String applicationsSequenceTitle = 'Sequence of Applications';

Color _yearColor(int year) => kInsertPalette[(year - kSequenceFirstYear) % kInsertPalette.length];

class ApplicationsSequencePage extends StatelessWidget {
  const ApplicationsSequencePage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        title: applicationsSequenceTitle,
        crumbs: const [
          Crumb('Home', Routes.home),
          Crumb('Microservices Peculiarities', Routes.microservicesPeculiarities),
          Crumb(applicationsSequenceTitle),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeading(
              applicationsSequenceTitle,
              subtitle: '${kApplicationsSequence.length} applications \u00B7 $kSequenceFirstYear\u2013$kSequenceLastYear',
              size: 28,
            ),
            const SizedBox(height: 12),
            const _Section('Scale chart', child: _ScaleChart()),
            const SizedBox(height: 16),
            const _Section('Years at scale', child: _YearsTimeline()),
            const SizedBox(height: 16),
            const _Section('Applications by first year', child: _ApplicationsTimeline()),
            const SizedBox(height: 16),
            const _Section('Images 01\u201315', child: SizedBox(height: 330, child: SequenceImageCards())),
            const SizedBox(height: 24),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section(this.title, {required this.child});

  @override
  Widget build(BuildContext context) => AppFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            txt(title, size: 13, spacing: 2.5, weight: FontWeight.w700, color: AppColors.light),
            const SizedBox(height: 14),
            child,
          ],
        ),
      );
}


class _ScaleChart extends StatelessWidget {
  const _ScaleChart();

  static const double _row = 28;
  static const double _head = 24;

  @override
  Widget build(BuildContext context) {
    final apps = [...kApplicationsSequence]..sort((a, b) => a.from.compareTo(b.from));
    final yearCount = kSequenceLastYear - kSequenceFirstYear + 1;

    return LayoutBuilder(builder: (context, box) {
      final labelW = (box.maxWidth * 0.36).clamp(120.0, 210.0);
      final plotW = box.maxWidth - labelW;
      final yw = plotW / yearCount;
      final height = _head + apps.length * _row;

      return SizedBox(
        height: height,
        child: Stack(children: [
          Positioned(
            left: labelW,
            top: 0,
            width: plotW,
            height: height,
            child: CustomPaint(painter: _GridPainter(yearCount, _head, AppColors.light.withValues(alpha: 0.28))),
          ),
          for (var y = 0; y < yearCount; y++)
            Positioned(
              left: labelW + y * yw,
              top: 0,
              width: yw,
              height: _head,
              child: Center(
                child: txt('${kSequenceFirstYear + y}', size: 11, weight: FontWeight.w700, color: _yearColor(kSequenceFirstYear + y), keepCase: true),
              ),
            ),
          for (var i = 0; i < apps.length; i++) ...[
            Positioned(
              left: 0,
              top: _head + i * _row,
              width: labelW - 8,
              height: _row,
              child: AppTap(
                onTap: () => navigate(context, Routes.page(apps[i].slug)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: txt(apps[i].name, size: 11.5, keepCase: true, weight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            Positioned(
              left: labelW + (apps[i].from - kSequenceFirstYear) * yw,
              top: _head + i * _row + 5,
              width: apps[i].years * yw,
              height: _row - 10,
              child: AppTap(
                onTap: () => navigate(context, Routes.page(apps[i].slug)),
                child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _yearColor(apps[i].from).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(_row),
                ),
                child: Center(
                  child: apps[i].years * yw > 60
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: txt('${apps[i].from}\u2013${apps[i].to}', size: 10, weight: FontWeight.w700, color: const Color(0xFF14181F), keepCase: true),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              ),
            ),
          ],
        ]),
      );
    });
  }
}

class _GridPainter extends CustomPainter {
  final int columns;
  final double head;
  final Color color;
  const _GridPainter(this.columns, this.head, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    final w = size.width / columns;
    for (var i = 0; i <= columns; i++) {
      canvas.drawLine(Offset(i * w, head - 4), Offset(i * w, size.height), p);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) => old.columns != columns || old.color != color;
}

class _YearsTimeline extends StatelessWidget {
  const _YearsTimeline();

  static const double _dotBase = 22, _dotPerApp = 4.5;

  @override
  Widget build(BuildContext context) {
    final total = kApplicationsSequence.length;
    final maxDot = _dotBase + _dotPerApp * [for (var y = kSequenceFirstYear; y <= kSequenceLastYear; y++) startedIn(y).length].reduce((a, b) => a > b ? a : b);

    final events = <ftp.TimelineEventDisplay>[
      for (var year = kSequenceFirstYear; year <= kSequenceLastYear; year++)
        () {
          final started = startedIn(year);
          final active = activeIn(year);
          final color = _yearColor(year);
          return ftp.TimelineEventDisplay(
            indicatorSize: _dotBase + _dotPerApp * started.length,
            indicator: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: AppColors.light, width: 2)),
              child: Center(
                child: txt('${started.length}', size: 11, weight: FontWeight.w800, color: const Color(0xFF14181F), keepCase: true),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  txt('$year', size: 18, weight: FontWeight.w800, color: color, keepCase: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: txt(
                      started.isEmpty ? 'no launches \u00B7 $active active' : '${started.length} launched \u00B7 $active active',
                      size: 11,
                      spacing: 0.8,
                      keepCase: true,
                    ),
                  ),
                ]),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: active / total,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(6)),
                      child: const SizedBox(height: 8),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final a in started)
                    AppTap(onTap: () => navigate(context, Routes.page(a.slug)), child: AppTag(a.name)),
                ]),
              ]),
            ),
          );
        }(),
    ];

    return ftp.TimelineTheme(
      data: ftp.TimelineThemeData(
        lineColor: AppColors.light,
        strokeWidth: 3,
        itemGap: 14,
        gutterSpacing: 14,
      ),
      child: ftp.Timeline(
        events: events,
        indicatorSize: maxDot, 
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
    );
  }
}

class _ApplicationsTimeline extends StatelessWidget {
  const _ApplicationsTimeline();

  @override
  Widget build(BuildContext context) {
    final apps = [...kApplicationsSequence]..sort((a, b) => a.from.compareTo(b.from));
    return vtw.Timeline(
      dotSize: 16,
      spacing: 16,
      rowGap: 16,
      connectorThickness: 3,
      color: AppColors.light,
      useCircularDots: true,
      timeConstraints: const BoxConstraints(minWidth: 84, maxWidth: 120),
      data: [
        for (final a in apps)
          vtw.TimelineData(
            color: _yearColor(a.from),
            time: txt('${a.from} \u2192 ${a.to}', size: 12, weight: FontWeight.w700, color: _yearColor(a.from), keepCase: true),
            title: AppTap(
              onTap: () => navigate(context, Routes.page(a.slug)),
              child: txt(a.name, size: 14, weight: FontWeight.w700, keepCase: true),
            ),
            content: txt(
              a.years == 1 ? 'current year only' : '${a.years} years, since ${a.from}',
              size: 11,
              spacing: 0.6,
              keepCase: true,
            ),
          ),
      ],
    );
  }
}
