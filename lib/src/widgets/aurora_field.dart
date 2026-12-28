import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// 夜空に揺れるオーロラの帯と、瞬く星を描く背景
class AuroraField extends StatefulWidget {
  /// オーロラの基調色。残りの帯の色はここから色相をずらして作る
  final Color color;

  const AuroraField({super.key, required this.color});

  @override
  State<AuroraField> createState() => _AuroraFieldState();
}

class _AuroraFieldState extends State<AuroraField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    final rng = Random(7);
    _stars = List.generate(
        46,
        (_) => _Star(
              x: rng.nextDouble(),
              y: rng.nextDouble() * 0.78,
              radius: rng.nextDouble() * 0.9 + 0.5,
              twinkles: rng.nextInt(4) + 2,
              phase: rng.nextDouble(),
            ));
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 14))
          ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ribbons = _ribbonsFor(widget.color);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          painter: _AuroraPainter(_stars, ribbons, _ctrl.value),
        ),
      ),
    );
  }

  static List<_Ribbon> _ribbonsFor(Color base) {
    final hsl = HSLColor.fromColor(base);
    Color shifted(double degrees) =>
        hsl.withHue((hsl.hue + degrees) % 360).toColor();
    return [
      _Ribbon(
          color: shifted(112),
          baseY: 0.30,
          amplitude: 0.045,
          height: 0.30,
          waves: 0.9,
          drift: 1,
          curtains: 5,
          opacity: 0.34,
          phase: 0.15),
      _Ribbon(
          color: shifted(34),
          baseY: 0.41,
          amplitude: 0.055,
          height: 0.34,
          waves: 1.3,
          drift: -1,
          curtains: 7,
          opacity: 0.42,
          phase: 0.55),
      _Ribbon(
          color: base,
          baseY: 0.52,
          amplitude: 0.060,
          height: 0.38,
          waves: 1.1,
          drift: 2,
          curtains: 9,
          opacity: 0.62,
          phase: 0.85),
    ];
  }
}

class _Star {
  final double x;
  final double y;
  final double radius;

  /// 1周期のあいだに瞬く回数（整数にしてループの継ぎ目を消す）
  final int twinkles;
  final double phase;

  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.twinkles,
    required this.phase,
  });
}

class _Ribbon {
  final Color color;

  /// 帯の下端の高さ（画面の高さに対する割合）
  final double baseY;
  final double amplitude;
  final double height;
  final double waves;

  /// 1周期のあいだに横へ流れる回数。符号で向きが変わる（整数）
  final int drift;

  /// カーテン状の濃淡の本数
  final int curtains;
  final double opacity;
  final double phase;

  const _Ribbon({
    required this.color,
    required this.baseY,
    required this.amplitude,
    required this.height,
    required this.waves,
    required this.drift,
    required this.curtains,
    required this.opacity,
    required this.phase,
  });
}

class _AuroraPainter extends CustomPainter {
  static const _columns = 56;
  static const _tau = 2 * pi;

  final List<_Star> stars;
  final List<_Ribbon> ribbons;
  final double t;

  const _AuroraPainter(this.stars, this.ribbons, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _paintStars(canvas, size);
    for (final ribbon in ribbons) {
      _paintRibbon(canvas, size, ribbon);
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in stars) {
      final twinkle = 0.5 + 0.5 * sin(_tau * (s.twinkles * t + s.phase));
      final alpha = 0.18 + 0.72 * twinkle;
      paint.color = Colors.white.withAlpha((alpha * 255).round());
      canvas.drawCircle(
          Offset(s.x * size.width, s.y * size.height), s.radius, paint);
    }
  }

  /// 帯を「上端（透明）— 芯（発光）— 下端（透明）」の3列の頂点で張り、
  /// 頂点カラーの補間でグラデーションを作る。ぼかしフィルタを使わないので軽い
  void _paintRibbon(Canvas canvas, Size size, _Ribbon r) {
    final positions = <Offset>[];
    final colors = <Color>[];
    final indices = <int>[];
    final clear = r.color.withAlpha(0);

    for (var i = 0; i <= _columns; i++) {
      final u = i / _columns;
      final x = u * size.width;

      final sway = 0.62 * sin(_tau * (r.waves * u + r.drift * t + r.phase)) +
          0.38 * sin(_tau * (r.waves * 2.3 * u - r.drift * t + r.phase * 3));
      final bottom = (r.baseY + r.amplitude * sway) * size.height;

      final stretch = 0.82 +
          0.18 * sin(_tau * (r.waves * 1.7 * u + r.drift * t + r.phase * 2));
      final height = r.height * stretch * size.height;

      final curtain =
          0.5 + 0.5 * sin(_tau * (r.curtains * u - r.drift * t + r.phase * 5));
      final alpha = r.opacity * (0.45 + 0.55 * curtain);

      positions
        ..add(Offset(x, bottom - height))
        ..add(Offset(x, bottom - height * 0.16))
        ..add(Offset(x, bottom + height * 0.07));
      colors
        ..add(clear)
        ..add(r.color.withAlpha((alpha * 255).round()))
        ..add(clear);

      if (i < _columns) {
        final a = i * 3;
        final b = a + 3;
        indices.addAll([
          a, a + 1, b, a + 1, b + 1, b, // 上端 — 芯
          a + 1, a + 2, b + 1, a + 2, b + 2, b + 1, // 芯 — 下端
        ]);
      }
    }

    final vertices = ui.Vertices(
      VertexMode.triangles,
      positions,
      colors: colors,
      indices: indices,
    );
    // BlendMode.dst = 頂点カラーだけを使う。重なりは加算合成で光らせる
    canvas.drawVertices(
        vertices, BlendMode.dst, Paint()..blendMode = BlendMode.plus);
    vertices.dispose();
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.t != t || old.ribbons != ribbons;
}
