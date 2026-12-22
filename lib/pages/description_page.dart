import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:scroll_to_word/scroll_to_word.dart';

import '../data/description_text.dart';
import '../models/product.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/async_body.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/page_shell.dart';
import 'not_found_page.dart';

class DescriptionPage extends StatefulWidget {
  final String slug;
  const DescriptionPage({super.key, required this.slug});

  @override
  State<DescriptionPage> createState() => _DescriptionPageState();
}

class _DescriptionPageState extends State<DescriptionPage> {
  late final Future<List<Product>> _all = Db.pages();
  late final DescriptionDoc _doc = buildDescription(widget.slug);
  ScrollToWordController? _controller;
  int _active = 0;

  void _jump(int index) {
    final s = _doc.sections[index];
    setState(() => _active = index);
    _controller?.scrollToWord(s.start, s.end);
  }

  @override
  Widget build(BuildContext context) => PageShell(
        title: '${widget.slug.toUpperCase()}  DESCRIPTION',
        crumbs: [
          const Crumb('Home', Routes.home),
          Crumb(widget.slug.toUpperCase(), Routes.page(widget.slug)),
          const Crumb('Description'),
        ],
        child: AsyncBody<List<Product>>(
          future: _all,
          builder: (context, all) {
            final matches = all.where((p) => p.slug == widget.slug);
            if (matches.isEmpty) return const NotFoundBody();
            final p = matches.first;
            final base = DefaultTextStyle.of(context).style;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppHeading(
                  '${p.display} - Description',
                  subtitle: 'mobile application development',
                  size: 26,
                ),
                AppFrame(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      txt('DIRECT TO', size: 11, spacing: 2, color: AppColors.light),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < _doc.sections.length; i++)
                            AppTap(
                              onTap: () => _jump(i),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: i == _active ? AppColors.light : AppColors.navy,
                                  border: Border.all(color: AppColors.light, width: 1),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  child: txt(
                                    '${_doc.sections[i].database} - ${_doc.sections[i].kind}',
                                    size: 11,
                                    spacing: 1.2,
                                    weight: FontWeight.w700,
                                    color: i == _active ? AppColors.navy : AppColors.light,
                                    keepCase: true,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppFrame(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    height: 640,
                    child: ScrollToWord(
                      scrollableData: _doc.text,
                      nonHighlightedWordStyle: base.copyWith(fontSize: 14, height: 1.6, color: AppColors.light),
                      highlightedWordStyle: base.copyWith(
                        fontSize: 15,
                        height: 1.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.light,
                        backgroundColor: AppColors.light.withValues(alpha: 0.22),
                      ),
                      durationOfScroll: const Duration(milliseconds: 700),
                      onScrollerCreated: (c) => _controller = c,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    RetroDesktopButton('OVERVIEW', isDefaultAction: true, onPressed: () => navigate(context, Routes.page(widget.slug))),
                  ],
                ),
              ],
            );
          },
        ),
      );
}
