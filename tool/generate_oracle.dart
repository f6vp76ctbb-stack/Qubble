/// Renders the Qubbie portraits of the oracle reels
/// (tool/social_new_formats.py `oracle`): every Qubbie fully grown, in the
/// winter hat it wears while the winter event runs, drawn by the app's own
/// painter on nothing, 1080 px wide.
///
/// Not a test; run it explicitly:
///
/// ```bash
/// flutter test tool/generate_oracle.dart   # -> build/video/oracle/pet-<id>.png
/// ```
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/pet.dart';
import 'package:gridpop/ui/widgets/qubbie_art.dart';
import 'package:gridpop/ui/widgets/qubbie_picture.dart';
import 'package:gridpop/ui/widgets/qubbie_wardrobe.dart';

const double _width = 360;
const double _pixelRatio = 3;

void main() {
  for (final pet in kPetCatalog) {
    testWidgets('oracle ${pet.id}', (tester) async {
      final size = Size(_width, QubbiePicture.heightFor(_width));
      tester.view.physicalSize = size * _pixelRatio;
      tester.view.devicePixelRatio = _pixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: QubbieWardrobe(
              winterHat: true,
              child: QubbiePicture(
                species: pet.species,
                width: _width,
                pose: const QubbiePose(
                  eyes: QubbieEyes.happy,
                  mouth: QubbieMouth.grin,
                ),
              ),
            ),
          ),
        ),
      );
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: _pixelRatio);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return bytes;
      });
      final path = 'build/video/oracle/pet-${pet.id}.png';
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      // ignore: avoid_print
      print('  ✓ $path');
    });
  }
}
