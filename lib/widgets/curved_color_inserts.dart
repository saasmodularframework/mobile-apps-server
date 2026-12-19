import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/widgets.dart';

const List<Color> kInsertPalette = [
  Color(0xFFFF4D6D),
  Color(0xFFFF9F1C),
  Color(0xFF2EC4B6),
  Color(0xFF8338EC),
  Color(0xFF3A86FF),
  Color(0xFF52D681),
  Color(0xFFF72585),
  Color(0xFFFFD60A),
];

class CurvedColorInserts extends StatelessWidget {
  final Widget child;
  final double insertHeight;
  final double spacing;
  final double alpha;

  const CurvedColorInserts({
    super.key,
    required this.child,
    this.insertHeight = 190,
    this.spacing = 520,
    this.alpha = 0.38,
  });

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(builder: (context, box) {
                final h = box.maxHeight;
                if (!h.isFinite || h <= 0) return const SizedBox.shrink();
                final count = (h / spacing).floor().clamp(3, 14);
                return Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < count; i++)
                    Positioned(
                      left: -14, 
                      right: -14,
                      top: (i + 1) * h / (count + 1) - insertHeight / 2,
                      height: insertHeight,
                      child: _RevealOnScroll(
                        child: _Insert(
                          color: kInsertPalette[i % kInsertPalette.length].withValues(alpha: alpha),
                          notch: i % 3,
                          flip: i.isOdd,
                        ),
                      ),
                    ),
                ]);
              }),
            ),
          ),
          child,
        ],
      );
}

class _Insert extends StatelessWidget {
  final Color color;
  final int notch; 
  final bool flip;
  const _Insert({required this.color, required this.notch, required this.flip});

  static const double _w = 360, _h = 75; 

  @override
  Widget build(BuildContext context) => Transform.flip(
        flipY: flip,
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: _w,
            height: _h,

            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(size: const Size(_w, _h)),
              child: CurvedNavigationBar(
                index: notch,
                height: _h,
                items: const [
                  SizedBox(width: 22, height: 22),
                  SizedBox(width: 22, height: 22),
                  SizedBox(width: 22, height: 22),
                ],
                color: color,
                buttonBackgroundColor: const Color(0x00000000),
                backgroundColor: const Color(0x00000000),
                letIndexChange: (_) => false,
              ),
            ),
          ),
        ),
      );
}

class _RevealOnScroll extends StatefulWidget {
  final Widget child;
  const _RevealOnScroll({required this.child});

  @override
  State<_RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<_RevealOnScroll> {
  ScrollPosition? _position;
  double _t = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _position) {
      _position?.removeListener(_update);
      _position = p;
      _position?.addListener(_update);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final vh = MediaQuery.sizeOf(context).height;
    final t = ((vh - top) / (vh * 0.55)).clamp(0.0, 1.0);
    if (t > _t + 0.004) setState(() => _t = t); 
  }

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: _t,
        child: Transform.translate(offset: Offset(0, (1 - _t) * 70), child: widget.child),
      );
}
