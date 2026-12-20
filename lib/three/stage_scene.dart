import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Offset, Size;
import 'package:three_js/three_js.dart' as three;
import 'package:three_js_geometry/three_js_geometry.dart';
import 'package:three_js_text/three_js_text.dart';

import 'panorama.dart';

class StageScene {
  final String label;
  final Size size;

  void Function(double dt, double drawCalls)? onFrame;

  Offset pointer = Offset.zero;

  String panoStatus = 'loading';

  StageScene({required this.label, required this.size});

  three.PerspectiveCamera? _cam;
  three.Mesh? _pano;
  three.Group? _tetra;
  three.MeshPhongMaterial? _bodyMaterial;
  bool _disposed = false;
  double _px = 0, _py = 0; // smoothed pointer

  void dispose() => _disposed = true;

  double get aspect {
    final w = size.width, h = size.height;
    return (w.isFinite && h.isFinite && w > 0 && h > 0) ? w / h : 16 / 9;
  }

  static const double _r = 60; 

  Future<void> setup(three.ThreeJS t) async {
    final cam = three.PerspectiveCamera(45, aspect, 1, 4000);
    cam.position.setValues(0, 20, 250);
    cam.lookAt(three.Vector3(0, 0, 0));
    _cam = cam;
    t.camera = cam;

    t.scene = three.Scene();
    t.scene.background = three.Color.fromHex32(0x10131A);

    t.scene.add(three.AmbientLight(0xffffff, 0.8));
    final key = three.DirectionalLight(0xffffff, 1.2);
    key.position.setValues(120, 180, 260);
    t.scene.add(key);
    final warm = three.PointLight(0xFFB070, 1.8);
    warm.position.setValues(-170, 120, 200);
    t.scene.add(warm);
    final cool = three.PointLight(0x70B8FF, 1.4);
    cool.position.setValues(170, -80, 200);
    t.scene.add(cool);

    _pano = three.Mesh(
      three.SphereGeometry(1800, 48, 24),
      three.MeshBasicMaterial.fromMap({'color': 0x2A3550, 'side': three.BackSide}),
    );
    _pano!.frustumCulled = false;
    t.scene.add(_pano!);

    _tetra = _buildGlassTetra();
    t.scene.add(_tetra!);

    t.addAnimationEvent((dt) {
      final a = aspect;
      final c = _cam;
      if (c != null && (c.aspect - a).abs() > 0.01) {
        c.aspect = a;
        c.updateProjectionMatrix();
      }
      _px += (pointer.dx - _px) * 0.08;
      _py += (pointer.dy - _py) * 0.08;
      final s = DateTime.now().millisecondsSinceEpoch * 0.001;
      _tetra?.rotation.y = s * 0.6 + _px * 0.9;
      _tetra?.rotation.x = math.sin(s * 0.5) * 0.25 + _py * 0.5;
      _pano?.rotation.y = s * 0.01 + _px * 0.15;
      onFrame?.call(dt, _drawCalls(t));
    });

    unawaited(_loadMosaic());
    unawaited(_loadPanorama());
    unawaited(_addBrochureText());
  }

  double _drawCalls(three.ThreeJS t) {
    try {
      final dynamic r = t.renderer;
      final dynamic v = r?.info?.render['calls'];
      return v is num ? v.toDouble() : -1;
    } catch (_) {
      return -1;
    }
  }

  static const _palette = [
    0xC0392B, 0xE67E22, 0xF1C40F, 0x27AE60, 0x16A085, 0x2980B9,
    0x8E44AD, 0xD81B60, 0x00ACC1, 0x6D4C41, 0xECEFF1, 0x3949AB,
  ];

