import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter/widgets.dart';
import 'package:textura/textura.dart';
import 'package:three_js/three_js.dart' as three;
import 'package:three_js_geometry/three_js_geometry.dart';

Future<Uint8List> _rubikPng(int kind, {int grid = 18, int cell = 32}) async {
  const metals = [0xFF14305E, 0xFF14502F, 0xFF3E1F5C, 0xFF8C5A2B]; 
  const mattes = [0xFFD9C9A8, 0xFFA67C52]; 
  final rnd = math.Random(11);
  final size = (grid * cell).toDouble();
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  final bg = kind == 0 ? const ui.Color(0xFF07080A) : const ui.Color(0xFF000000);
  c.drawRect(ui.Rect.fromLTWH(0, 0, size, size), ui.Paint()..color = bg);

  for (var gy = 0; gy < grid; gy++) {
    for (var gx = 0; gx < grid; gx++) {

      final matte = rnd.nextDouble() < 0.06;
      final base = matte ? mattes[rnd.nextInt(mattes.length)] : metals[rnd.nextInt(metals.length)];
      final jitter = rnd.nextDouble();
      final protruded = !matte && rnd.nextDouble() < 0.25;

      final l = gx * cell + (gx % 3 == 0 ? 4.0 : 1.5);
      final t = gy * cell + (gy % 3 == 0 ? 4.0 : 1.5);
      final r = (gx + 1) * cell - (gx % 3 == 2 ? 4.0 : 1.5);
      final b = (gy + 1) * cell - (gy % 3 == 2 ? 4.0 : 1.5);
      final rect = ui.Rect.fromLTRB(l, t, r, b);

      if (kind != 0) {
        final v = switch (kind) {
          1 => matte ? 10 : 230,
          2 => matte ? 235 : 70 + (jitter * 40).round(),
          _ => protruded ? 255 : 100,
        };
        c.drawRect(rect, ui.Paint()..color = ui.Color.fromARGB(255, v, v, v));
        continue;
      }

      final col = ui.Color(base);
      if (matte) {
        c.drawRect(rect, ui.Paint()..color = col);
      } else {
        final light = ui.Color.lerp(col, const ui.Color(0xFFFFFFFF), 0.35 + jitter * 0.2)!;
        final dark = ui.Color.lerp(col, const ui.Color(0xFF000000), 0.35)!;
        c.drawRect(
          rect,
          ui.Paint()
            ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, [light, col, dark], [0.0, 0.45, 1.0]),
        );
        c.drawLine(rect.topLeft, rect.topRight, ui.Paint()..color = const ui.Color(0x66FFFFFF)..strokeWidth = 1.5);
        c.drawLine(rect.topLeft, rect.bottomLeft, ui.Paint()..color = const ui.Color(0x44FFFFFF)..strokeWidth = 1.5);
      }
    }
  }
  final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<void>? _gridFont;
Future<void> _loadGridFont() => _gridFont ??= (() async {
      final loader = FontLoader('GridFontBold')..addFont(rootBundle.load('assets/fonts/LiberationSans-Bold.ttf'));
      await loader.load();
    })();

