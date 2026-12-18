import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:three_js/three_js.dart' as three;

import 'fallback_stage.dart';
import 'floating_tiles.dart';
import 'stage_fullscreen.dart';
import 'stage_lock.dart';
import 'stage_scene.dart';
import 'stage_title.dart';


const bool kStage3DDebug = true;

class GeometryStage extends StatefulWidget {
  final String label;
  final double height;

  final bool fullscreen;
  const GeometryStage({super.key, required this.label, this.height = 260, this.fullscreen = false});

  @override
  State<GeometryStage> createState() => _GeometryStageState();
}


class _GeometryStageState extends State<GeometryStage> {
  double? _settledWidth;
  Timer? _debounce;
  int _epoch = 0; 

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onWidth(double w) {
    if (_settledWidth == null) {
      _settledWidth = w;
      return;
    }
    if ((w - _settledWidth!).abs() < 1) {
      _debounce?.cancel();
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _settledWidth = w);
    });
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.fullscreen ? MediaQuery.sizeOf(context).height : widget.height;
    final stage = SizedBox(
      height: h,
      width: double.infinity,
      child: Semantics(
        label: '3D geometry: ${widget.label}',
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth.isFinite ? c.maxWidth : MediaQuery.sizeOf(context).width;
          _onWidth(w);
          final settled = _settledWidth ?? w;
          return ClipRect(
            child: Align(
              alignment: Alignment.topLeft,
              child: _Scene3D(
                key: ValueKey('${widget.label}-${settled.round()}-${h.round()}-$_epoch'),
                label: widget.label,
                size: Size(settled, h),

                onOpen: widget.fullscreen
                    ? null
                    : () async {
                        await openStageFullscreen(context, widget.label);
                        if (mounted) setState(() => _epoch++);
                      },
              ),
            ),
          );
        }),
      ),
    );
    if (widget.fullscreen) return stage;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        border: Border.all(color: const Color(0xFF8A8A8A), width: 2),
      ),
      child: Padding(padding: const EdgeInsets.all(6), child: stage),
    );
  }
}

enum _Phase { waiting, starting, running, failed, released }

class _Scene3D extends StatefulWidget {
  final String label;
  final Size size;
  final VoidCallback? onOpen;
  const _Scene3D({super.key, required this.label, required this.size, this.onOpen});

  @override
  State<_Scene3D> createState() => _Scene3DState();
}

class _Scene3DState extends State<_Scene3D> {
  late final StageScene _scene = StageScene(label: widget.label, size: widget.size);
  three.ThreeJS? _threeJs;
  Timer? _watchdog;
  _Phase _phase = _Phase.waiting;
  String? _error;
  String _status = 'waiting for the GPU';
  int _frames = 0;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _scene.onFrame = _onFrame;

    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  Future<void> _begin() async {
    final ok = await StageLock.acquire(this, onPreempt: _preempt);
    if (!ok || _disposed || !mounted) {
      StageLock.release(this);
      return;
    }
    _start();
  }

  void _start() {
    final t = three.ThreeJS(
      onSetupComplete: _onSetupComplete,
      setup: () async {
        try {
          await _scene.setup(_threeJs!);
        } catch (e, st) {
          debugPrint('Stage3D setup: $e\n$st');
          _fail('setup failed: $e');
        }
      },
      size: widget.size, 
      loadingWidget: const SizedBox.expand(), 
      settings: three.Settings(antialias: true),
    );
    _threeJs = t;
    setState(() {
      _phase = _Phase.starting;
      _status = 'starting WebGL';
    });
    _watchdog = Timer(const Duration(seconds: 8), () {
      if (_phase == _Phase.starting) {
        _fail('the 3D context did not start (is web/gles_bindings.js loaded?)');
      }
    });
  }

  void _onSetupComplete() {
    if (!mounted || _phase != _Phase.starting) return;
    setState(() {
      _phase = _Phase.running;
      _status = 'running';
    });
    _watchdog?.cancel();
    _watchdog = Timer(const Duration(seconds: 4), () {
      if (_phase == _Phase.running && _frames == 0) _fail('no frame was rendered');
    });
  }

  void _onFrame(double dt, double drawCalls) {
    if (_phase != _Phase.running) return;
    _frames++;
   
    if (_frames == 90 && drawCalls == 0) {
      _fail('three_js rendered 90 frames with 0 draw calls');
      return;
    }
    if (kStage3DDebug && mounted && _frames % 30 == 1) {
      setState(() => _status = 'running · frame $_frames · draw calls ${drawCalls < 0 ? '?' : drawCalls.toInt()}');
    }
  }

  void _fail(String why) {
    if (_phase == _Phase.failed || _phase == _Phase.released || _disposed) return;
    debugPrint('Stage3D fallback: $why');
    _error = why;
    _phase = _Phase.failed;
    _watchdog?.cancel();
    _releaseThree();
    StageLock.release(this);
    if (mounted) setState(() {});
  }

  void _preempt() {
    if (_phase == _Phase.released || _phase == _Phase.failed || _disposed) {
      StageLock.release(this);
      return;
    }
    _watchdog?.cancel();
    _releaseThree();
    _phase = _Phase.released;
    StageLock.release(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _releaseThree() {
    final t = _threeJs;
    _threeJs = null;
    _scene.dispose();
    if (t == null) return;
    try {
      t.dispose();
    } catch (e) {
      debugPrint('Stage3D dispose: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _watchdog?.cancel();
    _releaseThree();
    StageLock.release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = _phase == _Phase.failed || _phase == _Phase.released;
    final t = _threeJs;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    const textStyle = TextStyle(
      color: Color(0xFFF5DEB3),
      fontSize: 12,
      decoration: TextDecoration.none,
      fontWeight: FontWeight.w400,
    );
    return SizedBox.fromSize(
      size: widget.size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (fallback)
            FallbackStage(label: widget.label)
          else if (t != null)
            t.build()
          else
            const ColoredBox(color: Color(0xFF0C0E12)),
  
          if (fallback || _phase == _Phase.running)
            Positioned.fill(
              child: FloatingTiles(
                size: widget.size,
                onPointer: (o) => _scene.pointer = o,
                onOpenTetra: widget.onOpen,
              ),
            ),

          if (widget.label.trim().isNotEmpty)
            Positioned(
              left: 8,
              right: 8,
              bottom: kStage3DDebug ? 22 : 10,
              child: IgnorePointer(
                child: StageTitle(label: widget.label, fontSize: widget.size.height > 420 ? 22 : 14),
              ),
            ),
          if (!fallback && _phase != _Phase.running)
            const IgnorePointer(child: Center(child: Text('Loading 3D…', style: textStyle))),
          if (kStage3DDebug)
            Positioned(
              left: 8,
              bottom: 4,
              right: 8,
              child: IgnorePointer(
                child: Text(
                  fallback
                      ? '2D fallback · ${_error ?? 'another 3D view is active'}'
                      : 'three_js · $_status · bg: ${_scene.panoStatus} · ${widget.size.width.toInt()}×${widget.size.height.toInt()} @${dpr}x',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(fontSize: 10, color: const Color(0xCCF5DEB3)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
