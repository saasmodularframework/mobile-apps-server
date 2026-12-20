import 'package:flutter/widgets.dart';
import 'package:parallax_cards/parallax_cards.dart';

import '../data/glossary_images.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import 'page_shell.dart';

class SequenceImageCards extends StatelessWidget {
  const SequenceImageCards({super.key});

  @override
  Widget build(BuildContext context) => ParallaxCards(
        scrollDirection: Axis.horizontal,
        imagesList: kGlossaryImages,
        width: 230,
        height: 330,
        onTap: (_) => navigate(context, Routes.imageGlossary),
        overlays: [
          for (var n = 1; n <= kGlossaryImageCount; n++)
            Stack(children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0x00000000),
                        AppColors.navy.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                bottom: 12,
                child: txt(n.toString().padLeft(2, '0'),
                    size: 26, weight: FontWeight.w700, color: AppColors.light, keepCase: true),
              ),
            ]),
        ],
      );
}
