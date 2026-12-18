import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

Future<Uint8List> assetAsPanoramaPng(String path) async {
  final data = (await rootBundle.load(path)).buffer.asUint8List();
  var codec = await ui.instantiateImageCodec(data);
  var frame = await codec.getNextFrame();
  if (frame.image.width > 2048) {
    frame.image.dispose();
    codec = await ui.instantiateImageCodec(data, targetWidth: 2048);
    frame = await codec.getNextFrame();
  }
  final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  if (png == null) throw StateError('could not encode $path');
  return png.buffer.asUint8List();
}
