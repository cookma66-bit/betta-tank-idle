import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../game/fish_species.dart';

/// Animierte Aquarium-Szene (CustomPainter):
/// Wasser, Lichtstrahlen, Sand, Pflanzen/Deko, Blasen und
/// schwimmende Betta-Fische mit wellenden Flossen.
class AquariumView extends StatefulWidget {
  final Map<String, int> fishCounts;
  final Set<String> decorOwned;
  final int tankLevel;

  /// Wird bei jedem Füttern erhöht -> Futter-Partikel + Fische kommen.
  final int feedBurst;

  const AquariumView({
    super.key,
    required this.fishCounts,
    required this.decorOwned,
    required this.tankLevel,
    required this.feedBurst,
  });

  @override
  State<AquariumView> createState() => _AquariumViewState();
}

class _AquariumViewState extends State<AquariumView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  DateTime? _feedAt;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void didUpdateWidget(AquariumView old) {
    super.didUpdateWidget(old);
    if (widget.feedBurst != old.feedBurst) {
      _feedAt = DateTime.now();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 60; // Sekunden
        final feedAge = _feedAt == null
            ? 99.0
            : DateTime.now().difference(_feedAt!).inMilliseconds / 1000.0;
        return CustomPaint(
          painter: _AquariumPainter(
            time: t,
            fishCounts: widget.fishCounts,
            decorOwned: widget.decorOwned,
            tankLevel: widget.tankLevel,
            feedAge: feedAge,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _FishInstance {
  final FishSpecies species;
  final int seed;
  const _FishInstance(this.species, this.seed);
}

class _AquariumPainter extends CustomPainter {
  final double time;
  final Map<String, int> fishCounts;
  final Set<String> decorOwned;
  final int tankLevel;
  final double feedAge;

  _AquariumPainter({
    required this.time,
    required this.fishCounts,
    required this.decorOwned,
    required this.tankLevel,
    required this.feedAge,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintWater(canvas, size);
    _paintSand(canvas, size);
    _paintDecor(canvas, size);
    _paintBubbles(canvas, size);
    _paintFish(canvas, size);
    if (feedAge < 2.5) _paintFood(canvas, size);
    _paintGlass(canvas, size);
  }

  void _paintWater(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF7FD4E8), Color(0xFF2E8FB8), Color(0xFF155E86)],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    // Lichtstrahlen
    final ray = Paint()..color = Colors.white.withValues(alpha: 0.07);
    for (var i = 0; i < 4; i++) {
      final x = size.width * (0.12 + i * 0.24) + math.sin(time * 0.3 + i) * 8;
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + size.width * 0.10, 0)
        ..lineTo(x + size.width * 0.22, size.height)
        ..lineTo(x - size.width * 0.04, size.height)
        ..close();
      canvas.drawPath(path, ray);
    }
  }

  void _paintSand(Canvas canvas, Size size) {
    final sandTop = size.height * 0.88;
    final path = Path()
      ..moveTo(0, sandTop + 6)
      ..quadraticBezierTo(
        size.width * 0.3,
        sandTop - 8,
        size.width * 0.55,
        sandTop + 4,
      )
      ..quadraticBezierTo(size.width * 0.8, sandTop + 12, size.width, sandTop)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFE8D8A8));
    // Steinchen
    final rnd = math.Random(7);
    final stone = Paint()..color = const Color(0xFFC9B37E);
    for (var i = 0; i < 26; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = sandTop + 8 + rnd.nextDouble() * (size.height - sandTop - 12);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 7, height: 4),
        stone,
      );
    }
  }

  void _plant(
    Canvas canvas,
    double x,
    double baseY,
    double h,
    Color c,
    double phase,
  ) {
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = -1; i <= 1; i++) {
      final sway = math.sin(time * 1.2 + phase + i) * 7;
      final path = Path()
        ..moveTo(x + i * 7, baseY)
        ..quadraticBezierTo(
          x + i * 10 + sway * 0.4,
          baseY - h * 0.55,
          x + i * 13 + sway,
          baseY - h,
        );
      canvas.drawPath(path, paint);
    }
  }

  void _paintDecor(Canvas canvas, Size size) {
    final baseY = size.height * 0.92;
    // Basis-Pflanzen immer vorhanden
    _plant(
      canvas,
      size.width * 0.08,
      baseY,
      size.height * 0.30,
      const Color(0xFF2E9E6B),
      0,
    );
    _plant(
      canvas,
      size.width * 0.93,
      baseY,
      size.height * 0.26,
      const Color(0xFF35B57F),
      2,
    );
    if (decorOwned.contains('plants')) {
      _plant(
        canvas,
        size.width * 0.22,
        baseY,
        size.height * 0.38,
        const Color(0xFF27AE60),
        4,
      );
      _plant(
        canvas,
        size.width * 0.80,
        baseY,
        size.height * 0.34,
        const Color(0xFF1E9E57),
        1,
      );
      _plant(
        canvas,
        size.width * 0.50,
        baseY,
        size.height * 0.22,
        const Color(0xFF3FC97E),
        3,
      );
    }
    if (decorOwned.contains('castle')) {
      final x = size.width * 0.16;
      final w = size.width * 0.16;
      final h = size.height * 0.24;
      final stone = Paint()..color = const Color(0xFF8D99AE);
      final dark = Paint()..color = const Color(0xFF5C677D);
      canvas.drawRect(Rect.fromLTWH(x, baseY - h, w, h), stone);
      canvas.drawRect(Rect.fromLTWH(x - 4, baseY - h - 12, w * 0.32, 14), dark);
      canvas.drawRect(
        Rect.fromLTWH(x + w * 0.68 + 4, baseY - h - 12, w * 0.32, 14),
        dark,
      );
      // Torbogen
      final arch = Path()
        ..moveTo(x + w * 0.36, baseY)
        ..lineTo(x + w * 0.36, baseY - h * 0.38)
        ..quadraticBezierTo(
          x + w * 0.5,
          baseY - h * 0.62,
          x + w * 0.64,
          baseY - h * 0.38,
        )
        ..lineTo(x + w * 0.64, baseY)
        ..close();
      canvas.drawPath(arch, Paint()..color = const Color(0xFF2B3A4A));
    }
    if (decorOwned.contains('coral')) {
      _coral(canvas, size.width * 0.72, baseY, const Color(0xFFFF7B9C), 1.0);
      _coral(canvas, size.width * 0.62, baseY, const Color(0xFFFF9F68), 0.7);
      _coral(canvas, size.width * 0.30, baseY, const Color(0xFFC77DFF), 0.8);
    }
    if (decorOwned.contains('treasure')) {
      final x = size.width * 0.44;
      final w = size.width * 0.15;
      final h = size.height * 0.10;
      final wood = Paint()..color = const Color(0xFF8B5E34);
      final gold = Paint()..color = const Color(0xFFFFC94D);
      canvas.drawRect(Rect.fromLTWH(x, baseY - h, w, h), wood);
      canvas.drawArc(
        Rect.fromLTWH(x, baseY - h * 1.7, w, h * 1.4),
        math.pi,
        math.pi,
        true,
        wood,
      );
      canvas.drawRect(
        Rect.fromLTWH(x + w * 0.44, baseY - h * 1.55, w * 0.12, h * 1.55),
        gold,
      );
      // Glitzer
      final sparkle = Paint()..color = Colors.white.withValues(alpha: 0.9);
      for (var i = 0; i < 3; i++) {
        final sx = x + w * (0.2 + 0.3 * i);
        final sy = baseY - h * 1.9 - math.sin(time * 2 + i * 2) * 4;
        canvas.drawCircle(Offset(sx, sy), 2.2, sparkle);
      }
    }
  }

  void _coral(Canvas canvas, double x, double baseY, Color c, double s) {
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * s
      ..strokeCap = StrokeCap.round;
    void branch(double bx, double by, double len, double angle, int depth) {
      final ex = bx + math.cos(angle) * len;
      final ey = by + math.sin(angle) * len;
      canvas.drawLine(Offset(bx, by), Offset(ex, ey), paint);
      if (depth == 0) return;
      branch(ex, ey, len * 0.72, angle - 0.5, depth - 1);
      branch(ex, ey, len * 0.72, angle + 0.45, depth - 1);
    }

    branch(x, baseY, 34 * s, -math.pi / 2, 3);
  }

  void _paintBubbles(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rnd = math.Random(42);
    for (var i = 0; i < 22; i++) {
      final bx = rnd.nextDouble();
      final speed = 0.02 + rnd.nextDouble() * 0.05;
      final offset = rnd.nextDouble();
      final progress = (offset + time * speed) % 1.0;
      final x = bx * size.width + math.sin(time * 2 + i) * 4;
      final y = size.height * (0.95 - progress * 0.9);
      final r = 2.0 + rnd.nextDouble() * 4;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  List<_FishInstance> _instances() {
    final list = <_FishInstance>[];
    var seed = 0;
    for (final s in kSpecies) {
      final count = math.min(fishCounts[s.id] ?? 0, 6); // max. 6 sichtbar
      for (var i = 0; i < count; i++) {
        list.add(_FishInstance(s, seed++));
      }
    }
    if (list.isEmpty) list.add(_FishInstance(kSpecies.first, 0));
    return list;
  }

  void _paintFish(Canvas canvas, Size size) {
    final fish = _instances();
    final feedPull = feedAge < 2.5 ? (1 - feedAge / 2.5) : 0.0;
    for (final f in fish) {
      final rnd = math.Random(f.seed * 131 + 17);
      final speed = 0.018 + rnd.nextDouble() * 0.02;
      final phase = rnd.nextDouble();
      final laneY = 0.18 + rnd.nextDouble() * 0.55;
      // Hin- und Herschwimmen (Ping-Pong)
      final cycle = (time * speed + phase) % 2.0;
      final goingRight = cycle < 1.0;
      final px = goingRight ? cycle : 2.0 - cycle;
      var x = size.width * (0.10 + px * 0.80);
      var y =
          size.height * laneY +
          math.sin(time * 1.6 + f.seed * 2.1) * size.height * 0.02;
      // Beim Füttern zur Oberfläche ziehen
      if (feedPull > 0) {
        x = x + (size.width * 0.5 - x) * feedPull * 0.45;
        y = y + (size.height * 0.16 - y) * feedPull * 0.6;
      }
      final scale =
          (size.width / 420).clamp(0.7, 1.5) * (0.85 + (f.seed % 3) * 0.12);
      _drawBetta(
        canvas,
        Offset(x, y),
        scale,
        goingRight,
        f.species,
        time + f.seed * 1.7,
      );
    }
  }

  void _drawBetta(
    Canvas canvas,
    Offset center,
    double scale,
    bool facingRight,
    FishSpecies s,
    double t,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale((facingRight ? 1 : -1) * scale, scale);
    final wave = math.sin(t * 5) * 4;
    final wave2 = math.sin(t * 5 + 1.2) * 5;

    // Große Schwanzflosse (fächerförmig, wellend)
    final tail = Path()
      ..moveTo(-14, 0)
      ..quadraticBezierTo(-38, -26 + wave, -52, -30 + wave2)
      ..quadraticBezierTo(-44, -8 + wave, -50, 4 + wave2)
      ..quadraticBezierTo(-44, 18 + wave, -52, 30 + wave2)
      ..quadraticBezierTo(-36, 26 + wave, -14, 6)
      ..close();
    canvas.drawPath(tail, Paint()..color = s.fin.withValues(alpha: 0.85));
    // Rückenflosse
    final dorsal = Path()
      ..moveTo(-12, -8)
      ..quadraticBezierTo(-6, -30 + wave * 0.6, 10, -24)
      ..quadraticBezierTo(16, -14, 12, -7)
      ..close();
    canvas.drawPath(dorsal, Paint()..color = s.fin.withValues(alpha: 0.9));
    // Bauchflosse
    final ventral = Path()
      ..moveTo(-10, 9)
      ..quadraticBezierTo(-2, 30 + wave * 0.6, 12, 22)
      ..quadraticBezierTo(14, 12, 10, 8)
      ..close();
    canvas.drawPath(ventral, Paint()..color = s.accent.withValues(alpha: 0.85));
    // Körper
    final bodyRect = Rect.fromCenter(
      center: const Offset(2, 0),
      width: 46,
      height: 24,
    );
    canvas.drawOval(bodyRect, Paint()..color = s.body);
    // Schimmer-Streifen
    final stripe = Paint()
      ..color = s.accent.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(-2 + i * 7.0, 0), width: 30, height: 22),
        -1.1,
        2.2,
        false,
        stripe,
      );
    }
    // Brustflosse
    final pec = Path()
      ..moveTo(8, 4)
      ..quadraticBezierTo(2, 16 + wave * 0.5, -6, 15)
      ..quadraticBezierTo(0, 6, 8, 4)
      ..close();
    canvas.drawPath(pec, Paint()..color = s.accent.withValues(alpha: 0.8));
    // Auge + Mund
    canvas.drawCircle(
      const Offset(17, -3),
      3.2,
      Paint()..color = const Color(0xFF14202B),
    );
    canvas.drawCircle(const Offset(18, -4), 1.2, Paint()..color = Colors.white);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(23, 2), width: 7, height: 6),
      -0.6,
      1.6,
      false,
      Paint()
        ..color = const Color(0xFF14202B).withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.restore();
  }

  void _paintFood(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFFB347);
    final rnd = math.Random(99);
    for (var i = 0; i < 26; i++) {
      final fx = size.width * (0.36 + rnd.nextDouble() * 0.28);
      final fall = (feedAge * (0.10 + rnd.nextDouble() * 0.12)).clamp(
        0.0,
        0.55,
      );
      final fy = size.height * (0.05 + fall) + math.sin(time * 3 + i) * 3;
      final alpha = (1 - feedAge / 2.5).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(fx, fy),
        2.6,
        paint..color = const Color(0xFFFFB347).withValues(alpha: alpha),
      );
    }
  }

  void _paintGlass(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width * 0.06, 0)
      ..lineTo(size.width * 0.20, 0)
      ..lineTo(size.width * 0.08, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AquariumPainter old) => true;
}
