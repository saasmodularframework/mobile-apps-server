import 'dart:math' as math;

import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

export 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';

typedef _LetIndexPage = bool Function(int value);

bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

class UnevenCurvedNavigationBar extends StatefulWidget {
  final List<CurvedNavigationBarItem> items;
  final int index;
  final Color color;
  final Color? buttonBackgroundColor;
  final Color backgroundColor;
  final ValueChanged<int>? onTap;
  final _LetIndexPage letIndexChange;
  final Curve animationCurve;
  final Duration animationDuration;
  final double height;
  final double? maxWidth;
  final double iconPadding;
  final bool hasLabel;

  UnevenCurvedNavigationBar({
    super.key,
    required this.items,
    this.index = 0,
    this.color = const Color(0xFFFFFFFF),
    this.buttonBackgroundColor,
    this.backgroundColor = const Color(0x00000000),
    this.onTap,
    _LetIndexPage? letIndexChange,
    this.animationCurve = Curves.easeOutBack,
    this.animationDuration = const Duration(milliseconds: 600),
    this.iconPadding = 14.0,
    this.maxWidth,
    double? height,
  })  : letIndexChange = letIndexChange ?? ((_) => true),
        assert(items.isNotEmpty),
        assert(0 <= index && index < items.length),
        height = height ?? (_isAndroid ? 70.0 : 80.0),
        hasLabel = items.any((i) => i.label != null);

  @override
  UnevenCurvedNavigationBarState createState() => UnevenCurvedNavigationBarState();
}

