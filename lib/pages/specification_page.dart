import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../data/history.dart';
import '../models/doc_block.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/doc_view.dart';
import '../widgets/duration_scale.dart';
import '../widgets/observe_action.dart';
import '../widgets/page_shell.dart';
import '../widgets/spec_table.dart';
import 'not_found_page.dart';

const String _backTitle = 'Sequence of Applications';

class SpecificationPage extends StatelessWidget {
  final String slug;
  const SpecificationPage({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    final entry = historyEntryFor(slug);
    if (entry == null) {
      return const PageShell(
        title: '404',
        crumbs: [Crumb('Home', Routes.home), Crumb(_backTitle, Routes.applicationsSequence), Crumb('404')],
        child: NotFoundBody(),
      );
    }
    final i = kHistory.indexOf(entry);
    final prev = kHistory[(i - 1 + kHistory.length) % kHistory.length];
    final next = kHistory[(i + 1) % kHistory.length];
    return PageShell(
      title: '${entry.display} specification',
      crumbs: [
        const Crumb('Home', Routes.home),
        const Crumb(_backTitle, Routes.applicationsSequence),
        Crumb('${entry.display} specification'),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeading(
            '${entry.display} specification',
            subtitle: '${entry.period} \u00B7 v${entry.version}-pre',
            size: 26,
          ),
          const SizedBox(height: 8),
          AppFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                txt('Period', size: 12, spacing: 3, weight: FontWeight.w700, color: AppColors.light),
                const SizedBox(height: 8),
                DurationScale(entry: entry),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DocView(blocks: _overview(entry)),
          SpecTable(head: const ['Field', 'Value'], rows: _identification(entry)),
          DocView(blocks: _details(entry)),
          const SizedBox(height: 20),
          Align(alignment: Alignment.centerLeft, child: const ObserveButton()),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 8,
            children: [
              RetroDesktopButton(('\u25C0  ${prev.name}').toUpperCase(),
                  onPressed: () => navigate(context, Routes.specification(prev.slug))),
              RetroDesktopButton((_backTitle).toUpperCase(), onPressed: () => navigate(context, Routes.applicationsSequence)),
              if (entry.productSlug != null)
                RetroDesktopButton(('${entry.name} digits').toUpperCase(),
                    onPressed: () => navigate(context, Routes.page(entry.productSlug!))),
              RetroDesktopButton(('${next.name}  \u25B6').toUpperCase(),
                  isDefaultAction: true, onPressed: () => navigate(context, Routes.specification(next.slug))),
            ],
          ),
        ],
      ),
    );
  }
}

List<DocBlock> _overview(HistoryEntry e) => [
      const HeadingBlock(2, '\u00A7 1. Overview'),
      ParagraphBlock([Span('${e.display} is a ${e.summary}.')]),
      const HeadingBlock(2, '\u00A7 2. Identification'),
    ];

List<SpecRow> _identification(HistoryEntry e) => [
      SpecRow('Title', e.name, keepCase: true),
      SpecRow('Mark', '${e.mark}  ${e.markLabel}'),
      SpecRow('Version', 'v${e.version}-pre'),
      SpecRow('Started', '${e.startYear}'),
      SpecRow('Period', '${e.period}  (${e.durationYears} ${e.durationYears == 1 ? 'year' : 'years'})'),
      SpecRow('Status', e.isActive ? 'Active' : 'Closed in ${e.lastYear}'),
    ];

List<DocBlock> _details(HistoryEntry e) => [
      const HeadingBlock(2, '\u00A7 3. Platforms'),
      BulletsBlock([
        for (final t in e.tags) [Span(t, bold: true)],
      ]),
      const HeadingBlock(2, '\u00A7 4. Years'),
      BulletsBlock([
        for (final y in historyYears.where(e.activeIn))
          [Span('$y', bold: true), Span(y == e.startYear ? '  started' : '  active')],
      ]),
    ];
