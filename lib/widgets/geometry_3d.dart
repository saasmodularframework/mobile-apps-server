import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:textura/textura.dart';
import 'package:three_js/three_js.dart' as three;
import 'package:three_js_geometry/three_js_geometry.dart';
import 'package:three_js_text/three_js_text.dart';

Future<Uint8List>? _mosaicCache;

Future<Uint8List> _mosaicPng({int grid = 18, int cell = 32}) => _mosaicCache ??= _renderMosaicPng(grid, cell);

Future<Uint8List> _renderMosaicPng(int grid, int cell) async {
  const metals = [0xFF14305E, 0xFF14502F, 0xFF3E1F5C, 0xFF8C5A2B];
  const mattes = [0xFFD9C9A8, 0xFFA67C52];
  final rnd = math.Random(11);
  final size = (grid * cell).toDouble();
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  c.drawRect(ui.Rect.fromLTWH(0, 0, size, size), ui.Paint()..color = const ui.Color(0xFF07080A));

  for (var gy = 0; gy < grid; gy++) {
    for (var gx = 0; gx < grid; gx++) {
      final matte = rnd.nextDouble() < 0.06;
      final base = matte ? mattes[rnd.nextInt(mattes.length)] : metals[rnd.nextInt(metals.length)];
      final jitter = rnd.nextDouble();
      final rect = ui.Rect.fromLTRB(
        gx * cell + (gx % 3 == 0 ? 4.0 : 1.5),
        gy * cell + (gy % 3 == 0 ? 4.0 : 1.5),
        (gx + 1) * cell - (gx % 3 == 2 ? 4.0 : 1.5),
        (gy + 1) * cell - (gy % 3 == 2 ? 4.0 : 1.5),
      );
      final col = ui.Color(base);
      if (matte) {
        c.drawRect(rect, ui.Paint()..color = col);
        continue;
      }
      final light = ui.Color.lerp(col, const ui.Color(0xFFFFFFFF), 0.35 + jitter * 0.2)!;
      final dark = ui.Color.lerp(col, const ui.Color(0xFF000000), 0.35)!;
      c.drawRect(
        rect,
        ui.Paint()..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, [light, col, dark], [0.0, 0.45, 1.0]),
      );
      c.drawLine(rect.topLeft, rect.topRight, ui.Paint()..color = const ui.Color(0x66FFFFFF)..strokeWidth = 1.5);
      c.drawLine(rect.topLeft, rect.bottomLeft, ui.Paint()..color = const ui.Color(0x44FFFFFF)..strokeWidth = 1.5);
    }
  }
  final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

class GeometryStage extends StatefulWidget {
  final String label;
  final double height;
  const GeometryStage({super.key, required this.label, this.height = 260});

  @override
  State<GeometryStage> createState() => _GeometryStageState();
}

class _GeometryStageState extends State<GeometryStage> {
  double? _settledWidth;
  Timer? _debounce;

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
  Widget build(BuildContext context) => Textura(
        textureType: TextureType.steel,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: widget.height,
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
                      key: ValueKey('${widget.label}-${settled.round()}'),
                      label: widget.label,
                      size: Size(settled, widget.height),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
}

class _Scene3D extends StatefulWidget {
  final String label;
  final Size size;
  const _Scene3D({super.key, required this.label, required this.size});

  @override
  State<_Scene3D> createState() => _Scene3DState();
}

class _Scene3DState extends State<_Scene3D> {
  static _Scene3DState? _current;

  late final three.ThreeJS _threeJs;
  three.PerspectiveCamera? _cam;
  three.Mesh? _tetra, _backdrop;
  three.Group? _grid;
  three.MeshPhongMaterial? _tetraMaterial;
  Timer? _watchdog;
  bool _gone = false;
  bool _ready = false;
  bool _suspended = false;
  bool _threeDisposed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _current?._suspend();
    _current = this;
    _threeJs = three.ThreeJS(
      onSetupComplete: () {
        _watchdog?.cancel();
        if (mounted) setState(() => _ready = true);
      },
      setup: _setup,
      size: widget.size, 
      loadingWidget: const SizedBox.expand(),
      settings: three.Settings(antialias: true),
    );
    _watchdog = Timer(const Duration(seconds: 8), () {
      if (mounted && !_ready && _error == null) {
        setState(() => _error = 'the 3D context did not start (web: add the gles_bindings.js script to web/index.html)');
      }
    });
  }

