import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'theme.dart';

void _ripples(Canvas c, Offset center, double maxRx, int n, double ratio, Color color,
    {double strength = 0.55}) {
  for (var i = 1; i <= n; i++) {
    final t = i / n;
    final rx = maxRx * t;
    final a = ((1 - t) * strength + 0.06).clamp(0.0, 1.0);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, maxRx * 0.007)
      ..color = color.withOpacity(a);
    c.drawOval(Rect.fromCenter(center: center, width: rx * 2, height: rx * 2 * ratio), p);
  }
}

void _drop(Canvas c, Offset o, double r) {
  c.drawCircle(
    o.translate(0, r * 0.35),
    r * 1.25,
    Paint()
      ..color = Colors.white.withOpacity(0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.7),
  );
  c.drawCircle(
    o,
    r,
    Paint()
      ..shader = ui.Gradient.radial(
        o.translate(-r * 0.3, -r * 0.4),
        r * 1.5,
        [
          Colors.white.withOpacity(0.95),
          const Color(0xFFDDE9F5).withOpacity(0.85),
          const Color(0xFF9DB6D0).withOpacity(0.92),
        ],
        [0.0, 0.55, 1.0],
      ),
  );
  c.drawCircle(
    o,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.09
      ..color = Colors.white.withOpacity(0.75),
  );
  c.drawCircle(o.translate(-r * 0.3, -r * 0.35), r * 0.16, Paint()..color = Colors.white);
}

void _text(Canvas c, String t, TextStyle st, double cx, double cy, {double? maxWidth}) {
  final tp = TextPainter(
    text: TextSpan(text: t, style: st),
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.center,
  )..layout();
  // Long free-text beings are shrunk to fit instead of running off the image.
  if (maxWidth != null && tp.width > maxWidth) {
    final k = maxWidth / tp.width;
    c.save();
    c.translate(cx, cy);
    c.scale(k, k);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
    return;
  }
  tp.paint(c, Offset(cx - tp.width / 2, cy - tp.height / 2));
}

/// Water-drop banner at the top of the intro screen.
class HeaderPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          const [Color(0xFFB2CBE6), Color(0xFFC6D9EE), Color(0xFFE2E9F2), C.bg],
          const [0.0, 0.45, 0.82, 1.0],
        ),
    );
    final rnd = math.Random(7);
    for (var i = 0; i < 16; i++) {
      final y = h * (0.1 + 0.7 * rnd.nextDouble());
      final x0 = w * rnd.nextDouble() * 0.6;
      final len = w * (0.2 + 0.5 * rnd.nextDouble());
      c.drawLine(
        Offset(x0, y),
        Offset(x0 + len, y),
        Paint()
          ..strokeWidth = 1.2
          ..color = Colors.white.withOpacity(0.10 + 0.15 * rnd.nextDouble()),
      );
    }
    _ripples(c, Offset(w / 2, h * 0.70), w * 0.62, 12, 0.2, Colors.white, strength: 0.7);
    _drop(c, Offset(w / 2, h * 0.58), w * 0.03);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Paints the "my beings for today" image.
