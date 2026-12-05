import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:three_js/three_js.dart' as three;
import 'package:three_js_geometry/three_js_geometry.dart';
import 'package:three_js_text/three_js_text.dart';

Future<Uint8List> _mosaicPng(int kind, {int grid = 16, int cell = 32}) async {
  const metals = [0xFF14305E, 0xFF14502F, 0xFF3E1F5C, 0xFF8C5A2B];
  const mattes = [0xFFD9C9A8, 0xFFA67C52];
  final rnd = math.Random(7); // same seed => same layout for every map
  final size = (grid * cell).toDouble();
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  c.drawRect(ui.Rect.fromLTWH(0, 0, size, size), ui.Paint()..color = const ui.Color(0xFF0A0A0C));
  for (var gy = 0; gy < grid; gy++) {
    for (var gx = 0; gx < grid; gx++) {
      final matte = rnd.nextDouble() < 0.07;
      final base = matte ? mattes[rnd.nextInt(mattes.length)] : metals[rnd.nextInt(metals.length)];
      final jitter = rnd.nextDouble();
      final r = ui.Rect.fromLTWH(gx * cell + 1.5, gy * cell + 1.5, cell - 3.0, cell - 3.0);
      if (kind == 1 || kind == 2) {
        final v = kind == 1 ? (matte ? 10 : 230) : (matte ? 235 : 70 + (jitter * 40).round());
        c.drawRect(r, ui.Paint()..color = ui.Color.fromARGB(255, v, v, v));
        continue;
      }
      final col = ui.Color(base);
      if (matte) {
        c.drawRect(r, ui.Paint()..color = col);
      } else {
        final light = ui.Color.lerp(col, const ui.Color(0xFFFFFFFF), 0.35 + jitter * 0.2)!;
        final dark = ui.Color.lerp(col, const ui.Color(0xFF000000), 0.35)!;
        c.drawRect(
          r,
          ui.Paint()
            ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [light, col, dark], [0.0, 0.45, 1.0]),
        );
        c.drawLine(r.topLeft, r.topRight, ui.Paint()..color = const ui.Color(0x66FFFFFF)..strokeWidth = 1.5);
        c.drawLine(r.topLeft, r.bottomLeft, ui.Paint()..color = const ui.Color(0x44FFFFFF)..strokeWidth = 1.5);
      }
    }
  }
  final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// A rotating TetrahedronGeometry (three_js_geometry) with the application
/// type extruded below it as TextGeometry (three_js_text).
class GeometryStage extends StatefulWidget {
  final String label;
  final double height;
  const GeometryStage({super.key, required this.label, this.height = 260});

  @override
  State<GeometryStage> createState() => _GeometryStageState();
}

class _GeometryStageState extends State<GeometryStage> {
  late final three.ThreeJS _threeJs;
  three.Mesh? _tetra;
  three.Mesh? _text;
  three.MeshStandardMaterial? _tetraMaterial;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _threeJs = three.ThreeJS(
      onSetupComplete: () {
        if (mounted) setState(() {});
      },
      setup: _setup,
      settings: three.Settings(),
    );
  }

  @override
  void dispose() {
    _gone = true;
    _threeJs.dispose();
    super.dispose();
  }

  Future<void> _setup() async {
    try {
      _threeJs.camera = three.PerspectiveCamera(40, _threeJs.width / _threeJs.height, 1, 2000);
      _threeJs.camera.position.setValues(0, 20, 320);
      _threeJs.camera.lookAt(three.Vector3(0, -20, 0));

      _threeJs.scene = three.Scene();
      _threeJs.scene.background = three.Color.fromHex32(0x0C0E12); // replaced by 13.jpg once loaded

      _threeJs.scene.add(three.AmbientLight(0xcccccc, 0.5));
      final point = three.PointLight(0xffffff, 1.2);
      point.position.setValues(80, 120, 180);
      _threeJs.scene.add(point);

      _tetraMaterial = three.MeshStandardMaterial.fromMap(
        {'color': 0x8C5A2B, 'metalness': 0.7, 'roughness': 0.4, 'flatShading': true},
      );
      _tetra = three.Mesh(TetrahedronGeometry(55, 0), _tetraMaterial);
      _tetra!.position.setValues(0, 55, 0);
      _threeJs.scene.add(_tetra!);

      try {
  
        final projector = three.SpotLight(0xFF9A3C, 3.0, 900, math.pi / 7, 0.45, 1.0);
        projector.position.setValues(-170, 150, 220);
        projector.target?.position.setValues(0, 55, 0);
        if (projector.target != null) _threeJs.scene.add(projector.target!);
        _threeJs.scene.add(projector);
      } catch (e) {
        debugPrint('GeometryStage projector: $e');
      }

      _threeJs.addAnimationEvent((dt) {
        final t = DateTime.now().millisecondsSinceEpoch * 0.001;
        _tetra?.rotation.y = t * 0.9;
        _tetra?.rotation.x = t * 0.45;
        _text?.rotation.y = math.sin(t * 0.8) * 0.35;
      });
    } catch (e, st) {
      debugPrint('GeometryStage setup: $e\n$st');
    }
    Future<void>.microtask(_loadExtras);
  }

  Future<void> _loadExtras() async {

    try {
      final bg = await three.TextureLoader().fromAsset('assets/images/13.jpg');
      if (_gone) return;
      if (bg != null) _threeJs.scene.background = bg;
    } catch (e) {
      debugPrint('GeometryStage background: $e');
    }

    try {
      final loader = three.TextureLoader();
      final map = await loader.fromBytes(await _mosaicPng(0));
      final metal = await loader.fromBytes(await _mosaicPng(1));
      final rough = await loader.fromBytes(await _mosaicPng(2));
      if (_gone) return;
      final m = _tetraMaterial;
      if (m != null && map != null) {
        m.color = three.Color.fromHex32(0xFFFFFF);
        m.map = map;
        m.metalnessMap = metal;
        m.roughnessMap = rough;
        m.metalness = 1.0;
        m.roughness = 1.0;
        m.needsUpdate = true;
      }
    } catch (e) {
      debugPrint('GeometryStage mosaic: $e');
    }

    try {
      final loader = TYPRLoader();
      final font = await loader.fromAsset('assets/fonts/LiberationSans-Bold.ttf');
      loader.dispose();
      if (_gone || font == null) return;
      final geo = TextGeometry(
        widget.label.toUpperCase(),
        TextGeometryOptions(font: font, size: 14, depth: 4, curveSegments: 4),
      );
      geo.computeBoundingBox();
      final w = geo.boundingBox!.max.x - geo.boundingBox!.min.x;
      final textMaterial = three.MeshPhongMaterial.fromMap({'color': 0xC4C8D0, 'flatShading': true});
      final mesh = three.Mesh(geo, textMaterial);
      final scale = math.min(1.0, 300 / w);
      mesh.scale.setValues(scale, scale, scale);
      mesh.position.setValues(-0.5 * w * scale, -45, 0);
      _threeJs.scene.add(mesh);
      _text = mesh;
    } catch (e) {
      debugPrint('GeometryStage text: $e');
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Semantics(label: '3D geometry: ${widget.label}', child: _threeJs.build()),
      );
}
