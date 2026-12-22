import 'dart:math' as math;

import 'package:advanced_graphview/graph_node.dart';
import 'package:advanced_graphview/widgets/game_screen_widget.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../data/presentation.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../theme/app_widgets.dart';
import 'page_shell.dart';

const Color _kAccent = Color(0xFFFF9F1C);
const Color _kGrey = Color(0xFF8A8F98); 

class _VNode extends GraphNode {
  @override
  final String id;
  final String label;
  final int level;
  @override
  final List<GraphNode> graphNodes;

  _VNode(this.id, this.label, this.level, this.graphNodes);
}

_VNode _tree(String slug) {
  final majors = <GraphNode>[];
  for (var m = 1; m <= yearsFor(slug); m++) {
    final minors = <GraphNode>[
      for (final v in kVersions)
        if (majorOf(v) == m) _VNode('v$v', 'v$v', 2, <GraphNode>[]),
    ];
    majors.add(_VNode('m$m', 'v$m.x', 1, minors));
  }
  return _VNode('root', slug, 0, majors);
}

class PresentationTab extends StatefulWidget {
  final String slug;
  const PresentationTab({super.key, required this.slug});

  @override
  State<PresentationTab> createState() => _PresentationTabState();
}

class _PresentationTabState extends State<PresentationTab> {
  late final _VNode _root = _tree(widget.slug);
  bool _ready = false, _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _precache();
  }

  Future<void> _precache() async {
    final assets = {for (final v in versionsFor(widget.slug)) assetFor(widget.slug, v)};
    final loads = [for (final a in assets) precacheImage(AssetImage(a), context, onError: (e, s) {})];
    await Future.wait(loads);
    if (mounted) setState(() => _ready = true);
  }

  void _openVersion(String version) => openPresentationViewer(context, widget.slug, version);

  Widget _node(_VNode n) {
    final color = switch (n.level) {
      0 => _kAccent,
      1 => const Color(0xFF38BDF8),
      _ => const Color(0xFF52D681),
    };
    final size = n.level == 0 ? 92.0 : (n.level == 1 ? 78.0 : 64.0);
    final String? asset = switch (n.level) {
      0 => null,
      1 => assetFor(widget.slug, '${n.id.substring(1)}.1'),
      _ => assetFor(widget.slug, n.id.substring(1)),
    };
    return SizedBox(
      width: 96,
      height: 96,
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.18),
            border: Border.all(color: color, width: 3),
            image: asset == null
                ? null
                : DecorationImage(image: AssetImage(asset), fit: BoxFit.cover, alignment: Alignment.topCenter, onError: (e, s) {}),
          ),
          alignment: asset == null ? Alignment.center : Alignment.bottomCenter,
          child: asset == null
              ? Text('APP', style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700, decoration: TextDecoration.none))
              : DecoratedBox(
                  decoration: const BoxDecoration(color: Color(0xCC0B1220)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    child: Text(n.label,
                        style: TextStyle(color: color, fontSize: n.level == 2 ? 11 : 13, fontWeight: FontWeight.w700, decoration: TextDecoration.none)),
                  ),
                ),
        ),
      ),
    );
  }

  void _onNodeTap(GraphNode node) {
    if (node is! _VNode || node.level == 0) return;
    _openVersion(node.level == 1 ? '${node.id.substring(1)}.1' : node.id.substring(1));
  }

  @override
  Widget build(BuildContext context) {
    final slug = widget.slug;
    final years = yearsFor(slug);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              txt('PRESENTATION', size: 11, spacing: 2, color: AppColors.light),
              const SizedBox(height: 8),
              txt(
                '$years ${years == 1 ? 'year' : 'years'} of development: one mobile application template per year '
                '(versions ${versionsFor(slug).first} to ${versionsFor(slug).last}). Drag the 3D stage or use the arrows to turn it, '
                'hover a picture for the buttons, click it for its specification, or use the enlarge button.',
                height: 1.5,
                color: AppColors.light,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        txt('VERSION GRAPH', size: 11, spacing: 2, color: AppColors.light),
        const SizedBox(height: 6),
        AppFrame(
          padding: const EdgeInsets.all(4),
          child: SizedBox(
            height: 340,
            child: !_ready
                ? Center(child: txt('Loading pictures...', size: 11, color: AppColors.light))
                : AdvancedGraphviewWidget<_VNode>(
              nodePadding: 26,
              nodeSize: 96,
              graphNode: _root,
              backgroundColor: const Color(0xFF0B1220),
              pixelRatio: 2,
              builder: _node,
              onNodeTap: _onNodeTap,
              onDrawLine: (a, b) => Paint()
                ..color = const Color(0xFF64748B)
                ..strokeWidth = 2,
            ),
          ),
        ),
        const SizedBox(height: 4),
        txt('Tap a node to open that version.', size: 11, color: AppColors.light),
        const SizedBox(height: 16),
        txt('TEMPLATES BY YEAR', size: 11, spacing: 2, color: AppColors.light),
        const SizedBox(height: 8),
        _Ring(slug: slug, versions: yearVersionsFor(slug), initial: lastVersionOf(slug), onEnlarge: _openVersion),
        const SizedBox(height: 12),
        txt(
          'Keyboard: left/right arrows turn the stage, 1 overview, 2 or Enter specification, '
          'Space enlarge. The button panel closes only with its \u00D7.',
          size: 11,
          height: 1.5,
          color: AppColors.light,
        ),
      ],
    );
  }
}

