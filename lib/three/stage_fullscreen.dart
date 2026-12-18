import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../routes.dart';
import 'stage_view.dart';

Future<void> openStageFullscreen(BuildContext context, String label) {
  final nav = appNavigatorKey.currentState ?? Navigator.of(context);
  return nav.push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (_, __, ___) => _FullscreenStage(label: label),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _FullscreenStage extends StatelessWidget {
  final String label;
  const _FullscreenStage({required this.label});

  void _close(BuildContext context) => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) => Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            _close(context);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: ColoredBox(
          color: const Color(0xFF000000),
          child: Stack(
            children: [
              Positioned.fill(child: GeometryStage(label: label, fullscreen: true)),
              Positioned(
                top: 12,
                right: 12,
                child: PointerInterceptor(
                  child: GestureDetector(
                    onTap: () => _close(context),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xCC000000),
                          border: Border.all(color: const Color(0xCCFFFFFF), width: 1.5),
                        ),
                        child: const Text(
                          '\u2715  CLOSE (Esc)',
                          style: TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
