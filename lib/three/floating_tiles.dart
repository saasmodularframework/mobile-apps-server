import 'dart:math' as math;

import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../routes.dart';

class TileLink {
  final String label, href;
  final Color color;
  const TileLink(this.label, this.href, this.color);
}

final List<TileLink> kTileLinks = [
  TileLink('About', Routes.about, const Color(0xFF1E6FD9)),
  TileLink('Services', Routes.services, const Color(0xFF0FA37F)),
  TileLink('Case Studies', Routes.caseStudies, const Color(0xFF8E3FC4)),
  TileLink('Archive', Routes.library, const Color(0xFFE0462F)),
  TileLink('3D Geometry', Routes.geometry, const Color(0xFFF0A81C)),
  TileLink('Browser Files', Routes.browserFiles, const Color(0xFF13B6C9)),
  TileLink('Coding Fragments', Routes.codingFragments, const Color(0xFFD94F9A)),
  TileLink('Components', Routes.componentsInventory, const Color(0xFF3F8F4E)),
  TileLink('Terms of Use', Routes.termsOfUse, const Color(0xFF6D5BD0)),
];

class FloatingTiles extends StatefulWidget {
  final Size size;
  final ValueChanged<Offset>? onPointer;

  final VoidCallback? onOpenTetra;
  const FloatingTiles({super.key, required this.size, this.onPointer, this.onOpenTetra});

  @override
  State<FloatingTiles> createState() => _FloatingTilesState();
}

class _FloatingTilesState extends State<FloatingTiles> with SingleTickerProviderStateMixin {
  static const double _tile = 62;
  static const double _pixelsPerUnit = 700;

  late final Ticker _ticker = createTicker(_tick)..start();
  final ValueNotifier<double> _drift = ValueNotifier(0);
  double _velocity = 0;
  Duration _last = Duration.zero;
  int? _hovered;
  bool _overTetra = false;

  @override
  void dispose() {
    _ticker.dispose();
    _drift.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = _last == Duration.zero ? 0.016 : (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (_hovered != null) {
      _velocity = 0; 
      return;
    }
    if (_velocity.abs() < 1e-4) {
      _velocity = 0;
      return;
    }
    _drift.value += _velocity * dt;
    _velocity *= math.pow(0.05, dt).toDouble(); 
  }

  bool _inTetraZone(Offset p) =>
      widget.onOpenTetra != null &&
      (p - Offset(widget.size.width / 2, widget.size.height / 2)).distance <= widget.size.height * 0.36;

  void _onMove(PointerEvent e) {
    final over = _inTetraZone(e.localPosition);
    if (over != _overTetra) setState(() => _overTetra = over);

    _velocity = (_velocity + (e.delta.dx + e.delta.dy) * 0.0009).clamp(-1.4, 1.4).toDouble();
    final w = widget.size.width, h = widget.size.height;
    if (w > 0 && h > 0) {
      widget.onPointer?.call(Offset(
        (e.localPosition.dx / w * 2 - 1).clamp(-1.0, 1.0).toDouble(),
        (e.localPosition.dy / h * 2 - 1).clamp(-1.0, 1.0).toDouble(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.size.width, h = widget.size.height;
    final count = math.min(kTileLinks.length, math.max(4, (w * h / (_tile * _tile * 6)).floor()));
    final order = [for (var i = 0; i < count; i++) i]
      ..sort((a, b) => (a == _hovered ? 1 : 0).compareTo(b == _hovered ? 1 : 0)); 

    return PointerInterceptor(
      child: SizedBox.fromSize(
        size: widget.size,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerHover: _onMove,
          onPointerMove: _onMove,
          child: MouseRegion(
            cursor: _overTetra ? SystemMouseCursors.click : MouseCursor.defer,
            onExit: (_) => widget.onPointer?.call(Offset.zero),
            child: AnimatedBuilder(
              animation: _drift,
              builder: (context, _) => Stack(
                clipBehavior: Clip.none,
                children: [
           
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTapUp: (d) {
                        if (_inTetraZone(d.localPosition)) widget.onOpenTetra?.call();
                      },
                    ),
                  ),
                  for (final i in order) _positioned(i, w, h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _positioned(int i, double w, double h) {

    final bx = (i * 0.618034 + 0.07) % 1.0;
    final by = (i * 0.381966 * 2.618 + 0.31) % 1.0;
    final shift = _drift.value * _pixelsPerUnit;
    final left = ((bx * (w + _tile) + shift) % (w + _tile)) - _tile;
    final top = ((by * (h + _tile) + shift) % (h + _tile)) - _tile;
    final link = kTileLinks[i];
    final hovered = _hovered == i;

    return Positioned(
      key: ValueKey('tile-$i'),
      left: left,
      top: top,
      width: _tile,
      height: _tile,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = i),
        onExit: (_) => setState(() {
          if (_hovered == i) _hovered = null;
        }),
        child: AnimatedScale(
          scale: hovered ? 2.0 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: _BadgedTile(link: link, onOpen: () => navigate(context, link.href)),
        ),
      ),
    );
  }
}

class _BadgedTile extends StatelessWidget {
  final TileLink link;
  final VoidCallback onOpen;
  const _BadgedTile({required this.link, required this.onOpen});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: link.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpen,
          child: badges.Badge(
            position: badges.BadgePosition.topEnd(top: -10, end: -12),
            showBadge: true,
            ignorePointer: false,
            onTap: onOpen,
            badgeContent: const Icon(Icons.check, color: Color(0xFFFFFFFF), size: 10),
            badgeAnimation: badges.BadgeAnimation.rotation(
              animationDuration: const Duration(seconds: 1),
              colorChangeAnimationDuration: const Duration(seconds: 1),
              loopAnimation: false,
              curve: Curves.fastOutSlowIn,
              colorChangeAnimationCurve: Curves.easeInCubic,
            ),
            badgeStyle: badges.BadgeStyle(
              shape: badges.BadgeShape.square,
              badgeColor: const Color(0xFF795548), // brown
              padding: const EdgeInsets.all(5),
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: Color(0xFFFFFFFF), width: 2),
              borderGradient: badges.BadgeGradient.linear(
                colors: const [Color(0xFFD7B899), Color(0xFF3E2723)],
              ),
              badgeGradient: badges.BadgeGradient.linear(
                colors: const [Color(0xFF8D6E63), Color(0xFF4E342E)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              elevation: 0,
            ),
            child: _GlassTile(link: link),
          ),
        ),
      );
}


class _GlassTile extends StatelessWidget {
  final TileLink link;
  const _GlassTile({required this.link});

  @override
  Widget build(BuildContext context) {
    final c = link.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(c, const Color(0xFFFFFFFF), 0.45)!.withAlpha(230),
            c.withAlpha(215),
            Color.lerp(c, const Color(0xFF000000), 0.45)!.withAlpha(230),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        border: Border.all(color: const Color(0xCCFFFFFF), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(2, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x33FFFFFF),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Text(
                link.label.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.clip,
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 8.5,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  decoration: TextDecoration.none,
                  shadows: [Shadow(color: Color(0xAA000000), blurRadius: 2, offset: Offset(0, 1))],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
