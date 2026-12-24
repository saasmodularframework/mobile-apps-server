import 'package:flutter/widgets.dart';
import '../data/glossary_images.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/glossary_term_bars.dart';
import '../widgets/page_shell.dart';
import '../widgets/parallax_frame.dart';

const String imageGlossaryTitle = 'Image Glossary';
const _heights = <double>[300, 400, 340, 460, 320, 380, 280];
const _widthFactors = <double>[1.0, 0.78, 0.9, 0.64, 1.0, 0.72, 0.86];
const _alignments = <Alignment>[
  Alignment.center,
  Alignment.centerLeft,
  Alignment.centerRight,
  Alignment.centerLeft,
  Alignment.center,
  Alignment.centerRight,
  Alignment.centerLeft,
];

class ImageGlossaryPage extends StatelessWidget {
  const ImageGlossaryPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        title: imageGlossaryTitle,
        crumbs: const [
          Crumb('Home', Routes.home),
          Crumb(imageGlossaryTitle),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeading(imageGlossaryTitle, subtitle: '$kGlossaryImageCount images', size: 28),
            const SizedBox(height: 16),
            for (var i = 0; i < kGlossaryImageCount; i++) ...[
              Align(
                alignment: _alignments[i % _alignments.length],
                child: FractionallySizedBox(
                  widthFactor: _widthFactors[i % _widthFactors.length],
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  ParallaxFrame(
                    image: AssetImage(glossaryImagePath(i + 1)),
                    height: _heights[i % _heights.length],
                    borderRadius: BorderRadius.circular(12),
                    overscan: 1.8 + (i % 3) * 0.2, 
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            txt((i + 1).toString().padLeft(2, '0'),
                                size: 22, weight: FontWeight.w700, color: AppColors.light, keepCase: true),
                            if (glossaryTitle(i) != null)
                              txt(glossaryTitle(i)!, size: 15, weight: FontWeight.w700, color: AppColors.light, keepCase: true),
                            const SizedBox(height: 4),
                            txt(kGlossaryNote, size: 12, color: AppColors.light, keepCase: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GlossaryTermBars(index: i),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
          ],
        ),
      );
}
