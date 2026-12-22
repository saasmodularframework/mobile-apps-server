import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../data/applications.dart';
import '../models/product.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/async_body.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/geometry_3d.dart';
import '../widgets/observe_action.dart';
import '../widgets/page_shell.dart';
import 'not_found_page.dart';

class ApplicationPage extends StatefulWidget {
  final String slug, appSlug;
  const ApplicationPage({super.key, required this.slug, required this.appSlug});

  @override
  State<ApplicationPage> createState() => _ApplicationPageState();
}

class _ApplicationPageState extends State<ApplicationPage> {
  late final Future<Product?> _future = _load();

  Future<Product?> _load() async =>
      (await Db.pages()).where((p) => p.slug == widget.slug).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final entries = applicationsFor(widget.slug);
    final entry = applicationFor(widget.slug, widget.appSlug);
    return PageShell(
      title: (entry?.name ?? widget.appSlug).toUpperCase(),
      crumbs: [
        const Crumb('Home', Routes.home),
        const Crumb('About Mobile Application Services - Saas Products', Routes.about),
        Crumb(widget.slug.toUpperCase(), Routes.page(widget.slug)),
        Crumb((entry?.name ?? widget.appSlug).toUpperCase()),
      ],
      child: AsyncBody<Product?>(
        future: _future,
        builder: (context, p) {
          if (p == null || entry == null) return const NotFoundBody();
          final i = entries.indexOf(entry);
          final prev = entries[(i - 1 + entries.length) % entries.length];
          final next = entries[(i + 1) % entries.length];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHeading(entry.name, subtitle: '${p.display}  ${p.versionLabel}', size: 26),
              const SizedBox(height: 16),
              AppFrame(
                padding: const EdgeInsets.all(6),
                child: GeometryStage(key: ValueKey('geo-${p.slug}-${entry.slug}'), label: entry.name, height: 520),
              ),
              const SizedBox(height: 16),
              AppFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    txt(entry.blurb, size: 16, weight: FontWeight.w700, color: AppColors.light, height: 1.4),
                    const SizedBox(height: 10),
                    txt('${p.title} \u00B7 ${entry.name}. ${p.summary}.', height: 1.55),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Align(alignment: Alignment.centerLeft, child: const ObserveButton()),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  RetroDesktopButton(('\u25C0  ${prev.name}').toUpperCase(),
                      onPressed: () => navigate(context, Routes.application(p.slug, prev.slug))),
                  RetroDesktopButton(('Back to ${p.title}').toUpperCase(),
                      onPressed: () => navigate(context, Routes.page(p.slug))),
                  RetroDesktopButton(('${next.name}  \u25B6').toUpperCase(),
                      isDefaultAction: true,
                      onPressed: () => navigate(context, Routes.application(p.slug, next.slug))),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
