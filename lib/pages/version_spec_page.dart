import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../data/presentation.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/page_shell.dart';
import '../widgets/presentation_tab.dart' show openPresentationViewer;

const Color _kAccent = Color(0xFFFF9F1C);

class VersionSpecPage extends StatefulWidget {
  final String slug;
  final String version;
  const VersionSpecPage({super.key, required this.slug, required this.version});

  @override
  State<VersionSpecPage> createState() => _VersionSpecPageState();
}

class _VersionSpecPageState extends State<VersionSpecPage> {
  static const double _thumbW = 72, _gap = 10;

  final ScrollController _scroll = ScrollController();
  late final List<String> _versions = versionsFor(widget.slug);
  late String _version = _versions.contains(widget.version) ? widget.version : _versions.first;

  @override
  void initState() {
    super.initState();
    rememberVersion(widget.slug, _version);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(animate: false));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int get _index => _versions.indexOf(_version);

  void _reveal({bool animate = true}) {
    if (!_scroll.hasClients) return;
    final target = (_index * (_thumbW + _gap) - (_scroll.position.viewportDimension - _thumbW) / 2)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    if (animate) {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    } else {
      _scroll.jumpTo(target);
    }
  }

  void _select(String v) {
    if (v == _version) return;
    setState(() => _version = v);
    rememberVersion(widget.slug, v);
    _reveal();
  }

  void _step(int d) => _select(_versions[(_index + d + _versions.length) % _versions.length]);
  void _back() {
    markReturnToPresentation(widget.slug);
    navigate(context, Routes.page(widget.slug));
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 130, child: txt(k.toUpperCase(), size: 11, spacing: 1.6, color: AppColors.light)),
            Expanded(child: txt(v, height: 1.45, keepCase: true, color: AppColors.light)),
          ],
        ),
      );

  Widget _thumb(String v) {
    final selected = v == _version;
    return AppTap(
      onTap: () => _select(v),
      child: SizedBox(
        width: _thumbW,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: selected ? _kAccent : AppColors.light.withValues(alpha: 0.45), width: selected ? 3 : 1),
              ),
              child: AspectRatio(
                aspectRatio: 540 / 1170,
                child: Image.asset(
                  assetFor(widget.slug, v),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => const ColoredBox(color: Color(0xFF334155)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            txt('v$v', size: 11, weight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? _kAccent : AppColors.light, keepCase: true),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slug = widget.slug;
    final t = kTemplates[templateIndexFor(slug, _version)];
    final year = yearOf(slug, _version);

    return Focus(
      autofocus: true,
      onKeyEvent: (node, e) {
        if (e is! KeyDownEvent) return KeyEventResult.ignored;
        final k = e.logicalKey;
        if (k == LogicalKeyboardKey.arrowLeft) {
          _step(-1);
        } else if (k == LogicalKeyboardKey.arrowRight) {
          _step(1);
        } else if (k == LogicalKeyboardKey.escape) {
          _back();
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: PageShell(
        title: '${slug.toUpperCase()}  V$_version',
        crumbs: [
          const Crumb('Home', Routes.home),
          Crumb(slug.toUpperCase(), Routes.page(slug)),
          Crumb('Specification v$_version'),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeading('${slug.toUpperCase()} - v$_version', subtitle: 'Specification - $year', size: 26),
            Center(
              child: AppTap(
                onTap: () => openPresentationViewer(context, slug, _version),
                child: AppFrame(
                  padding: const EdgeInsets.all(6),
                  child: SizedBox(
                    height: 540,
                    child: AspectRatio(
                      aspectRatio: 540 / 1170,
                      child: Image.asset(
                        assetFor(slug, _version),
                        key: ValueKey('$slug-$_version'),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => ColoredBox(
                          color: const Color(0xFF334155),
                          child: Center(child: txt('missing ${assetFor(slug, _version)}', size: 10, align: TextAlign.center)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(child: txt('Click the picture to enlarge it.', size: 11, color: AppColors.light)),
            const SizedBox(height: 12),
            txt('ALL VERSIONS  (${_versions.length})', size: 11, spacing: 2, color: AppColors.light),
            const SizedBox(height: 6),
            AppFrame(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: SizedBox(
                height: _thumbW * 1170 / 540 + 28,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad},
                  ),
                  child: ListView.separated(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    itemCount: _versions.length,
                    separatorBuilder: (context, i) => const SizedBox(width: _gap),
                    itemBuilder: (context, i) => _thumb(_versions[i]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  txt('SPECIFICATION', size: 11, spacing: 2, color: AppColors.light),
                  const SizedBox(height: 10),
                  _row('Application', slug),
                  _row('Version', '$_version  (major ${majorOf(_version)}, release ${minorOf(_version)})'),
                  _row('Year', '$year  (year ${majorOf(_version)} of ${yearsFor(slug)} of development)'),
                  _row('Template', t.name),
                  _row('Screens', t.screens),
                  _row('IDE', kPlatforms.join(', ')),
                  _row('Versions', _versions.join(', ')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                RetroDesktopButton('\u25C0', onPressed: () => _step(-1)),
                RetroDesktopButton('PRESENTATION', onPressed: _back),
                RetroDesktopButton('\u25B6', isDefaultAction: true, onPressed: () => _step(1)),
              ],
            ),
            const SizedBox(height: 8),
            Center(child: txt('Left/right arrows change version - Esc back to the presentation', size: 11, color: AppColors.light)),
          ],
        ),
      ),
    );
  }
}
