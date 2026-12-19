import 'package:bokeh_lava_gradient/bokeh_lava_gradient.dart';
import 'package:flutter/widgets.dart';

import '../app_state.dart';
import 'app_theme.dart';
import 'kaleidoscope_pattern.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  static const _lightColors = [
    Color(0xFFE6D9F5),
    Color(0xFFCDB4EA),
    Color(0xFFB491DB),
    Color(0xFF5B2A86), 
    Color(0xFF3E1B63),
    Color(0xFF9B6FCB),
    Color(0xFFE9DDF7),
  ];

  static const _darkColors = [
    Color(0xFF09353C),
    Color(0xFF64AA74),
    Color(0xFF034753),
    Color(0xFFF5DEB3),
    Color(0xFFD8BD85),
    Color(0xFFF5DEB3),
    Color(0xFFD8BD85),
  ];

  static const bool enabled = true;

  static const bool patternEnabled = true;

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
          if (patternEnabled)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: AppState.dark,
                    builder: (context, dark, _) => AppKaleidoscopePattern(dark: dark),
                  ),
                ),
              ),
            ),
          child,
        ],
      );
}