  three.Group _buildGlassTetra() {
    final g = three.Group();

    _bodyMaterial = three.MeshPhongMaterial.fromMap({
      'color': 0xBFE6FF,
      'shininess': 150,
      'transparent': true,
      'opacity': 0.3,
      'side': three.DoubleSide,
      'depthWrite': false,
      'flatShading': true,
    });
    final body = three.Mesh(TetrahedronGeometry(_r, 0), _bodyMaterial);
    body.frustumCulled = false;
    g.add(body);

    final k = _r / math.sqrt(3);
    final corners = [
      [k, k, k],
      [k, -k, -k],
      [-k, k, -k],
      [-k, -k, k],
    ];
    final mats = <int, three.MeshPhongMaterial>{};
    three.MeshPhongMaterial mat(int c, double opacity, int shin) => mats.putIfAbsent(
          c * 1000 + (opacity * 100).round() + shin,
          () => three.MeshPhongMaterial.fromMap({
            'color': c,
            'shininess': shin,
            'transparent': true,
            'opacity': opacity,
            'side': three.DoubleSide,
          }),
        );

    final rnd = math.Random(7);
    final edge = _r * math.sqrt(8 / 3);
    const tile = 10.0, gap = 2.6, pitch = tile + gap;
    final planeGeo = three.PlaneGeometry(tile, tile);
    final insetGeo = three.PlaneGeometry(tile * 0.5, tile * 0.5);

    for (var f = 0; f < 4; f++) {

      final opp = corners[f];
      final others = [for (var i = 0; i < 4; i++) if (i != f) corners[i]];
      final n = _norm([-opp[0], -opp[1], -opp[2]]);
      final cx = (others[0][0] + others[1][0] + others[2][0]) / 3;
      final cy = (others[0][1] + others[1][1] + others[2][1]) / 3;
      final cz = (others[0][2] + others[1][2] + others[2][2]) / 3;

      final xAxis = _norm(_cross([0, 1, 0], n));
      final yAxis = _cross(n, xAxis);
      final tri = [
        for (final p in others)
          [
            (p[0] - cx) * xAxis[0] + (p[1] - cy) * xAxis[1] + (p[2] - cz) * xAxis[2],
            (p[0] - cx) * yAxis[0] + (p[1] - cy) * yAxis[1] + (p[2] - cz) * yAxis[2],
          ],
      ];

      final face = three.Group();
      face.position.setValues(cx * 1.012, cy * 1.012, cz * 1.012); 
      face.lookAt(three.Vector3(cx * 2, cy * 2, cz * 2));

      final span = (edge / pitch).ceil();
      for (var i = -span; i <= span; i++) {
        for (var j = -span; j <= span; j++) {
          final x = i * pitch, y = j * pitch;
          const h = tile / 2;
          if (!(_inTri(tri, x - h, y - h) &&
              _inTri(tri, x + h, y - h) &&
              _inTri(tri, x - h, y + h) &&
              _inTri(tri, x + h, y + h))) {
            continue;
          }
          final c = _palette[rnd.nextInt(_palette.length)];
          final style = rnd.nextInt(4); 
          final m = three.Mesh(
            planeGeo,
            mat(c, style == 1 ? 0.4 : (style == 2 ? 0.75 : 0.55), style == 1 ? 20 : 160),
          );
          m.position.setValues(x, y, 0);
          m.frustumCulled = false;
          face.add(m);
          if (style == 3) {
            final inset = three.Mesh(insetGeo, mat(_palette[rnd.nextInt(_palette.length)], 0.6, 200));
            inset.position.setValues(x, y, 0.35);
            inset.frustumCulled = false;
            face.add(inset);
          }
        }
      }
      g.add(face);
    }
    g.position.setValues(0, 0, 0);
    return g;
  }

  static List<double> _norm(List<double> v) {
    final l = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    return [v[0] / l, v[1] / l, v[2] / l];
  }

  static List<double> _cross(List<double> a, List<double> b) =>
      [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];

  static bool _inTri(List<List<double>> t, double x, double y) {
    double s(List<double> a, List<double> b) => (b[0] - a[0]) * (y - a[1]) - (b[1] - a[1]) * (x - a[0]);
    final d0 = s(t[0], t[1]), d1 = s(t[1], t[2]), d2 = s(t[2], t[0]);
    final neg = d0 < 0 || d1 < 0 || d2 < 0;
    final pos = d0 > 0 || d1 > 0 || d2 > 0;
    return !(neg && pos);
  }

  Future<void> _addBrochureText() async {
    try {
      final loader = TYPRLoader();
      final font = await loader.fromAsset('assets/fonts/LiberationSans-Bold.ttf');
      loader.dispose();
      if (_disposed || font == null || _tetra == null) return;
      final geo = TextGeometry(
        'Brochure',
        TextGeometryOptions(font: font, size: 11, depth: 5, curveSegments: 4),
      );
      geo.computeBoundingBox();
      final bb = geo.boundingBox!;
      final m = three.Mesh(
        geo,
        three.MeshPhongMaterial.fromMap({'color': 0xFFE0A3, 'shininess': 90, 'emissive': 0x3A2A10}),
      );
      m.position.setValues(-(bb.max.x + bb.min.x) / 2, -(bb.max.y + bb.min.y) / 2 - 6, -(bb.max.z + bb.min.z) / 2);
      m.frustumCulled = false;
      if (!_disposed) _tetra!.add(m);
    } catch (e) {
      debugPrint('StageScene text: $e');
    }
  }

