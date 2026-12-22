import 'package:flutter/widgets.dart';

import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/geometry_3d.dart';
import '../widgets/page_shell.dart';

class GeometryPage extends StatelessWidget {
  const GeometryPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        title: '3D GEOMETRY',
        crumbs: const [Crumb('Home', Routes.home), Crumb('3D GEOMETRY')],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeading('3D Geometry', subtitle: 'three_js \u00B7 panorama background, glass mosaic tetrahedron, floating links', size: 28),
            const SizedBox(height: 12),
            const AppFrame(
              padding: EdgeInsets.all(6),
              child: GeometryStage(key: ValueKey('geometry-page'), label: 'Geometry 3D', height: 420),
            ),
            const SizedBox(height: 12),
            AppFrame(
              child: txt(
                'The scene is rendered with three_js (WebGL on the web, ANGLE on desktop and mobile). '
                'The same stage is used on every application digits.',
                height: 1.55,
              ),
            ),
          ],
        ),
      );
}
