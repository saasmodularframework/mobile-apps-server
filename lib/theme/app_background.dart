import 'package:bokeh_lava_gradient/bokeh_lava_gradient.dart';
import 'package:flutter/widgets.dart';

import '../app_state.dart';
import 'app_theme.dart';

/// Animated bokeh / lava gradient behind every page.
///
/// Light theme: light and dark purple blobs on a pale lavender base.
/// Dark theme: the package's dark3 palette (black base, deep teal and green
/// blobs) with its two oranges replaced by wheat.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  static const _lightColors = [
    Color(0xFFE6D9F5), // light purple
    Color(0xFFCDB4EA),
    Color(0xFFB491DB),
    Color(0xFF5B2A86), // dark purple
    Color(0xFF3E1B63),
    Color(0xFF9B6FCB),
    Color(0xFFE9DDF7),
  ];

  // dark3: #09353C #64AA74 #034753 #C15B2E #B14415 #C15B2E #B14415
  // The greens stay; both oranges become wheat (#F5DEB3) and a deeper wheat.
  static const _darkColors = [
    Color(0xFF09353C),
    Color(0xFF64AA74),
    Color(0xFF034753),
    Color(0xFFF5DEB3),
    Color(0xFFD8BD85),
    Color(0xFFF5DEB3),
    Color(0xFFD8BD85),
  ];

  /// Set to false to fall back to the plain retro background.
  static const bool enabled = true;

  /// The retro panels, grids and window chrome are untouched: the gradient is
  /// only a backdrop behind them. The solid [AppColors.ink] layer underneath
  /// is always painted first, so if the gradient ever fails to draw the page
  /// shows the original retro colour, never a blank grey.
  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: AppColors.ink),
          if (enabled)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: AppState.dark,
                    builder: (context, dark, _) => BokehLavaGradient(
                      key: ValueKey(dark),
                      baseColor: dark ? const Color(0xFF000000) : const Color(0xFFF1E8FA),
                      colors: dark ? _darkColors : _lightColors,
                      blobOpacity: dark ? 0.72 : 0.60,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      );
}
