import 'package:flutter/widgets.dart';
import 'package:metal_shader_fx/metal_shader_fx.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../app_state.dart';
import '../models/product.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/async_body.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/db_image.dart';
import '../widgets/jpg_carousel.dart';
import '../widgets/page_shell.dart';

Color _buttonColor(bool isDark) =>
    isDark ? const Color(0xFF94A3B8) : const Color(0xFF8E8A7A);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<List<Product>> _pages = Db.pages();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: AppState.dark,
        builder: (context, isDark, _) {
          final btnColor = _buttonColor(isDark);

          return PageShell(
            title: 'SaaS Products',
            crumbs: const [Crumb('Home')],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppHeading(
                  'SaaS Products',
                  subtitle:
                      'Software & machine learning engineering [virtual & augmented reality in 2D/3D]',
                  size: 30,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: MetallicBorderButton(
                          key: ValueKey(btnColor),
                          text: 'About SaaS Products',
                          color: btnColor,
                          material: const MetalMaterialConfig.brushedSteel(),
                          onPressed: () => navigate(context, Routes.about),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: MetallicBorderButton(
                          key: ValueKey(btnColor),
                          text: 'Services',
                          color: btnColor,
                          material: const MetalMaterialConfig.brushedSteel(),
                          onPressed: () => navigate(context, Routes.services),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: MetallicBorderButton(
                          key: ValueKey(btnColor),
                          text: 'Case Studies',
                          color: btnColor,
                          material: const MetalMaterialConfig.brushedSteel(),
                          onPressed: () =>
                              navigate(context, Routes.caseStudies),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: MetallicBorderButton(
                          key: ValueKey(btnColor),
                          text: 'Open Archive',
                          color: btnColor,
                          material: const MetalMaterialConfig.brushedSteel(),
                          onPressed: () => navigate(context, Routes.library),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const JpgCarousel(),
                const AppHeading('Overview', size: 20),
                AsyncBody<List<Product>>(
                  future: _pages,
                  builder: (context, pages) => Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final p in pages)
                        _ProductCard(p, buttonColor: btnColor),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final Color buttonColor;
  const _ProductCard(this.product, {required this.buttonColor});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 250,
        child: AppRoundedTile(
          header: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: SizedBox(
              height: 130,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: DbImage(product.heroId, cacheWidth: 500),
              ),
            ),
          ),
          title: txt(
            product.display,
            size: 13,
            weight: FontWeight.w700,
            spacing: 1.5,
            color: AppColors.light,
            maxLines: 2,
          ),
          subtitle: txt(
            'PAGE ${product.position + 1} / 50',
            size: 10,
            spacing: 2,
          ),
          children: [
            txt(
              '${product.versionLabel}  ${product.copyright}',
              size: 11,
              spacing: 1,
            ),
            const SizedBox(height: 10),
            MetallicBorderButton(
              key: ValueKey(buttonColor),
              text: 'overview',
              color: buttonColor,
              material: const MetalMaterialConfig(
                roughness: 0.10,
                f0: 0.92,
                filmThickness: 0.5,
                anisotropy: 0.4,
                brushAngle: 1.57,
              ),
              onPressed: () => navigate(context, Routes.page(product.slug)),
            ),
          ],
        ),
      );
}