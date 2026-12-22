import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../data/applications.dart';
import '../models/product.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../data/presentation.dart' show takeReturnToPresentation;
import '../widgets/async_body.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/db_image.dart';
import '../widgets/db_video.dart';
import '../widgets/geometry_3d.dart';
import '../widgets/gif_stack_carousel.dart';
import '../widgets/observe_action.dart';
import '../widgets/page_shell.dart';
import '../widgets/presentation_tab.dart';
import '../widgets/switch_steps.dart';
import '../widgets/switch_toast.dart';
import 'not_found_page.dart';

class _Data {
  final List<Product> all;
  final Product? product;
  final List<MediaRef> gifs, videos, jpgs;
  const _Data(this.all, this.product, this.gifs, this.videos, this.jpgs);
}

class SamplePage extends StatefulWidget {
  final String slug;
  const SamplePage({super.key, required this.slug});

  @override
  State<SamplePage> createState() => _SamplePageState();
}

class _SamplePageState extends State<SamplePage> {
  late Future<_Data> _future;
  late int _tab;

  static const _tabLabels = ['Overview', 'Presentation', 'Video', 'Database', 'Applications'];

  @override
  void initState() {
    super.initState();
    _tab = takeReturnToPresentation(widget.slug) ? 1 : 0;
    _future = _load();
  }

  Future<_Data> _load() async {
    final all = await Db.pages();
    final product = all.where((p) => p.slug == widget.slug).firstOrNull;
    if (product == null) return _Data(all, null, const [], const [], const []);
    return _Data(
      all,
      product,
      await Db.mediaFor(product.slug, 'gif'),
      await Db.mediaFor(product.slug, 'mp4'),
      await Db.mediaFor(product.slug, 'jpg'),
    );
  }

  Widget _tabContent(Product p, _Data d) => switch (_tab) {
        0 => _overview(p),
        1 => PresentationTab(slug: p.slug),
        2 => d.videos.isEmpty ? txt('No MP4 stored for this page.', color: AppColors.light) : DbVideo(media: d.videos.first),
        3 => _database(p, d),
        _ => _applications(p),
      };

  @override
  Widget build(BuildContext context) => PageShell(
        title: widget.slug.toUpperCase(),
        crumbs: [
          const Crumb('Home', Routes.home),
          const Crumb('About Mobile Application Server - Saas Products', Routes.about),
          Crumb(widget.slug.toUpperCase()),
        ],
        child: AsyncBody<_Data>(
          future: _future,
          builder: (context, d) {
            final p = d.product;
            if (p == null) return const NotFoundBody();
            final i = d.all.indexOf(p);
            final prev = d.all[(i - 1 + d.all.length) % d.all.length];
            final next = d.all[(i + 1) % d.all.length];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppHeading(p.display, subtitle: '${p.versionLabel}  ${p.copyright}', size: 28),
                Center(child: Wrap(spacing: 6, runSpacing: 6, children: [for (final t in p.tags) AppTag(t)])),
                const SizedBox(height: 16),
                AppFrame(
                  padding: const EdgeInsets.all(6),
                  child: SizedBox(height: 220, child: DbImage(d.jpgs.isEmpty ? p.heroId : d.jpgs.first.id)),
                ),
                const SizedBox(height: 16),
                GifStackCarousel(slug: p.slug),
                const SizedBox(height: 12),
                RetroDesktopTabBar(
                  tabs: [for (final t in _tabLabels) t.toUpperCase()],
                  selectedIndex: _tab,
                  onChanged: (index) {
                    if (index == _tab) return;
                    setState(() => _tab = index);
                    showSwitchToast(context, _tabLabels[index], detail: 'Switched to the ${_tabLabels[index]} tab');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          for (var i = 0; i < _tabLabels.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: SwitchStepIndicator(selected: i == _tab, color: switchAccent(_tabLabels[i])),
                              ),
                            ),
                        ]),
                        const SizedBox(height: 12),
                        KeyedSubtree(key: ValueKey('tab-$_tab-${p.slug}'), child: _tabContent(p, d)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    RetroDesktopButton(('\u25C0  ${prev.title}').toUpperCase(), onPressed: () => navigate(context, Routes.page(prev.slug))),
                    RetroDesktopButton(('${next.title}  \u25B6').toUpperCase(),
                        isDefaultAction: true, onPressed: () => navigate(context, Routes.page(next.slug))),
                  ],
                ),
              ],
            );
          },
        ),
      );

  Widget _overview(Product p) => AppFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            txt(p.summary, size: 16, weight: FontWeight.w700, color: AppColors.light, height: 1.4),
            const SizedBox(height: 12),
            for (final para in p.body.split('\n\n'))
              Padding(padding: const EdgeInsets.only(bottom: 10), child: txt(para, height: 1.55, color: AppColors.light)),
            const SizedBox(height: 6),
            Center(
              child: RetroDesktopButton(
                'DESCRIPTION',
                isDefaultAction: true,
                onPressed: () => navigate(context, Routes.description(p.slug)),
              ),
            ),
          ],
        ),
      );

  Widget _applications(Product p) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFrame(padding: const EdgeInsets.all(6), child: GeometryStage(key: ValueKey('geo-${p.slug}'), label: p.title, height: 220)),
          const SizedBox(height: 12),
          RetroDesktopCard(
            title: (isUtilityProduct(p.slug) ? 'Utility pages' : 'Applications').toUpperCase(),
            child: RetroDesktopWell(
              child: RetroDesktopList(
                children: [
                  for (final a in applicationsFor(p.slug))
                    AppTap(
                      onTap: () => navigate(context, Routes.application(p.slug, a.slug)),
                      child: RetroDesktopListTile(
                        title: (a.name).toUpperCase(),
                        subtitle: (a.blurb).toUpperCase(),
                        leading: const Icon(RetroDesktopGlyphs.fileText),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Align(alignment: Alignment.centerLeft, child: ObserveButton()),
        ],
      );

  Widget _database(Product p, _Data d) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                txt('STORED IN SQLITE', size: 11, spacing: 2, color: AppColors.light),
                const SizedBox(height: 10),
                txt(p.summary, size: 16, weight: FontWeight.w700, color: AppColors.light, height: 1.4),
                const SizedBox(height: 12),
                for (final para in p.body.split('\n\n'))
                  Padding(padding: const EdgeInsets.only(bottom: 10), child: txt(para, height: 1.55, color: AppColors.light)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RetroDesktopCard(
            title: ('Media rows on this page').toUpperCase(),
            child: RetroDesktopWell(
              child: RetroDesktopList(
                children: [
                  for (final m in [...d.jpgs, ...d.videos, ...d.gifs])
                    RetroDesktopListTile(
                      title: (m.name).toUpperCase(),
                      subtitle: ('${m.kind.toUpperCase()} \u00B7 ${m.sizeLabel} \u00B7 media #${m.id}').toUpperCase(),
                      leading: const Icon(RetroDesktopGlyphs.fileText),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
}