Future<({Uint8List png, int cols, int rows})> _nameGridPng(String label, {int maxCols = 12, int tile = 72}) async {
  await _loadGridFont();
  final chars = label.toUpperCase().split('');
  final cols = math.max(1, math.min(chars.length, maxCols));
  final rows = math.max(1, (chars.length / maxCols).ceil());
  final w = cols * tile, h = rows * tile;
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec);
  const wheat = ui.Color(0xFFF5DEB3);

  for (var i = 0; i < chars.length; i++) {
    final x = (i % cols) * tile.toDouble();
    final y = (i ~/ cols) * tile.toDouble();
    final r = ui.Rect.fromLTWH(x + 3, y + 3, tile - 6.0, tile - 6.0);
    c.drawRRect(
      ui.RRect.fromRectAndRadius(r, const ui.Radius.circular(6)),
      ui.Paint()
        ..shader = ui.Gradient.linear(
            r.topLeft, r.bottomRight, const [ui.Color(0xFF3A404E), ui.Color(0xFF1A1D26), ui.Color(0xFF0F1118)], const [0.0, 0.55, 1.0]),
    );
    c.drawRRect(
      ui.RRect.fromRectAndRadius(r, const ui.Radius.circular(6)),
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const ui.Color(0x88F5DEB3),
    );
    if (chars[i].trim().isEmpty) continue;
    final pb = ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: ui.TextAlign.center, fontFamily: 'GridFontBold', fontSize: 44))
      ..pushStyle(ui.TextStyle(color: wheat, fontFamily: 'GridFontBold', fontSize: 44, fontWeight: ui.FontWeight.bold))
      ..addText(chars[i]);
    final para = pb.build()..layout(ui.ParagraphConstraints(width: tile.toDouble()));
    c.drawParagraph(para, ui.Offset(x, y + (tile - para.height) / 2));
  }
  final img = await rec.endRecording().toImage(w, h);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return (png: data!.buffer.asUint8List(), cols: cols, rows: rows);
}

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
  three.Group? _grid;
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
      _threeJs.camera.position.setValues(0, 40, 330);
      _threeJs.camera.lookAt(three.Vector3(0, 40, 0));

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
      _fixTetraUvs(_tetra!.geometry);
      _tetra!.position.setValues(0, 75, 0);
      _threeJs.scene.add(_tetra!);

      try {
        // Coloured projector aimed at the tetrahedron.
        final projector = three.SpotLight(0xFF9A3C, 3.0, 900, math.pi / 7, 0.45, 1.0);
        projector.position.setValues(-170, 170, 220);
        projector.target?.position.setValues(0, 75, 0);
        if (projector.target != null) _threeJs.scene.add(projector.target!);
        _threeJs.scene.add(projector);
      } catch (e) {
        debugPrint('GeometryStage projector: $e');
      }

      final violet = three.PointLight(0x8A4BFF, 1.4);
      violet.position.setValues(-120, 40, 120);
      _threeJs.scene.add(violet);
      final teal = three.PointLight(0x1FB5A0, 1.2);
      teal.position.setValues(130, 10, 100);
      _threeJs.scene.add(teal);

      _threeJs.addAnimationEvent((dt) {
        final t = DateTime.now().millisecondsSinceEpoch * 0.001;
        _tetra?.rotation.y = t * 0.9;
        _tetra?.rotation.x = t * 0.45;
        _grid?.rotation.y = math.sin(t * 0.8) * 0.3;
      });
    } catch (e, st) {
      debugPrint('GeometryStage setup: $e\n$st');
    }
    Future<void>.microtask(_loadExtras);
  }

  void _fixTetraUvs(dynamic geometry) {
    try {
      final dynamic uv = geometry.attributes['uv'];
      if (uv == null) return;
      final int count = uv.count as int;
      const tri = [0.05, 0.05, 0.95, 0.05, 0.5, 0.95];
      for (var i = 0; i < count; i++) {
        final k = (i % 3) * 2;
        uv.setXY(i, tri[k], tri[k + 1]);
      }
      uv.needsUpdate = true;
    } catch (e) {
      debugPrint('GeometryStage uv: $e');
    }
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
      final map = await loader.fromBytes(await _rubikPng(0));
      final metal = await loader.fromBytes(await _rubikPng(1));
      final rough = await loader.fromBytes(await _rubikPng(2));
      final bump = await loader.fromBytes(await _rubikPng(3));
      if (_gone) return;
      final m = _tetraMaterial;
      if (m != null && map != null) {
        m.color = three.Color.fromHex32(0xFFFFFF);
        m.map = map;
        m.metalnessMap = metal;
        m.roughnessMap = rough;
        m.bumpMap = bump;
        m.bumpScale = 3.0; // raise for taller protrusions
        m.metalness = 1.0;
        m.roughness = 1.0;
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
    final atlas = await _nameGridPng(widget.label);
    final tex = await three.TextureLoader().fromBytes(atlas.png);
    if (_gone || tex == null) return;

    const pitch = 14.0;
    final panelW = atlas.cols * pitch;
    final panelH = atlas.rows * pitch;

    final mat = three.MeshPhongMaterial.fromMap({'color': 0xFFFFFF});
    mat.map = tex;
    mat.needsUpdate = true;

    final panel = three.Mesh(three.BoxGeometry(panelW, panelH, 1.2), mat);
    final group = three.Group();
    group.add(panel);
    group.position.setValues(0, 6 - panelH / 2, 0);
    if (_gone) return;
    _threeJs.scene.add(group);
    _grid = group;
  }

  @override
  Widget build(BuildContext context) => Textura(
        textureType: TextureType.steel,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: Semantics(label: '3D geometry: ${widget.label}', child: _threeJs.build()),
          ),
        ),
      );
}