class UnevenCurvedNavigationBarState extends State<UnevenCurvedNavigationBar>
    with SingleTickerProviderStateMixin {
  late double _startingPos;
  late int _endingIndex;
  late double _pos;
  late Widget _icon;
  late AnimationController _controller;
  late int _length;
  double _buttonHide = 0;

  @override
  void initState() {
    super.initState();
    _icon = widget.items[widget.index].child;
    _length = widget.items.length;
    _pos = widget.index / _length;
    _startingPos = _pos;
    _endingIndex = widget.index;
    _controller = AnimationController(vsync: this, value: _pos);
    _controller.addListener(() {
      setState(() {
        _pos = _controller.value;
        final endingPos = _endingIndex / widget.items.length;
        final middle = (endingPos + _startingPos) / 2;
        if ((endingPos - _pos).abs() < (_startingPos - _pos).abs()) {
          _icon = widget.items[_endingIndex].child;
        }
        final d = _startingPos - middle;
        _buttonHide = d == 0 ? 0 : (1 - ((middle - _pos) / d).abs()).abs();
      });
    });
  }

  @override
  void didUpdateWidget(UnevenCurvedNavigationBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _startingPos = _pos;
      _endingIndex = widget.index;
      _controller.animateTo(widget.index / _length,
          duration: widget.animationDuration, curve: widget.animationCurve);
    }
    if (!_controller.isAnimating) _icon = widget.items[_endingIndex].child;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void setPage(int index) => _buttonTap(index);

  void _buttonTap(int index) {
    if (!widget.letIndexChange(index) || _controller.isAnimating) return;
    widget.onTap?.call(index);
    setState(() {
      _startingPos = _pos;
      _endingIndex = index;
      _controller.animateTo(index / _length,
          duration: widget.animationDuration, curve: widget.animationCurve);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context);
    final phase = _pos * math.pi * 6;
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(builder: (context, constraints) {
        final w = math.min(constraints.maxWidth, widget.maxWidth ?? constraints.maxWidth);
        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            color: widget.backgroundColor,
            width: w,
            child: ClipRect(
              clipper: _TopOverflowClipper(MediaQuery.sizeOf(context).height),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    bottom: widget.height - 105.0,
                    left: dir == TextDirection.rtl ? null : _pos * w,
                    right: dir == TextDirection.rtl ? _pos * w : null,
                    width: w / _length,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(-_UnevenNavPainter.s * 0.05 * w, (_buttonHide - 1) * 80),
                        child: PhysicalShape(
                          clipper: _BlobClipper(phase),
                          color: widget.buttonBackgroundColor ?? widget.color,
                          elevation: 6,
                          shadowColor: const Color(0xFF000000),
                          child: Padding(
                            padding: EdgeInsets.all(widget.iconPadding + 4),
                            child: _icon,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: CustomPaint(
                      painter: _UnevenNavPainter(
                        startingLoc: _pos,
                        itemsLength: _length,
                        color: widget.color,
                        textDirection: dir,
                        hasLabel: widget.hasLabel,
                        phase: phase,
                      ),
                      child: SizedBox(height: widget.height),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SizedBox(
                      height: widget.height,
                      child: Row(children: [
                        for (var i = 0; i < widget.items.length; i++)
                          _NavItem(
                            onTap: _buttonTap,
                            position: _pos,
                            length: _length,
                            index: i,
                            label: widget.items[i].label,
                            labelStyle: widget.items[i].labelStyle,
                            child: Center(child: widget.items[i].child),
                          ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _NavItem extends StatelessWidget {
  final double position;
  final int length, index;
  final ValueChanged<int> onTap;
  final Widget child;
  final String? label;
  final TextStyle? labelStyle;

  const _NavItem({
    required this.onTap,
    required this.position,
    required this.length,
    required this.index,
    required this.child,
    this.label,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => onTap(index),
          child: label == null
              ? Column(children: [Expanded(child: _icon()), SizedBox(height: _isIOS ? 20.0 : 0)])
              : Column(children: [
                  Expanded(flex: 2, child: _icon()),
                  Expanded(
                    flex: 1,
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label!, maxLines: 1, style: labelStyle)),
                    ),
                  ),
                  SizedBox(height: _isIOS ? 20.0 : 10.0),
                ]),
        ),
      ),
    );
  }

  Widget _icon() {
    final desired = 1.0 / length * index;
    final diff = (position - desired).abs();
    final vertical = 1 - length * diff;
    final opacity = length * diff;
    return Transform.translate(
      offset: Offset(0, diff < 1.0 / length ? vertical * 40 : 0),
      child: Opacity(opacity: diff < 1.0 / length * 0.99 ? opacity.clamp(0.0, 1.0) : 1.0, child: child),
    );
  }
}

class _TopOverflowClipper extends CustomClipper<Rect> {
  final double deviceHeight;
  _TopOverflowClipper(this.deviceHeight);

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, -deviceHeight + size.height, size.width, deviceHeight);

  @override
  bool shouldReclip(_TopOverflowClipper old) => old.deviceHeight != deviceHeight;
}

Path _blobPath(Size size, double phase) {
  const radii = [1.00, 0.84, 1.06, 0.90, 1.02, 0.80, 1.08, 0.92];
  final n = radii.length;
  final c = Offset(size.width / 2, size.height / 2);
  final base = math.min(size.width, size.height) / 2 * 0.88;
  final pts = <Offset>[
    for (var i = 0; i < n; i++)
      () {
        final a = 2 * math.pi * i / n + 0.12 * math.sin(phase + i * 1.3);
        final r = base * (radii[i] + 0.05 * math.sin(phase * 1.1 + i * 1.7));
        return c + Offset(math.cos(a) * r * 1.04, math.sin(a) * r * 0.94);
      }(),
  ];
  final path = Path()..moveTo(pts[0].dx, pts[0].dy);
  for (var i = 0; i < n; i++) {
    final p0 = pts[(i - 1 + n) % n], p1 = pts[i], p2 = pts[(i + 1) % n], p3 = pts[(i + 2) % n];
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path..close();
}

class _BlobClipper extends CustomClipper<Path> {
  final double phase;
  _BlobClipper(this.phase);

  @override
  Path getClip(Size size) => _blobPath(size, phase);

  @override
  bool shouldReclip(_BlobClipper old) => old.phase != phase;
}

class _UnevenNavPainter extends CustomPainter {

  static const double s = 0.2;

  late final double loc;
  late final double bottom;
  final Color color;
  final double phase;

  _UnevenNavPainter({
    required double startingLoc,
    required int itemsLength,
    required this.color,
    required TextDirection textDirection,
    required this.phase,
    bool hasLabel = false,
  }) {
    final span = 1.0 / itemsLength;
    final l = startingLoc + (span - s) / 2;
    loc = textDirection == TextDirection.rtl ? 0.8 - l : l;
    bottom = hasLabel ? (_isAndroid ? 0.55 : 0.45) : (_isAndroid ? 0.6 : 0.5);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = unevenBarEdge(size, loc: loc, bottom: bottom, phase: phase)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _UnevenNavPainter old) =>
      old.loc != loc || old.color != color || old.bottom != bottom || old.phase != phase;
}

Path unevenBarEdge(Size size, {required double loc, required double bottom, double phase = 0}) {
  const s = _UnevenNavPainter.s;
  final w = size.width, h = size.height;
  final nStart = w * (loc - 0.10); 
  final nEnd = w * (loc + s + 0.045); 

  double top(double x) {
    final d = math.min((x - nStart).abs(), (x - nEnd).abs());
    final fade = (d / (w * 0.07)).clamp(0.0, 1.0);
    return 3.2 * (0.5 + 0.5 * math.sin(x / w * math.pi * 5 + phase * 0.5)) * fade;
  }

  final path = Path();
  if (nStart > 0) {
    path.moveTo(0, top(0));
    for (var x = 4.0; x < nStart; x += 4) {
      path.lineTo(x, top(x));
    }
  } else {
    path.moveTo(nStart, 0);
  }
  path
    ..lineTo(nStart, 0)
    ..cubicTo(w * (loc + s * 0.10), h * 0.02, w * (loc - 0.01), h * bottom, w * (loc + s * 0.42), h * bottom)
    ..cubicTo(w * (loc + s * 0.88), h * (bottom + 0.035), w * (loc + s * 0.97), h * 0.10, nEnd, 0);
  if (nEnd < w) {
    for (var x = nEnd + 4; x < w; x += 4) {
      path.lineTo(x, top(x));
    }
    path.lineTo(w, top(w));
  } else {
    path.lineTo(w, 0);
  }
  return path;
}
