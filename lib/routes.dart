import 'package:flutter/widgets.dart';

import 'route_paths.dart';

export 'route_paths.dart';

void navigate(BuildContext context, String route) {
  final nav = Navigator.of(context);
  if (ModalRoute.of(context)?.settings.name == route) return;
  if (route == Routes.home) {
    nav.pushNamedAndRemoveUntil(Routes.home, (_) => false);
  } else {
    nav.pushNamedAndRemoveUntil(route, (r) => r.isFirst);
  }
}
