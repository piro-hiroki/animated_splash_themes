import 'dart:convert';

import 'package:animated_splash_themes/animated_splash_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 1×1 の透明 PNG。テストではアイコンの中身は問わない
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _IconBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object>{})!;
    }
    return ByteData.sublistView(Uint8List.fromList(_pixel));
  }
}

Widget _app(SplashStyle style, {Color? accentColor}) {
  return DefaultAssetBundle(
    bundle: _IconBundle(),
    child: MaterialApp(
      home: AnimatedSplashScreen(
        appName: 'My App',
        appSubtitle: 'SUBTITLE',
        iconPath: 'assets/icon.png',
        theme: style,
        accentColor: accentColor,
        duration: const Duration(milliseconds: 2000),
        transitionDuration: const Duration(milliseconds: 300),
        nextScreen: const Scaffold(body: Text('home')),
      ),
    ),
  );
}

void main() {
  final styles = SplashStyle.values.where((s) => s != SplashStyle.random);

  for (final style in styles) {
    testWidgets('${style.name}: 表示して次の画面へ進む', (tester) async {
      await tester.pumpWidget(_app(style));
      expect(find.text('My App'), findsOneWidget);

      // アニメーションの途中のコマも例外なく描けること
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('home'), findsOneWidget);
      expect(find.byType(AnimatedSplashScreen), findsNothing);
    });
  }

  testWidgets('aurora: 小さい画面でもはみ出さない', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester
        .pumpWidget(_app(SplashStyle.aurora, accentColor: Colors.pinkAccent));
    await tester.pump(const Duration(milliseconds: 1600));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
  });
}