  Future<void> _loadMosaic() async {
    try {
      final map = await three.TextureLoader().fromBytes(await _mosaicPng());
      final m = _bodyMaterial;
      if (_disposed || m == null || map == null) return;
      m.color = three.Color.fromHex32(0xFFFFFF);
      m.map = map;
      m.opacity = 0.85;
      m.needsUpdate = true;
    } catch (e) {
      debugPrint('StageScene mosaic: $e');
    }
  }

  Future<void> _loadPanorama() async {
    three.Texture? tex;

    final misses = <String>[];
    for (final path in const ['assets/images/13.jpg', 'assets/images/13.jpg']) {
      try {
        tex = await three.TextureLoader().fromBytes(await assetAsPanoramaPng(path));
        if (tex != null) {
          panoStatus = 'asset ${path.split('/').last}';
          break;
        }
      } catch (e) {
        misses.add(path.split('/').last);
        debugPrint('StageScene panorama: $path: $e');
      }
    }
    if (tex == null) {
      try {
        tex = await three.TextureLoader().fromBytes(await _panoramaPng());
        if (tex != null) panoStatus = 'generated (not found: ${misses.join(', ')})';
      } catch (e) {
        panoStatus = 'failed: $e';
        debugPrint('StageScene panorama: $e');
      }
    }
    if (_disposed || tex == null) {
      if (tex == null && !panoStatus.startsWith('failed')) panoStatus = 'failed';
      return;
    }
    final m = _pano?.material as three.MeshBasicMaterial?;
    if (m == null) return;
    m.color = three.Color.fromHex32(0xFFFFFF);
    m.map = tex;
    m.needsUpdate = true;
  }
}

Future<Uint8List>? _panoCache;
Future<Uint8List> _panoramaPng() => _panoCache ??= _renderPanorama(2048, 1024);

Future<Uint8List> _renderPanorama(int w, int h) async {
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  final W = w.toDouble(), H = h.toDouble();
  c.drawRect(
    ui.Rect.fromLTWH(0, 0, W, H),
    ui.Paint()
      ..shader = ui.Gradient.linear(const ui.Offset(0, 0), ui.Offset(0, H), const [
        ui.Color(0xFF0B1030),
        ui.Color(0xFF3B3F8C),
        ui.Color(0xFFE0788A),
        ui.Color(0xFFFFC27A),
        ui.Color(0xFF15324A),
        ui.Color(0xFF07131F),
      ], const [0.0, 0.22, 0.38, 0.5, 0.52, 1.0]),
  );
  final rnd = math.Random(5);
  for (var i = 0; i < 420; i++) {
    c.drawCircle(
      ui.Offset(rnd.nextDouble() * W, rnd.nextDouble() * H * 0.34),
      0.6 + rnd.nextDouble() * 1.4,
      ui.Paint()..color = ui.Color.fromARGB(120 + rnd.nextInt(130), 255, 255, 255),
    );
  }
  c.drawCircle(
    ui.Offset(W * 0.5, H * 0.46),
    70,
    ui.Paint()
      ..color = const ui.Color(0xFFFFE9B0)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 24),
  );
  c.drawCircle(ui.Offset(W * 0.5, H * 0.46), 46, ui.Paint()..color = const ui.Color(0xFFFFF3CF));
  const shades = [0xFF2B2F55, 0xFF1D2144, 0xFF11142E];
  for (var layer = 0; layer < 3; layer++) {
    final path = ui.Path()..moveTo(0, H * 0.52);
    final base = H * (0.40 + layer * 0.045);
    for (var x = 0.0; x <= W; x += 16) {
      final y = base +
          math.sin(x / W * math.pi * 2 * (3 + layer) + layer) * 38 +
          math.sin(x / W * math.pi * 2 * (11 + layer * 3)) * 12;
      path.lineTo(x, y);
    }
    path.lineTo(W, H * 0.52);
    path.close();
    c.drawPath(path, ui.Paint()..color = ui.Color(shades[layer]));
  }
  for (var i = 0; i < 160; i++) {
    final y = H * 0.53 + rnd.nextDouble() * H * 0.3;
    final x = rnd.nextDouble() * W;
    c.drawLine(
      ui.Offset(x, y),
      ui.Offset(x + 20 + rnd.nextDouble() * 80, y),
      ui.Paint()
        ..color = ui.Color.fromARGB(40 + rnd.nextInt(50), 255, 200, 140)
        ..strokeWidth = 1.5,
    );
  }
  final img = await rec.endRecording().toImage(w, h);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<Uint8List>? _mosaicCache;
Future<Uint8List> _mosaicPng() => _mosaicCache ??= _renderMosaicPng(18, 32);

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