class _Ring extends StatefulWidget {
  final String slug;
  final List<String> versions;
  final String? initial;
  final void Function(String version) onEnlarge;
  const _Ring({required this.slug, required this.versions, required this.onEnlarge, this.initial});

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  double _angle = 0, _from = 0, _to = 0;

  int get _n => widget.versions.length;
  double get _step => 2 * math.pi / _n;
  int get _front => ((-_angle / _step).round() % _n + _n) % _n;

  @override
  void initState() {
    super.initState();
    final last = widget.initial;
    final idx = last == null ? -1 : widget.versions.indexWhere((v) => majorOf(v) == majorOf(last));
    if (idx > 0) _angle = _from = _to = -idx * _step;
    _c.addListener(() => setState(() => _angle = _from + (_to - _from) * Curves.easeOutCubic.transform(_c.value)));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _animateTo(double to) {
    _from = _angle;
    _to = to;
    _c.forward(from: 0);
  }

  void _turn(int delta) => _animateTo(-((-_angle / _step).round() + delta) * _step);

  @override
  Widget build(BuildContext context) {
    final n = _n;
    return Focus(
      onKeyEvent: (node, e) {
        if (e is! KeyDownEvent) return KeyEventResult.ignored;
        if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
          _turn(1);
        } else if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _turn(-1);
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFrame(
            padding: const EdgeInsets.all(4),
            child: SizedBox(
              height: 480,
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final radius = math.min(box.maxWidth * 0.32, 240.0);
                    final slots = [
                      for (var i = 0; i < n; i++) (i, math.cos(_angle + i * _step)),
                    ]..sort((a, b) => a.$2.compareTo(b.$2)); 
                    return GestureDetector(
                      onHorizontalDragUpdate: (d) {
                        _c.stop();
                        setState(() => _angle += d.delta.dx / 120);
                      },
                      onHorizontalDragEnd: (_) => _animateTo(-((-_angle / _step).round()) * _step),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.asset(
                              kPanoramaAsset,
                              fit: BoxFit.cover,
                              alignment: Alignment(math.sin(_angle * 0.6), 0),
                              errorBuilder: (context, error, stack) => const ColoredBox(color: Color(0xFF0B1220)),
                            ),
                          ),
                          const Positioned.fill(child: ColoredBox(color: Color(0x33000000))),
                          for (final (i, z) in slots)
                            Align(
                              child: Transform.translate(
                                offset: Offset(math.sin(_angle + i * _step) * radius, 0),
                                child: Transform.scale(
                                  scale: 0.62 + 0.38 * (z + 1) / 2,
                                  child: Opacity(
                                    opacity: 0.45 + 0.55 * (z + 1) / 2,
                                    child: IgnorePointer(
                                      ignoring: z < 0.2, 
                                      child: _VersionCard(
                                        key: ValueKey(widget.versions[i]),
                                        slug: widget.slug,
                                        version: widget.versions[i],
                                        onEnlarge: () => widget.onEnlarge(widget.versions[i]),
                                        onStep: _turn,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              RetroDesktopButton('\u25C0', onPressed: () => _turn(-1)),
              txt('v${widget.versions[_front]}  (${_front + 1} / $n)', size: 12, color: AppColors.light, keepCase: true),
              RetroDesktopButton('\u25B6', onPressed: () => _turn(1)),
            ],
          ),
        ],
      ),
    );
  }
}

class _VersionCard extends StatefulWidget {
  final String slug;
  final String version;
  final VoidCallback onEnlarge;
  final ValueChanged<int> onStep;
  const _VersionCard({super.key, required this.slug, required this.version, required this.onEnlarge, required this.onStep});

  @override
  State<_VersionCard> createState() => _VersionCardState();
}

class _VersionCardState extends State<_VersionCard> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!mounted) return;
      setState(() {
        _focused = _focus.hasFocus;
        if (_focused) _open = true;
      });
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _overview() => navigate(context, Routes.page(widget.slug));
  void _specification() => navigate(context, Routes.versionSpec(widget.slug, widget.version));

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.digit1 || k == LogicalKeyboardKey.numpad1) {
      _overview();
    } else if (k == LogicalKeyboardKey.digit2 || k == LogicalKeyboardKey.numpad2 || k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter) {
      _specification();
    } else if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.keyE) {
      widget.onEnlarge();
    } else if (k == LogicalKeyboardKey.arrowRight) {
      widget.onStep(1);
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      widget.onStep(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _button(String label, VoidCallback onTap) => AppTap(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.navy, border: Border.all(color: AppColors.light, width: 1)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Center(child: txt(label, size: 10.5, spacing: 1.4, weight: FontWeight.w700, color: AppColors.light)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final showTip = _open;
    final asset = assetFor(widget.slug, widget.version);
    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _open = true),
        child: GestureDetector(
          onTap: () {
            _focus.requestFocus();
            _specification();
          },
          child: SizedBox(
            width: 200,
            child: AspectRatio(
              aspectRatio: 540 / 1170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _focused ? _kAccent : AppColors.light.withValues(alpha: 0.5), width: _focused ? 3 : 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        asset,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => ColoredBox(
                          color: const Color(0xFF334155),
                          child: Center(child: txt('missing $asset', size: 10, align: TextAlign.center)),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(color: Color(0xCC0B1220)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        child: txt('v${widget.version} - ${yearOf(widget.slug, widget.version)}', size: 11, weight: FontWeight.w700, color: AppColors.light, keepCase: true),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: AppTap(
                      onTap: widget.onEnlarge,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(color: Color(0xCC0B1220)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          child: txt('\u2922', size: 18, color: AppColors.light, keepCase: true),
                        ),
                      ),
                    ),
                  ),
                  if (showTip)
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: const Color(0xF20B1220), border: Border.all(color: _kGrey, width: 4)),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(children: [
                                Expanded(child: txt('v${widget.version}', size: 11, weight: FontWeight.w700, color: _kAccent, keepCase: true)),
                                AppTap(
                                  onTap: () => setState(() => _open = false),
                                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: txt('\u00D7', size: 18, color: AppColors.light, keepCase: true)),
                                ),
                              ]),
                              const SizedBox(height: 4),
                              _button('1  OVERVIEW', _overview),
                              const SizedBox(height: 6),
                              _button('2  SPECIFICATION', _specification),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> openPresentationViewer(BuildContext context, String slug, String version) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close the enlarged presentation',
      barrierColor: const Color(0xE6000000),
      transitionDuration: Duration.zero,
      pageBuilder: (dialogContext, a, b) => _Viewer(slug: slug, version: version, pageContext: context),
    );

class _Viewer extends StatefulWidget {
  final String slug;
  final String version;
  final BuildContext pageContext;
  const _Viewer({required this.slug, required this.version, required this.pageContext});

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final List<String> _versions = versionsFor(widget.slug);
  late int _i = _versions.contains(widget.version) ? _versions.indexOf(widget.version) : 0;

  String get _v => _versions[_i];

  void _step(int d) => setState(() => _i = (_i + d + _versions.length) % _versions.length);
  void _close() => Navigator.of(context).pop();

  void _go(String route) {
    final target = widget.pageContext;
    Navigator.of(context).pop();
    if (target.mounted) navigate(target, route);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.escape) {
      _close();
    } else if (k == LogicalKeyboardKey.arrowRight) {
      _step(1);
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      _step(-1);
    } else if (k == LogicalKeyboardKey.digit1 || k == LogicalKeyboardKey.numpad1) {
      _go(Routes.page(widget.slug));
    } else if (k == LogicalKeyboardKey.digit2 || k == LogicalKeyboardKey.numpad2 || k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter) {
      _go(Routes.versionSpec(widget.slug, _v));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(
                  child: txt('${widget.slug.toUpperCase()}  -  V$_v  -  ${yearOf(widget.slug, _v)}', size: 14, spacing: 2, weight: FontWeight.w700, color: AppColors.light, keepCase: true),
                ),
                RetroDesktopButton('CLOSE  \u00D7', onPressed: _close),
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _go(Routes.versionSpec(widget.slug, _v)),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Image.asset(assetFor(widget.slug, _v), fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  RetroDesktopButton('\u25C0', onPressed: () => _step(-1)),
                  RetroDesktopButton('1  OVERVIEW', onPressed: () => _go(Routes.page(widget.slug))),
                  RetroDesktopButton('2  SPECIFICATION', isDefaultAction: true, onPressed: () => _go(Routes.versionSpec(widget.slug, _v))),
                  RetroDesktopButton('\u25B6', onPressed: () => _step(1)),
                ],
              ),
              const SizedBox(height: 6),
              Center(child: txt('Left/right arrows change version - 1 overview - 2 or Enter specification - Esc close', size: 11)),
            ],
          ),
        ),
      );
}
