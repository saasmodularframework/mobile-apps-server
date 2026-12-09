import 'package:flutter/widgets.dart';

import 'route_paths.dart';

export 'route_paths.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void navigate(BuildContext context, String route) {
  final nav = appNavigatorKey.currentState ?? Navigator.of(context);
  var current = '';
  nav.popUntil((r) {
    current = r.settings.name ?? '';
    return true;
  });
  if (current == route) return;
  if (route == Routes.home) {
    nav.pushNamedAndRemoveUntil(Routes.home, (_) => false);
  } else {
    nav.pushNamedAndRemoveUntil(route, (r) => r.isFirst);
  }
}
