// README 用プレビュー GIF の撮影用エントリポイント。
//
// 全スタイルを順番に再生し、スタイルの切れ目に単色（マゼンタ）の画面を挟む。
// `tool/record_previews.sh` がその単色を目印に録画を切り分けて doc/*.gif を作る。
import 'dart:async';

import 'package:animated_splash_themes/animated_splash_themes.dart';
import 'package:flutter/material.dart';

const _marker = Color(0xFFFF00FF);
const _markerTime = Duration(milliseconds: 900);
const _homeTime = Duration(milliseconds: 1500);
const _splash = Duration(milliseconds: 2650);
const _transition = Duration(milliseconds: 1200);

void main() => runApp(const _RecorderApp());

class _RecorderApp extends StatefulWidget {
  const _RecorderApp();

  @override
  State<_RecorderApp> createState() => _RecorderAppState();
}

class _RecorderAppState extends State<_RecorderApp> {
  final _styles =
      SplashStyle.values.where((s) => s != SplashStyle.random).toList();
  int _index = -1;
  bool _showMarker = true;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await Future.delayed(const Duration(seconds: 3));
    for (var i = 0; i < _styles.length; i++) {
      setState(() {
        _index = i;
        _showMarker = false;
      });
      await Future.delayed(_splash + _transition + _homeTime);
      setState(() => _showMarker = true);
      await Future.delayed(_markerTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _showMarker
          ? const ColoredBox(color: _marker, child: SizedBox.expand())
          : Navigator(
              key: ValueKey(_index),
              onGenerateRoute: (_) => PageRouteBuilder(
                pageBuilder: (_, __, ___) => AnimatedSplashScreen(
                  appName: 'My App',
                  appSubtitle: 'POWERED BY AI',
                  iconPath: 'assets/images/icon.png',
                  theme: _styles[_index],
                  duration: _splash,
                  transitionDuration: _transition,
                  nextScreen: const _DemoHome(),
                ),
              ),
            ),
    );
  }
}

class _DemoHome extends StatelessWidget {
  const _DemoHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: const Color(0xFFF2F2F7),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => Container(
          height: 76,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.primaries[(i * 3) % Colors.primaries.length]
                      .withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      width: 140, height: 10, color: const Color(0xFFD1D1D6)),
                  const SizedBox(height: 10),
                  Container(
                      width: 90, height: 8, color: const Color(0xFFE5E5EA)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
