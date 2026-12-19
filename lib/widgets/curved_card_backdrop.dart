import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import 'uneven_curved_nav_bar.dart';

class CurvedCardScope extends InheritedWidget {
  const CurvedCardScope({super.key, required super.child});

  static bool active(BuildContext context) =>
      context.getElementForInheritedWidgetOfExactType<CurvedCardScope>() != null;

  @override
  bool updateShouldNotify(CurvedCardScope oldWidget) => false;
}

class CurvedCardBackdrop extends StatelessWidget {

  final String? label;
  const CurvedCardBackdrop({super.key, this.label});

  static const double _w = 360, _h = 75; 

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ValueListenableBuilder<bool>(
          valueListenable: AppState.dark,
          builder: (context, dark, _) {
            final bar = dark ? const Color(0xFFFF8A73) : const Color(0xFFB8693A);
            final button = dark ? const Color(0xFFF5DEB3) : const Color(0xFFFF7F6B);
            final text = label;
            return Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                widthFactor: 1,
                heightFactor: 0.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.fill,
                      child: SizedBox(
                        width: _w,
                        height: _h,
         
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(size: const Size(_w, _h)),
                          child: UnevenCurvedNavigationBar(
                            key: ValueKey(dark),
                            index: 0,
                            height: _h,
                            items: const [CurvedNavigationBarItem(child: SizedBox(width: 22, height: 22))],
                            color: bar.withValues(alpha: 0.40),
                            buttonBackgroundColor: button.withValues(alpha: 0.60),
                            backgroundColor: const Color(0x00000000),
                            letIndexChange: (_) => false,
                          ),
                        ),
                      ),
                    ),
                    if (text != null && text.isNotEmpty)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 5, left: 8, right: 8),
                          child: Text(
                            text.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: AppColors.light.withValues(alpha: 0.85),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}