  void _suspend() {
    if (_suspended) return;
    _suspended = true; 
    _gone = true;
    _watchdog?.cancel();
    _releaseThree();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _releaseThree() {
    if (_threeDisposed) return;
    _threeDisposed = true;
    try {
      _threeJs.dispose();
    } catch (e) {
      debugPrint('GeometryStage dispose: $e');
    }
  }

  @override
  void dispose() {
    _gone = true;
    _watchdog?.cancel();
    _releaseThree();
    if (identical(_current, this)) {
      _current = null;
      three.loading.clear();
    }
    super.dispose();
  }

  double _aspect() {
    final w = widget.size.width, h = widget.size.height;
    return (w.isFinite && h.isFinite && w > 0 && h > 0) ? w / h : 16 / 9;
  }

  Future<void> _setup() async {
    try {
      final cam = three.PerspectiveCamera(40, _aspect(), 1, 3000);
      cam.position.setValues(0, 40, 330);
      cam.lookAt(three.Vector3(0, 40, 0));
      _cam = cam;
      _threeJs.camera = cam;

      _threeJs.scene = three.Scene();
      _threeJs.scene.background = three.Color.fromHex32(0x0C0E12);

      _threeJs.scene.add(three.AmbientLight(0xffffff, 0.7));
      final key = three.DirectionalLight(0xffffff, 1.1);
      key.position.setValues(120, 180, 260);
      _threeJs.scene.add(key);
      final warm = three.PointLight(0xFF9A3C, 1.6);
      warm.position.setValues(-170, 170, 220);
      _threeJs.scene.add(warm);

      final backdropMaterial = three.MeshBasicMaterial.fromMap({'color': 0x1A1D24});
      _backdrop = three.Mesh(three.PlaneGeometry(1, 1), backdropMaterial);
      _backdrop!.position.setValues(0, 40, -400);
      _threeJs.scene.add(_backdrop!);

      _tetraMaterial = three.MeshPhongMaterial.fromMap(
        {'color': 0x8C5A2B, 'shininess': 70, 'flatShading': true},
      );
      _tetra = three.Mesh(TetrahedronGeometry(55, 0), _tetraMaterial);
      _tetra!.position.setValues(0, 75, 0);
      _threeJs.scene.add(_tetra!);

      _threeJs.addAnimationEvent((dt) {
        final cam = _cam;
        if (cam != null) {
          final a = _aspect();
          if ((cam.aspect - a).abs() > 0.01) {
            cam.aspect = a;
            cam.updateProjectionMatrix();
          }

          const viewH = 531.0;
          _backdrop?.scale.setValues(viewH * a * 1.05, viewH * 1.05, 1);
        }
        final t = DateTime.now().millisecondsSinceEpoch * 0.001;
        _tetra?.rotation.y = t * 0.9;
        _tetra?.rotation.x = t * 0.45;
        _grid?.rotation.y = math.sin(t * 0.8) * 0.3;
      });
    } catch (e, st) {
      debugPrint('GeometryStage setup: $e\n$st');
      if (mounted) setState(() => _error = '$e');
      return;
    }

    unawaited(_loadExtras());
  }

  Future<void> _loadExtras() async {
    try {
      final bg = await three.TextureLoader().fromAsset('assets/images/13.jpg');
      if (_gone) return;
      final b = _backdrop;
      if (bg != null && b != null) {
        final m = b.material as three.MeshBasicMaterial;
        m.color = three.Color.fromHex32(0xFFFFFF);
        m.map = bg;
        m.needsUpdate = true;
      }
    } catch (e) {
      debugPrint('GeometryStage background: $e');
    }

    try {
      final map = await three.TextureLoader().fromBytes(await _mosaicPng());
      if (_gone) return;
      final m = _tetraMaterial;
      if (m != null && map != null) {
        m.color = three.Color.fromHex32(0xFFFFFF);
        m.map = map;
        m.needsUpdate = true;
      }
    } catch (e) {
      debugPrint('GeometryStage mosaic: $e');
    }

    try {
      await _buildNameGrid();
    } catch (e) {
      debugPrint('GeometryStage name grid: $e');
    }
  }

  Future<void> _buildNameGrid() async {
    final loader = TYPRLoader();
    final font = await loader.fromAsset('assets/fonts/LiberationSans-Bold.ttf');
    loader.dispose();
    if (_gone || font == null) return;

    const cols = 12;
    const pitch = 13.0;
    final chars = widget.label.toUpperCase().split('');
    final width = math.min(chars.length, cols) * pitch;

    final tileGeo = three.BoxGeometry(11.5, 11.5, 3);
    final tileMat = three.MeshPhongMaterial.fromMap({'color': 0x2A3040, 'shininess': 80});
    final letterMat = three.MeshPhongMaterial.fromMap({'color': 0xF5DEB3});

    final group = three.Group();
    for (var i = 0; i < chars.length; i++) {
      final x = -width / 2 + (i % cols) * pitch + pitch / 2;
      final y = -(i ~/ cols) * pitch;

      final tile = three.Mesh(tileGeo, tileMat);
      tile.position.setValues(x, y, 0);
      group.add(tile);

      if (chars[i].trim().isEmpty) continue;
      final geo = TextGeometry(
        chars[i],
        TextGeometryOptions(font: font, size: 7, depth: 1.2, curveSegments: 3),
      );
      geo.computeBoundingBox();
      final bb = geo.boundingBox!;
      final letter = three.Mesh(geo, letterMat);
      letter.position.setValues(x - (bb.max.x + bb.min.x) / 2, y - (bb.max.y + bb.min.y) / 2, 1.5);
      group.add(letter);
    }
    group.position.setValues(0, 15, 0);
    if (_gone) return;
    _threeJs.scene.add(group);
    _grid = group;
  }

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
        size: widget.size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_error != null || _suspended)
              _FallbackStage(label: widget.label)
            else
              _threeJs.build(),
            if (!_suspended && (!_ready || _error != null))
              IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error == null ? 'Loading 3D…' : '3D unavailable, showing 2D view',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFF5DEB3),
                        fontSize: 13,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

