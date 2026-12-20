import 'package:flutter/widgets.dart';
import 'package:step_progress_indicator/step_progress_indicator.dart';

class SwitchStepIndicator extends StatelessWidget {
  static const int totalSteps = 10;

  final bool selected;
  final Color color;
  const SwitchStepIndicator({super.key, required this.selected, required this.color});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(end: selected ? totalSteps.toDouble() : 0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        builder: (context, value, _) => StepProgressIndicator(
          totalSteps: totalSteps,
          currentStep: value.round(),
          size: 6,
          padding: 1.5,
          selectedColor: color,
          unselectedColor: color.withValues(alpha: 0.22),
        ),
      );
}
