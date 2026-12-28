import 'package:flutter/material.dart';
import '../widgets/aurora_field.dart';
import '../widgets/shared_widgets.dart';
import 'splash_animations.dart';

/// 夜空にオーロラが揺れるスタイル
class AuroraStyle extends StatelessWidget {
  final String appName;
  final String? appSubtitle;
  final String iconPath;
  final List<Color>? backgroundColors;
  final Color? accentColor;
  final SplashAnimations anims;

  const AuroraStyle({
    super.key,
    required this.appName,
    this.appSubtitle,
    required this.iconPath,
    required this.anims,
    this.backgroundColors,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColors = backgroundColors ??
        const [Color(0xFF040817), Color(0xFF0A1730), Color(0xFF10243F)];
    final accent = accentColor ?? const Color(0xFF5CF2B8);

    return Scaffold(
      backgroundColor: bgColors.first,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: bgColors,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: anims.iconOpacity,
                child: AuroraField(color: accent),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildIconArea(anims: anims, child: _iconDecor(accent)),
                  const SizedBox(height: 30),
                  buildAppName(
                    anims: anims,
                    appName: appName,
                    jaColor: Colors.white,
                    enColor:
                        Color.lerp(accent, Colors.white, 0.45)!.withAlpha(217),
                    enText: appSubtitle ?? '',
                  ),
                  const SizedBox(height: 22),
                  FadeTransition(
                    opacity: anims.waveOpacity,
                    child: _shimmerLine(accent),
                  ),
                  const SizedBox(height: 20),
                  FadeTransition(
                    opacity: anims.dotOpacity,
                    child:
                        buildBounceDots(Color.lerp(accent, Colors.white, 0.3)!),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ゆっくり浮き沈みし、オーロラ色の光をまとうアイコン
  Widget _iconDecor(Color accent) {
    return AnimatedBuilder(
      animation: Listenable.merge([anims.glowAnim, anims.jumpCtrl]),
      builder: (_, child) {
        final glow = 0.55 + anims.glowAnim.value * 0.45;
        final float = Curves.easeInOut.transform(anims.jumpCtrl.value) * -6;
        return Transform.translate(
          offset: Offset(0, float),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                    color: accent.withAlpha((0.42 * glow * 255).round()),
                    blurRadius: 36,
                    spreadRadius: 2),
                BoxShadow(
                    color: accent.withAlpha((0.20 * glow * 255).round()),
                    blurRadius: 80,
                    spreadRadius: 12),
                BoxShadow(
                    color: Colors.black.withAlpha(90),
                    blurRadius: 24,
                    offset: const Offset(0, 14)),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: Colors.white.withAlpha(46), width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child:
              Image.asset(iconPath, width: 150, height: 150, fit: BoxFit.cover),
        ),
      ),
    );
  }

  /// 光が左右に流れる細いライン
  Widget _shimmerLine(Color accent) {
    return AnimatedBuilder(
      animation: anims.glowCtrl,
      builder: (_, __) {
        final center =
            -0.7 + Curves.easeInOut.transform(anims.glowCtrl.value) * 1.4;
        return Container(
          width: 132,
          height: 2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1),
            gradient: LinearGradient(
              begin: Alignment(center - 1.1, 0),
              end: Alignment(center + 1.1, 0),
              colors: [
                accent.withAlpha(0),
                accent.withAlpha(110),
                Colors.white.withAlpha(235),
                accent.withAlpha(110),
                accent.withAlpha(0),
              ],
              stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
            ),
          ),
        );
      },
    );
  }
}
