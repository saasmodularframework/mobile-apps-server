import 'package:flutter/material.dart' show Material, MaterialType;
import 'package:flutter/widgets.dart';
import 'package:parallax_cards/parallax_cards.dart';
import 'package:vertical_timeline_widget/vertical_timeline_widget.dart' as vtw;

import '../data/history.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/duration_scale.dart';
import '../widgets/page_shell.dart';

const String historyTitle = 'Sequence of Applications';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        title: historyTitle,
        crumbs: const [Crumb('Home', Routes.home), Crumb(historyTitle)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeading(
              historyTitle,
              subtitle: '${kHistory.length} titles \u00B7 $historyFirstYear \u2013 $historyLastYear',
              size: 28,
            ),
            const SizedBox(height: 8),
            const _SectionLabel('Gallery', 'One card per title in order of start year, scroll sideways'),
            const _TitleGallery(),
            const SizedBox(height: 28),
            const _SectionLabel('Year by year', 'Titles by the year they started'),
            const _YearTimeline(),
            const SizedBox(height: 28),
            const _SectionLabel('Periods', 'Title, start year and period line with a circle for every year'),
            const _PeriodTimeline(),
          ],
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  final String title, hint;
  const _SectionLabel(this.title, this.hint);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            txt(title, size: 20, weight: FontWeight.w700, spacing: 3, color: AppColors.light),
            const SizedBox(height: 4),
            txt(hint, size: 11, spacing: 1.5),
          ],
        ),
      );
}

void _open(BuildContext context, HistoryEntry e) => navigate(context, Routes.specification(e.slug));

class _TitleGallery extends StatefulWidget {
  const _TitleGallery();

  @override
  State<_TitleGallery> createState() => _TitleGalleryState();
}

class _TitleGalleryState extends State<_TitleGallery> {
  static const double _cardWidth = 260;
  static const double _cardHeight = 200;

  final ScrollController _controller = ScrollController();
  final List<HistoryEntry> _entries = historyByStart;
  late final List<String> _images = [for (final e in _entries) historyImageAsset(e)];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _overlay(HistoryEntry e) => Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x00000000), Color(0xCC000000)],
                  stops: [0.4, 0.95],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                txt(e.display, size: 16, weight: FontWeight.w700, spacing: 1.5, color: AppColors.paper, keepCase: false, maxLines: 2),
                const SizedBox(height: 2),
                txt('${e.startYear}', size: 11, spacing: 2, color: AppColors.paper),
              ],
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Gallery of ${_entries.length} titles',
        child: SizedBox(
          height: _cardHeight + 12,
          child: PrimaryScrollController(
            controller: _controller,
            child: ParallaxCards(
              scrollDirection: Axis.horizontal,
              imagesList: _images,
              width: _cardWidth,
              height: _cardHeight,
              margin: const EdgeInsets.only(right: 12),
              borderRadius: BorderRadius.zero,
              overlays: [for (final e in _entries) _overlay(e)],
              onTap: (index) => _open(context, _entries[index]),
            ),
          ),
        ),
      );
}

class _YearDot extends StatelessWidget {
  final double size;
  final bool filled;
  const _YearDot({this.size = 14, this.filled = true});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? AppColors.bronze : AppColors.navy,
          border: Border.all(color: AppColors.light, width: 2),
        ),
      );
}

class _TitleLink extends StatelessWidget {
  final HistoryEntry entry;
  final double size;
  const _TitleLink(this.entry, {required this.size});

  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        label: '${entry.display} specification',
        child: AppTap(
          onTap: () => _open(context, entry),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: txt(entry.display, size: size, weight: FontWeight.w700, spacing: 1.5, color: AppColors.cream, keepCase: false),
          ),
        ),
      );
}

class _YearTimeline extends StatelessWidget {
  const _YearTimeline();

  static const double _dot = 14;
  static const double _dotTop = 8;
  static const double _gutter = 16;

  @override
  Widget build(BuildContext context) {
    final years = historyYears;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < years.length; i++)
            Stack(
              children: [
           
                Positioned(
                  left: (_dot - 2) / 2,
                  top: i == 0 ? _dotTop + _dot / 2 : 0,
                  bottom: i == years.length - 1 ? null : 0,
                  height: i == years.length - 1 ? _dotTop + _dot / 2 : null,
                  width: 2,
                  child: ColoredBox(color: AppColors.light),
                ),
                Positioned(
                  left: 0,
                  top: _dotTop,
                  child: _YearDot(
                    size: _dot,
                    filled: historyStartedIn(years[i]).isNotEmpty,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: _dot + _gutter),
                  child: _YearBlock(year: years[i]),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _YearBlock extends StatelessWidget {
  final int year;
  const _YearBlock({required this.year});

  @override
  Widget build(BuildContext context) {
    final started = historyStartedIn(year);
    final running = kHistory.where((e) => e.activeIn(year) && e.startYear != year).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              txt('$year', size: 22, weight: FontWeight.w700, spacing: 3, color: AppColors.light),
              const SizedBox(width: 12),
              txt(
                started.isEmpty ? 'no new titles' : '${started.length} started',
                size: 10,
                spacing: 2,
              ),
              if (running > 0) ...[
                const SizedBox(width: 10),
                txt('$running running', size: 10, spacing: 2, color: AppColors.light),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 18,
            runSpacing: 2,
            children: [for (final e in started) _TitleLink(e, size: historyTitleSize(e))],
          ),
        ],
      ),
    );
  }
}

class _PeriodTimeline extends StatelessWidget {
  const _PeriodTimeline();

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: vtw.Timeline(
          dotSize: 14,
          connectorThickness: 2,
          spacing: 16,
          rowGap: 22,
          color: AppColors.bronze,
          timeConstraints: const BoxConstraints(minWidth: 64, maxWidth: 64),
          data: [
            for (final e in historyByStart)
              vtw.TimelineData(
                color: AppColors.bronze,
                time: txt('${e.startYear}', size: 16, weight: FontWeight.w700, spacing: 1, color: AppColors.light),
                title: _TitleLink(e, size: historyTitleSize(e)),
                content: _PeriodContent(entry: e),
              ),
          ],
        ),
      );
}

class _PeriodContent extends StatelessWidget {
  final HistoryEntry entry;
  const _PeriodContent({required this.entry});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, right: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              txt(
                '${entry.period} \u00B7 ${entry.durationYears} ${entry.durationYears == 1 ? 'year' : 'years'}',
                size: 11,
                spacing: 1.5,
              ),
              const SizedBox(height: 6),
              DurationScale(entry: entry),
            ],
          ),
        ),
      );
}
