import 'package:flutter/widgets.dart';
import 'package:pattern_box/pattern_box.dart';

import '../widgets/term_search_bar.dart' show kMediumAquamarine, kWisteria;

class AppWebPattern extends StatelessWidget {
  final bool dark;
  const AppWebPattern({super.key, required this.dark});

  static const Color _clear = Color(0x00000000);

  Color _tone(double darken, double alpha) =>
      Color.lerp(dark ? kMediumAquamarine : kWisteria, const Color(0xFF000000), darken)!.withValues(alpha: alpha);

  @override
  Widget build(BuildContext context) => KeyedSubtree(
        key: ValueKey(dark),
        child: AnimatedPatternBuilder(
          repeat: true,
          patterBuiilder: (value) => PatternBoxWidget(
            pattern: WebMatrixPainter(repaint: true, gap: 24 + value * 6),
            patternGradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_tone(dark ? 0.30 : 0.20, 0.55), _tone(dark ? 0.45 : 0.35, 0.45)],
            ),
            backgroundGradient: const LinearGradient(colors: [_clear, _clear]),
            border: Border.all(color: _clear, width: 0),
            borderRadius: BorderRadius.zero,
          ),
        ),
      );
}
