import 'package:flutter/widgets.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';

class PageLoader extends StatelessWidget {
  final double size;
  final bool showLabel;
  const PageLoader({super.key, this.size = 72, this.showLabel = true});

  Widget _spiral() => const _CoreSpiral();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: FittedBox(child: _spiral()),
            ),
            if (showLabel) ...[
              const SizedBox(height: 14),
              txt('LOADING', size: 11, spacing: 5, color: AppColors.light),
            ],
          ],
        ),
      );
}

class _CoreSpiral extends StatelessWidget {
  const _CoreSpiral();

  @override
  Widget build(BuildContext context) => SpinKitCubeGrid(
        size: 72,
        duration: const Duration(milliseconds: 1200),
        itemBuilder: (context, index) => Image.asset(
          'assets/brand/favicon.png',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stack) => ColoredBox(color: AppColors.light),
        ),
      );
}
