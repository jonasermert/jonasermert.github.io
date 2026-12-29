import 'dart:math';
import 'package:material_ui/material_ui.dart';

/// Project an undulating mesh onto a sunset, drawing the nearest rows last.
class Landscape extends CustomPainter {
  final Color ink, paper;
  Landscape(this.ink, this.paper);
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 480, s.height / 330);
    c.clipRect(const Rect.fromLTWH(0, 0, 480, 330));
    final p = Paint()..color = ink.withValues(alpha: .21);
    for (int x = 8; x < 480; x += 16) {
      for (int y = 8; y < 320; y += 16) {
        c.drawCircle(Offset(x * 1.0, y * 1.0), .8, p);
      }
    }
    const center = Offset(285, 127);
    const sun = Color(0xfff5c451);
    c.drawCircle(
      center,
      168,
      Paint()
        ..shader = RadialGradient(
          colors: [sun.withValues(alpha: .25), sun.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: 168)),
    );
    c.save();
    c.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: 91)),
      doAntiAlias: true,
    );
    for (int i = 0; i < 32; i++) {
      c.drawRect(
        Rect.fromLTWH(190, 36 + i * 6, 190, max(1.0, 8 - i * .25)),
        p..color = sun,
      );
    }
    c.restore();
    Offset point(int i, int j) {
      final z = j / 19, x = (i - 20) * (13 + z * 6) + 240;
      final y =
          164 +
          z * 124 -
          60 * exp(-pow((x - 134 - 70 * z) / 74, 2)) -
          42 * exp(-pow((x - 390 + 65 * z) / 73, 2)) +
          17 * sin(x / 51 + z * 6) +
          8 * sin(x / 29 - z * 4);
      return Offset(x, y);
    }

    for (int j = 0; j <= 19; j++) {
      final row = Path()..moveTo(-160, 360);
      for (int i = 0; i <= 40; i++) {
        final a = point(i, j);
        row.lineTo(a.dx, a.dy);
      }
      row.lineTo(640, 360);
      c.drawPath(
        row,
        p
          ..style = PaintingStyle.fill
          ..color = paper,
      );
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85
        ..color = ink.withValues(alpha: .65 - j * .023);
      c.drawPath(row, p);
      if (j > 0) {
        for (int i = 0; i <= 40; i++) {
          c.drawLine(point(i, j - 1), point(i, j), p);
        }
      }
    }
    for (final a in [
      const Offset(114, 63),
      const Offset(407, 93),
      const Offset(162, 30),
    ]) {
      c.drawLine(
        a.translate(-5, 0),
        a.translate(5, 0),
        p
          ..color = ink
          ..strokeWidth = 1.5,
      );
      c.drawLine(a.translate(0, -5), a.translate(0, 5), p);
    }
  }

  @override
  bool shouldRepaint(Landscape old) => ink != old.ink || paper != old.paper;
}
