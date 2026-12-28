# animated_splash_themes

A Flutter package providing richly animated splash screens with 6 built-in styles.

## Styles

<table>
  <tr>
    <th>particles</th>
    <th>neon</th>
    <th>grid</th>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/piro-hiroki/animated_splash_themes/main/doc/particles.gif" width="220" alt="particles style"></td>
    <td align="center"><img src="https://raw.githubusercontent.com/piro-hiroki/animated_splash_themes/main/doc/neon.gif" width="220" alt="neon style"></td>
    <td align="center"><img src="https://raw.githubusercontent.com/piro-hiroki/animated_splash_themes/main/doc/grid.gif" width="220" alt="grid style"></td>
  </tr>
  <tr>
    <td>Teal gradient with floating particles and glow effects</td>
    <td>Dark background with neon glow, corner brackets, and scan lines</td>
    <td>Light gray with grid background and orbital animation</td>
  </tr>
  <tr>
    <th>bounce</th>
    <th>expand</th>
    <th>aurora</th>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/piro-hiroki/animated_splash_themes/main/doc/bounce.gif" width="220" alt="bounce style"></td>
    <td align="center"><img src="https://raw.githubusercontent.com/piro-hiroki/animated_splash_themes/main/doc/expand.gif" width="220" alt="expand style"></td>
    <td align="center"><img src="https://raw.githubusercontent.com/piro-hiroki/animated_splash_themes/main/doc/aurora.gif" width="220" alt="aurora style"></td>
  </tr>
  <tr>
    <td>Colorful gradient with jumping icon and rotating ring</td>
    <td>X-style zoom-out where the app name scales up and reveals the home screen (icon optional)</td>
    <td>Night sky with flowing aurora ribbons, twinkling stars, and a softly glowing icon</td>
  </tr>
</table>

`random` — randomly picks one of the above at runtime.

## Installation

```yaml
dependencies:
  animated_splash_themes: ^1.2.0
```

## Usage

```dart
import 'package:animated_splash_themes/animated_splash_themes.dart';

MaterialApp(
  home: AnimatedSplashScreen(
    appName: 'My App',
    appSubtitle: 'POWERED BY AI',        // optional
    iconPath: 'assets/images/icon.png',
    theme: SplashStyle.random,
    nextScreen: const HomePage(),
  ),
)
```

### Specific style

```dart
AnimatedSplashScreen(
  appName: 'My App',
  iconPath: 'assets/images/icon.png',
  theme: SplashStyle.neon,
  nextScreen: const HomePage(),
)
```

### Custom colors

```dart
AnimatedSplashScreen(
  appName: 'My App',
  iconPath: 'assets/images/icon.png',
  theme: SplashStyle.neon,
  backgroundColors: [Color(0xFF1A0030), Color(0xFF0D001A)],
  accentColor: Colors.purple,
  nextScreen: const HomePage(),
)
```

### Aurora style

The aurora ribbons are tinted from `accentColor` (the other ribbons are hue-shifted from it), so one color re-themes the whole sky.

```dart
AnimatedSplashScreen(
  appName: 'My App',
  iconPath: 'assets/images/icon.png',
  theme: SplashStyle.aurora,
  accentColor: const Color(0xFFFF7AD9), // optional: pink aurora
  nextScreen: const HomePage(),
)
```

### Expand style (icon optional)

```dart
AnimatedSplashScreen(
  appName: 'My App',
  appSubtitle: 'POWERED BY AI',
  theme: SplashStyle.expand,
  // iconPath: 'assets/images/icon.png', // optional
  nextScreen: const HomePage(),
)
```

### Custom duration

```dart
AnimatedSplashScreen(
  appName: 'My App',
  iconPath: 'assets/images/icon.png',
  theme: SplashStyle.particles,
  duration: const Duration(milliseconds: 3000),
  transitionDuration: const Duration(milliseconds: 800),
  nextScreen: const HomePage(),
)
```

## Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `appName` | `String` | ✓ | — | Main app name displayed on splash |
| `appSubtitle` | `String?` | | — | Subtitle text below app name |
| `iconPath` | `String?` | ✓ ᵃ | — | Asset path to the app icon. Required for all styles except `expand` |
| `nextScreen` | `Widget` | ✓ | — | Screen to navigate to after splash |
| `theme` | `SplashStyle` | | `SplashStyle.random` | Which style to display |
| `duration` | `Duration` | | `2650ms` | How long to show the splash |
| `transitionDuration` | `Duration` | | `1200ms` | Fade transition to next screen |
| `backgroundColors` | `List<Color>?` | | style default | Background gradient colors |
| `accentColor` | `Color?` | | style default | Accent / glow color |

## Notes

- The icon image should be square (recommended: 160×160 or larger)
- Status bar style is automatically managed per style (Neon and Aurora use light icons)
- All animations are pure Flutter — no native dependencies required