class _FallbackStage extends StatefulWidget {
  final String label;
  const _FallbackStage({required this.label});

  @override
  State<_FallbackStage> createState() => _FallbackStageState();
}

class _FallbackStageState extends State<_FallbackStage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _FallbackPainter(_c.value * 2 * math.pi, widget.label)),
        child: const SizedBox.expand(),
      );
}

class _FallbackPainter extends CustomPainter {
  final double angle;
  final String label;
  _FallbackPainter(this.angle, this.label);

  static const _faces = [
    [0, 1, 2], [0, 1, 3], [0, 2, 3], [1, 2, 3],
  ];
  static const _colors = [Color(0xFF14305E), Color(0xFF14502F), Color(0xFF3E1F5C), Color(0xFF8C5A2B)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0C0E12));

    final r = size.shortestSide * 0.24;
    final cx = size.width / 2, cy = size.height * 0.40;
    final verts = <List<double>>[];
    for (final v in const [[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]]) {
      final x = v[0] * math.cos(angle) + v[2] * math.sin(angle);
      var z = -v[0] * math.sin(angle) + v[2] * math.cos(angle);
      final y = v[1] * math.cos(angle * 0.5) - z * math.sin(angle * 0.5);
      z = v[1] * math.sin(angle * 0.5) + z * math.cos(angle * 0.5);
      final k = 4 / (4 - z * 0.6);
      verts.add([cx + x * r * k * 0.8, cy + y * r * k * 0.8, z]);
    }
    final order = List.generate(4, (i) => i)
      ..sort((a, b) {
        double zf(int f) => _faces[f].map((i) => verts[i][2]).reduce((p, q) => p + q);
        return zf(a).compareTo(zf(b));
      });
    for (final f in order) {
      final path = Path()
        ..moveTo(verts[_faces[f][0]][0], verts[_faces[f][0]][1])
        ..lineTo(verts[_faces[f][1]][0], verts[_faces[f][1]][1])
        ..lineTo(verts[_faces[f][2]][0], verts[_faces[f][2]][1])
        ..close();
      canvas.drawPath(path, Paint()..color = _colors[f]);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0x88FFFFFF),
      );
    }

    final chars = label.toUpperCase().split('');
    final tile = math.min(30.0, (size.width - 24) / math.min(chars.length, 12));
    final width = math.min(chars.length, 12) * tile;
    for (var i = 0; i < chars.length; i++) {
      final left = (size.width - width) / 2 + (i % 12) * tile;
      final top = size.height * 0.74 + (i ~/ 12) * tile;
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(left + 1, top, tile - 2, tile - 2), const Radius.circular(3));
      canvas.drawRRect(rect, Paint()..color = const Color(0xFF20242E));
      if (chars[i].trim().isEmpty) continue;
      final tp = TextPainter(
        text: TextSpan(text: chars[i], style: TextStyle(color: const Color(0xFFF5DEB3), fontSize: tile * 0.55, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(left + (tile - tp.width) / 2, top + (tile - 2 - tp.height) / 2));
    }
  }

  @override
  bool shouldRepaint(_FallbackPainter old) => old.angle != angle;
}