/// [card] = true: the preview card / share image (drop, ripples, logo, shell).
/// [card] = false: the clean phone wallpaper.
void paintBeings(Canvas c, Size s, List<String> words, {required bool card}) {
  final w = s.width, h = s.height;
  final horizon = h * (card ? 0.53 : 0.74);

  // Sky
  c.drawRect(
    Rect.fromLTWH(0, 0, w, horizon),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, horizon),
        const [
          Color(0xFFB9D6F2),
          Color(0xFFD0DEF2),
          Color(0xFFF1D8D8),
          Color(0xFFF9C9AD),
          Color(0xFFF7B999),
        ],
        const [0.0, 0.38, 0.64, 0.86, 1.0],
      ),
  );
  // Sea
  c.drawRect(
    Rect.fromLTWH(0, horizon, w, h - horizon),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, horizon),
        Offset(0, h),
        const [Color(0xFF8CA8CB), Color(0xFFA9C3E0), Color(0xFFBBD1E8), Color(0xFFC6D8EB)],
        const [0.0, 0.08, 0.5, 1.0],
      ),
  );
  // Peach glow just under the horizon
  c.drawRect(
    Rect.fromLTWH(0, horizon, w, h * 0.05),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, horizon),
        Offset(0, horizon + h * 0.05),
        [const Color(0xFFF7C4A8).withOpacity(0.45), const Color(0xFFF7C4A8).withOpacity(0.0)],
      ),
  );
  // Gentle sea texture
  final rnd = math.Random(11);
  for (var i = 0; i < 26; i++) {
    final y = horizon + (h - horizon) * (0.04 + 0.9 * rnd.nextDouble());
    final len = w * (0.15 + 0.5 * rnd.nextDouble());
    final x0 = (w - len) * rnd.nextDouble();
    c.drawLine(
      Offset(x0, y),
      Offset(x0 + len, y),
      Paint()
        ..strokeWidth = math.max(1.0, w * 0.0018)
        ..color = Colors.white.withOpacity(0.10 + 0.18 * rnd.nextDouble()),
    );
  }

  if (card) {
    // Reflection streak under the drop
    final rc = Rect.fromCenter(center: Offset(w / 2, h * 0.78), width: w * 0.05, height: h * 0.2);
    c.drawOval(
      rc,
      Paint()
        ..color = const Color(0xFFFBE3D0).withOpacity(0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.03),
    );
    _ripples(c, Offset(w / 2, h * 0.735), w * 0.5, 10, 0.2, Colors.white, strength: 0.6);
    _ripples(c, Offset(w / 2, h * 0.735), w * 0.5, 10, 0.2, const Color(0xFF8FA8C8), strength: 0.15);
    _drop(c, Offset(w / 2, h * 0.696), w * 0.027);
  }

  // Text
  final double headerY, lineY, firstY, step, fontSize, headerSize, lineW, lineH;
  if (card) {
    headerY = h * 0.232;
    lineY = h * 0.28;
    firstY = h * 0.335;
    step = w * 0.108;
    fontSize = w * 0.083;
    headerSize = w * 0.045;
    lineW = w * 0.085;
    lineH = w * 0.006;
  } else {
    headerY = h * 0.2;
    lineY = headerY + w * 0.076;
    firstY = lineY + w * 0.094;
    step = w * 0.121;
    fontSize = w * 0.095;
    headerSize = w * 0.058;
    lineW = w * 0.14;
    lineH = w * 0.007;
  }
  const ink = Color(0xFF4F4A68);
  _text(c, 'ההוויות שלי להיום', ts(headerSize, w: 600, color: ink), w / 2, headerY);
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, lineY), width: lineW, height: lineH),
      Radius.circular(lineH),
    ),
    Paint()..color = C.orange,
  );
  final offset = (maxBeingsForLayout - words.length) / 2 * step;
  for (var i = 0; i < words.length; i++) {
    _text(c, words[i], ts(fontSize, w: 400, color: ink), w / 2, firstY + offset + i * step,
        maxWidth: w * 0.8);
  }

  if (card) {
    _shell(c, Offset(w * 0.9, h * 0.975), w * 0.1);
  }
}

const maxBeingsForLayout = 5;

void _shell(Canvas c, Offset o, double r) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(-0.35);
  final fan = Path()
    ..moveTo(0, 0)
    ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r), math.pi, math.pi, false)
    ..close();
  c.drawPath(
    fan,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(0, -r * 0.2),
        r * 1.1,
        const [Color(0xFFFBEBD9), Color(0xFFEFCFB0)],
      ),
  );
  final ridge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.0, r * 0.03)
    ..color = const Color(0xFFC9A27E).withOpacity(0.6);
  for (var i = 1; i < 10; i++) {
    final a = math.pi + i * math.pi / 10;
    c.drawLine(Offset.zero, Offset(math.cos(a) * r, math.sin(a) * r), ridge);
  }
  c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), math.pi, math.pi, false, ridge);
  c.restore();
}

class BeingsPainter extends CustomPainter {
  final List<String> words;
  final bool card;
  BeingsPainter(this.words, {required this.card});

  @override
  void paint(Canvas canvas, Size size) => paintBeings(canvas, size, words, card: card);

  @override
  bool shouldRepaint(covariant BeingsPainter old) =>
      old.card != card || !listEquals(old.words, words);
}

Future<Uint8List> renderPng(List<String> words,
    {required bool card, required int width, required int height}) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  paintBeings(canvas, Size(width.toDouble(), height.toDouble()), words, card: card);
  final img = await rec.endRecording().toImage(width, height);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  return bd!.buffer.asUint8List();
}
