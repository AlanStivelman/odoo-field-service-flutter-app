// Draws the neutral placeholder icon and splash image (a wrench and a map pin) into assets/branding/.
// No copyrighted artwork, no external tools: pure Dart with the `image` package.
//
//   dart run tools/make_placeholder_icon.dart [--color "#0f766e"]
//
// Replace the generated PNGs with your own brand artwork (or use `tools/setup.dart --icon your.png`).

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  var hex = '#0F766E';
  final i = args.indexOf('--color');
  if (i >= 0 && i + 1 < args.length) hex = args[i + 1];
  final base = int.parse(hex.replaceFirst('#', ''), radix: 16);
  final bg = img.ColorRgba8((base >> 16) & 0xFF, (base >> 8) & 0xFF, base & 0xFF, 255);

  Directory('assets/branding').createSync(recursive: true);

  // 1. Launcher icon: full-bleed background with the mark (iOS applies its own rounded mask).
  final icon = _canvas(bg, background: true, scale: 1.0);
  File('assets/branding/icon.png').writeAsBytesSync(img.encodePng(icon));

  // 2. Adaptive icon foreground (Android): transparent, mark inside the 66 % safe zone.
  final fg = _canvas(bg, background: false, scale: 0.62);
  File('assets/branding/icon_foreground.png').writeAsBytesSync(img.encodePng(fg));

  // 3. Splash: the white mark on transparent.
  final splash = _canvas(bg, background: false, scale: 0.8);
  File('assets/branding/splash.png').writeAsBytesSync(img.encodePng(img.copyResize(splash, width: 512, interpolation: img.Interpolation.average)));

  stdout.writeln('Wrote assets/branding/icon.png, icon_foreground.png and splash.png');
}

img.Image _canvas(img.ColorRgba8 bg, {required bool background, required double scale}) {
  const out = 1024;
  const ss = 2; // supersampling for smooth edges
  const size = out * ss;
  final base = img.Image(width: size, height: size, numChannels: 4);
  if (background) {
    // Soft vertical gradient: lighter at the top.
    for (var y = 0; y < size; y++) {
      final t = y / size;
      final c = img.ColorRgba8(
        (bg.r + (255 - bg.r) * 0.18 * (1 - t)).round(),
        (bg.g + (255 - bg.g) * 0.18 * (1 - t)).round(),
        (bg.b + (255 - bg.b) * 0.18 * (1 - t)).round(),
        255,
      );
      for (var x = 0; x < size; x++) {
        base.setPixel(x, y, c);
      }
    }
  }

  final white = img.ColorRgba8(255, 255, 255, 255);
  final s = size * scale / 1024.0; // drawing unit: 1024-space scaled
  final ox = (size - 1024 * s) / 2;
  final oy = (size - 1024 * s) / 2;
  int px(double v) => (ox + v * s).round();
  int py(double v) => (oy + v * s).round();
  int len(double v) => (v * s).round();
  img.Point pt(double x, double y) => img.Point(px(x), py(y));

  // --- Wrench layer (diagonal, head at the upper right) ---
  final wrench = img.Image(width: size, height: size, numChannels: 4);
  const ex = 320.0, ey = 905.0, hx = 835.0, hy = 390.0;
  final dx = hx - ex, dy = hy - ey;
  final norm = math.sqrt(dx * dx + dy * dy);
  final ux = dx / norm, uy = dy / norm; // along the handle
  final vx = -uy, vy = ux; // across
  const half = 52.0;
  img.fillPolygon(wrench, vertices: [pt(ex + vx * half, ey + vy * half), pt(hx + vx * half, hy + vy * half), pt(hx - vx * half, hy - vy * half), pt(ex - vx * half, ey - vy * half)], color: white);
  img.fillCircle(wrench, x: px(ex), y: py(ey), radius: len(half), color: white, antialias: true);
  img.fillCircle(wrench, x: px(hx), y: py(hy), radius: len(150), color: white, antialias: true);
  // Open jaw: a slot cut into the head along the handle axis.
  final slot = <img.Point>[
    pt(hx + ux * 40 - vx * 50, hy + uy * 40 - vy * 50),
    pt(hx + ux * 200 - vx * 50, hy + uy * 200 - vy * 50),
    pt(hx + ux * 200 + vx * 50, hy + uy * 200 + vy * 50),
    pt(hx + ux * 40 + vx * 50, hy + uy * 40 + vy * 50),
  ];
  _clearPolygon(wrench, slot);

  // --- Pin layer ---
  final pin = img.Image(width: size, height: size, numChannels: 4);
  const cx = 375.0, cy = 385.0, r = 205.0;
  void shape(img.Image target, double grow, img.Color color) {
    img.fillCircle(target, x: px(cx), y: py(cy), radius: len(r + grow), color: color, antialias: true);
    final h = r + grow;
    img.fillPolygon(target, vertices: [pt(cx - h * 0.87, cy + h * 0.5), pt(cx, cy + 330 + grow), pt(cx + h * 0.87, cy + h * 0.5)], color: color);
  }

  // Cut a ring around the pin out of the wrench, so the two shapes stay readable.
  final ring = img.Image(width: size, height: size, numChannels: 4);
  shape(ring, 36, white);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (ring.getPixel(x, y).a > 0) wrench.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
  shape(pin, 0, white);
  _clearCircle(pin, px(cx), py(cy), len(86));

  img.compositeImage(base, wrench);
  img.compositeImage(base, pin);
  return img.copyResize(base, width: out, height: out, interpolation: img.Interpolation.average);
}

void _clearPolygon(img.Image image, List<img.Point> pts) {
  final minY = pts.map((p) => p.y).reduce(math.min).toInt();
  final maxY = pts.map((p) => p.y).reduce(math.max).toInt();
  final minX = pts.map((p) => p.x).reduce(math.min).toInt();
  final maxX = pts.map((p) => p.x).reduce(math.max).toInt();
  bool inside(num x, num y) {
    var c = false;
    for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) {
      final xi = pts[i].x, yi = pts[i].y, xj = pts[j].x, yj = pts[j].y;
      if (((yi > y) != (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) c = !c;
    }
    return c;
  }

  for (var y = math.max(0, minY); y <= math.min(image.height - 1, maxY); y++) {
    for (var x = math.max(0, minX); x <= math.min(image.width - 1, maxX); x++) {
      if (inside(x, y)) image.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
}

void _clearCircle(img.Image image, int cx, int cy, int r) {
  for (var y = cy - r; y <= cy + r; y++) {
    for (var x = cx - r; x <= cx + r; x++) {
      if (x < 0 || y < 0 || x >= image.width || y >= image.height) continue;
      if ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r) image.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
}
