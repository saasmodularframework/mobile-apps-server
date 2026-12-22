import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../data/products_seed.dart';
import '../models/product.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/async_body.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/db_image.dart';
import '../widgets/gif_stack_carousel.dart';
import '../widgets/page_shell.dart';
import '../widgets/term_search_bar.dart';

class AboutSaasProductsPage extends StatefulWidget {
  const AboutSaasProductsPage({super.key});

  @override
  State<AboutSaasProductsPage> createState() => _AboutSaasProductsPageState();
}

class _AboutSaasProductsPageState extends State<AboutSaasProductsPage> {
  late final Future<List<Product>> _pages = Db.pages();
  String _query = '';
  List<String> _terms = const [];

  bool _matches(Product p) {
    final q = _query.trim().toLowerCase();
    final byText = q.isEmpty ||
        p.display.toLowerCase().contains(q) ||
        p.title.toLowerCase().contains(q) ||
        p.tags.any((t) => t.toLowerCase().contains(q));
    final byTerms = _terms.isEmpty || p.tags.any(_terms.contains);
    return byText && byTerms;
  }

  @override
  Widget build(BuildContext context) => PageShell(
        title: 'About Mobile Application Services - Saas Products',
        crumbs: const [Crumb('Home', Routes.home), Crumb('About Mobile Application Services - Saas Products')],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeading(
              'About Mobile Application Services - Saas Products',
              subtitle: 'The details about software & machine learning engineering [virtual & augmented reality in 2D/3D]',
              size: 28,
            ),
            const GifStackCarousel(),
            const SizedBox(height: 12),
            AsyncBody<List<Product>>(
              future: _pages,
              builder: (context, pages) {
                final terms = {for (final p in pages) ...p.tags}.toList()..sort();
                final suggestions = [for (final p in pages) p.display, ...terms];
                final originals = pages.take(kOriginalProducts).where(_matches).toList();
                final samples = pages.skip(kOriginalProducts).where(_matches).toList();
                final filtering = _query.trim().isNotEmpty || _terms.isNotEmpty;
                return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TermSearchBar(
                    key: const ValueKey('term-search'),
                    terms: terms,
                    suggestions: suggestions,
                    onQueryChanged: (q) => setState(() => _query = q),
                    onTermsChanged: (t) => setState(() => _terms = t),
                  ),
                  const SizedBox(height: 12),
                  if (filtering)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: txt('${originals.length + samples.length} of ${pages.length} digits match', size: 12),
                    ),
                  for (final p in originals) _ProductRow(p),
                  AppHeading('Sample modules', subtitle: '${samples.length} digits from the same database', size: 20),
                  AppFrame(
                    child: RetroDesktopWell(
                      child: RetroDesktopList(
                        children: [
                          for (final p in samples)
                            RetroDesktopListTile(
                              title: (p.display).toUpperCase(),
                              subtitle: ('${p.versionLabel}  ${p.copyright}  \u00B7  ${p.tags.join(' ')}').toUpperCase(),
                              leading: const Icon(RetroDesktopGlyphs.fileText),
                              onPressed: () => navigate(context, Routes.page(p.slug)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
              },
            ),
          ],
        ),
      );
}

class _ProductRow extends StatelessWidget {
  final Product product;
  const _ProductRow(this.product);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AppTap(
          onTap: () => navigate(context, Routes.page(product.slug)),
          child: IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Container(
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.burgundy,
                  border: Border.all(color: AppColors.light, width: 2),
                ),
                child: const Center(child: Icon(RetroDesktopGlyphs.fileText, color: AppColors.paper, size: 22)),
              ),
              Expanded(
                child: AppFrame(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 120, height: 84, child: DbImage(product.heroId, cacheWidth: 300)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            txt(product.display, size: 15, weight: FontWeight.w700, spacing: 2, color: AppColors.light),
                            const SizedBox(height: 2),
                            txt('${product.versionLabel}  ${product.copyright}', size: 11.5, spacing: 1),
                            const SizedBox(height: 8),
                            Wrap(spacing: 6, runSpacing: 6, children: [for (final t in product.tags) AppTag(t)]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ),
        ),
      );
}

