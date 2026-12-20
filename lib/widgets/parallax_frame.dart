import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

const bool kParallaxDebug = false;

class ParallaxFrame extends StatefulWidget {
  final ImageProvider image;
  final double height;
  final double overscan;
  final BorderRadius borderRadius;
  final Widget? child;

  const ParallaxFrame({
    super.key,
    required this.image,
    required this.height,
    this.overscan = 1.6,
    this.borderRadius = BorderRadius.zero,
    this.child,
  });

  @override
  State<ParallaxFrame> createState() => _ParallaxFrameState();
}

class _ParallaxFrameState extends State<ParallaxFrame> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier<double>(0); 
  ScrollPosition? _position;
  Ticker? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_update);
      _position = next;
      _position?.addListener(_update);
    }

    if (_position == null) {
      _ticker ??= createTicker((_) => _update())..start();
    } else {
      _ticker?.dispose();
      _ticker = null;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    _ticker?.dispose();
    _t.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;

    final top = box.localToGlobal(Offset.zero).dy; 
    final viewport = MediaQuery.sizeOf(context).height;
    final h = box.size.height;
    final raw = ((viewport - top) / (viewport + h)) * 2 - 1;
    final double t = raw < -1.0 ? -1.0 : (raw > 1.0 ? 1.0 : raw);
    if ((t - _t.value).abs() > 0.0005) _t.value = t;
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final layerHeight = h * widget.overscan;
    final extra = layerHeight - h;
    final layer = SizedBox(
      width: double.infinity,
      height: layerHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: widget.image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const ColoredBox(
              color: Color(0xFF334155),
              child: Center(
                child: Text(
                  'image not found',
                  style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 12, decoration: TextDecoration.none),
                ),
              ),
            ),
          ),
          if (kParallaxDebug)
            const Align(
              alignment: Alignment.center,
              child: SizedBox(height: 6, width: double.infinity, child: ColoredBox(color: Color(0xFFFFFF00))),
            ),
        ],
      ),
    );

    return SizedBox(
      height: h,
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: layerHeight,
              maxHeight: layerHeight,
              child: ValueListenableBuilder<double>(
                valueListenable: _t,
                child: layer,
                builder: (context, t, child) =>
                    Transform.translate(offset: Offset(0, -extra / 2 - t * extra / 2), child: child),
              ),
            ),
            const Positioned.fill(child: ColoredBox(color: Color(0x33000000))),
            if (widget.child != null) Positioned.fill(child: widget.child!),
            if (kParallaxDebug)
              Positioned(
                top: 6,
                right: 8,
                child: ValueListenableBuilder<double>(
                  valueListenable: _t,
                  builder: (context, t, _) => Text(
                    't=${t.toStringAsFixed(2)}  dy=${(-extra / 2 - t * extra / 2).round()}',
                    style: const TextStyle(color: Color(0xFFFFFF00), fontSize: 11, decoration: TextDecoration.none),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
