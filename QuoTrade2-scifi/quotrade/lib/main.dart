import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/* ═══════════════════════════ DESIGN TOKENS ═══════════════════════════ */

class QT {
  static const bg = Color(0xFF03050E);
  static const bg2 = Color(0xFF070B1A);
  static const panel = Color(0xFF0A1024);
  static const cyan = Color(0xFF00E5FF);
  static const blue = Color(0xFF3D8BFF);
  static const violet = Color(0xFF8B5CFF);
  static const magenta = Color(0xFFFF2BD6);
  static const green = Color(0xFF00FFA3);
  static const red = Color(0xFFFF3B6B);
  static const amber = Color(0xFFFFC145);
  static const text = Color(0xFFE6F4FF);
  static const muted = Color(0xFF7F93B5);
  static const mono = 'monospace';
}

extension ColorAlpha on Color {
  /// Opacity helper that works on every Flutter version.
  Color o(double v) => withAlpha((v * 255).round().clamp(0, 255));
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: QT.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const QuoTradeApp());
}

class QuoTradeApp extends StatelessWidget {
  const QuoTradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuoTrade',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: QT.bg,
        colorScheme: const ColorScheme.dark(
          primary: QT.cyan,
          secondary: QT.violet,
          surface: QT.panel,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: QT.cyan,
          selectionHandleColor: QT.cyan,
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

PageRoute<void> _warpRoute(Widget page) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 650),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, a, __, child) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.07, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/* ═══════════════════════════ SPACE BACKDROP ═══════════════════════════ */

class _Star {
  final double x, y, size, phase;
  final int loops;
  const _Star(this.x, this.y, this.size, this.loops, this.phase);
}

class _SpacePainter extends CustomPainter {
  final Animation<double> t;
  final bool grid;
  final bool planet;
  final Color a;
  final Color b;

  _SpacePainter(this.t, this.grid, this.planet, this.a, this.b)
      : super(repaint: t);

  static final List<_Star> _stars = List.generate(120, (i) {
    final r = Random(i * 7919 + 13);
    return _Star(
      r.nextDouble(),
      r.nextDouble(),
      0.5 + r.nextDouble() * 1.5,
      1 + r.nextInt(3),
      r.nextDouble(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final tv = t.value;
    final full = Offset.zero & size;

    // deep-space base
    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF02030A), QT.bg2, Color(0xFF0B0622)],
        ).createShader(full),
    );

    // drifting nebulae
    void blob(Offset c, double r, Color col) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [col.o(0.26), col.o(0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    blob(Offset(w * (0.18 + 0.06 * sin(2 * pi * tv)),
        h * (0.16 + 0.04 * cos(2 * pi * tv))), w * 0.85, a);
    blob(Offset(w * (0.92 + 0.05 * cos(2 * pi * tv)), h * 0.52), w * 0.75, b);

    // planet with ring
    if (planet) {
      final pc = Offset(w * 0.84, h * 0.12);
      final pr = w * 0.10;
      canvas.drawCircle(
        pc,
        pr * 1.7,
        Paint()
          ..shader = RadialGradient(colors: [a.o(0.30), a.o(0)])
              .createShader(Rect.fromCircle(center: pc, radius: pr * 1.7)),
      );
      canvas.drawCircle(
        pc,
        pr,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.45, -0.45),
            radius: 1.05,
            colors: [Color(0xFF4A35A0), Color(0xFF140B3A), Color(0xFF04030C)],
            stops: [0.0, 0.62, 1.0],
          ).createShader(Rect.fromCircle(center: pc, radius: pr)),
      );
      canvas.save();
      canvas.translate(pc.dx, pc.dy);
      canvas.rotate(-0.38);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: pr * 3.1, height: pr * 0.72),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = a.o(0.55),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: pr * 3.6, height: pr * 0.86),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = b.o(0.35),
      );
      canvas.restore();
    }

    // twinkling parallax stars
    final sp = Paint();
    for (int i = 0; i < _stars.length; i++) {
      final s = _stars[i];
      final y = ((s.y + tv * s.loops) % 1.0) * h;
      final tw = 0.55 + 0.45 * sin(2 * pi * (tv * s.loops * 2 + s.phase));
      final base = i % 7 == 0 ? QT.cyan : (i % 11 == 0 ? QT.magenta : Colors.white);
      sp.color = base.o(0.18 + 0.7 * tw * (s.size / 2.0));
      canvas.drawCircle(Offset(s.x * w, y), s.size * 0.65, sp);
    }

    // shooting stars
    for (final start in const [0.12, 0.58]) {
      final d = (tv - start) / 0.04;
      if (d > 0 && d < 1) {
        final p0 = Offset(w * (0.95 - d * 0.55), h * (0.04 + d * 0.28));
        final tail = p0 + const Offset(70, -28);
        canvas.drawLine(
          p0,
          tail,
          Paint()
            ..strokeWidth = 1.6
            ..shader = LinearGradient(
              colors: [Colors.white.o(1 - d), Colors.white.o(0)],
            ).createShader(Rect.fromPoints(p0, tail)),
        );
      }
    }

    // perspective grid floor
    if (grid) {
      final hy = h * 0.64;
      final glowRect = Rect.fromLTWH(0, hy - h * 0.13, w, h * 0.13);
      canvas.drawRect(
        glowRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [b.o(0), b.o(0.20)],
          ).createShader(glowRect),
      );

      final floor = Rect.fromLTWH(0, hy, w, h - hy);
      final vp = Paint()
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [a.o(0), a.o(0.40)],
        ).createShader(floor);
      final cx = w / 2;
      for (int i = -20; i <= 20; i++) {
        canvas.drawLine(
          Offset(cx + i * w * 0.012, hy),
          Offset(cx + i * w * 0.09, h),
          vp,
        );
      }

      const n = 12;
      final shift = tv * 18;
      final hp = Paint()
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      for (int k = 0; k < n; k++) {
        final u = ((k + shift) % n) / n;
        final y = hy + (h - hy) * pow(u, 2.4).toDouble();
        hp.color = b.o(0.06 + 0.40 * u);
        canvas.drawLine(Offset(0, y), Offset(w, y), hp);
      }

      canvas.drawLine(
        Offset(0, hy),
        Offset(w, hy),
        Paint()
          ..color = a.o(0.55)
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpacePainter old) =>
      old.grid != grid || old.planet != planet || old.a != a || old.b != b;
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black.o(0.14)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    final full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = RadialGradient(
          radius: 1.0,
          colors: [Colors.transparent, Colors.black.o(0.55)],
          stops: const [0.62, 1.0],
        ).createShader(full),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class SpaceScaffold extends StatefulWidget {
  final Widget child;
  final bool grid;
  final bool planet;
  final Color glowA;
  final Color glowB;

  const SpaceScaffold({
    super.key,
    required this.child,
    this.grid = true,
    this.planet = true,
    this.glowA = QT.violet,
    this.glowB = QT.magenta,
  });

  @override
  State<SpaceScaffold> createState() => _SpaceScaffoldState();
}

class _SpaceScaffoldState extends State<SpaceScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 30),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QT.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _SpacePainter(
                  _c, widget.grid, widget.planet, widget.glowA, widget.glowB),
              size: Size.infinite,
            ),
          ),
          widget.child,
          const IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ScanlinePainter(),
                size: Size.infinite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ═══════════════════════════ HUD PRIMITIVES ═══════════════════════════ */

Path _chamfer(
  Size s,
  double c, {
  bool tl = false,
  bool tr = true,
  bool br = false,
  bool bl = true,
}) {
  final p = Path();
  p.moveTo(tl ? c : 0, 0);
  p.lineTo(tr ? s.width - c : s.width, 0);
  if (tr) p.lineTo(s.width, c);
  p.lineTo(s.width, br ? s.height - c : s.height);
  if (br) p.lineTo(s.width - c, s.height);
  p.lineTo(bl ? c : 0, s.height);
  if (bl) p.lineTo(0, s.height - c);
  p.lineTo(0, tl ? c : 0);
  if (tl) p.lineTo(c, 0);
  p.close();
  return p;
}

class _ChamferClipper extends CustomClipper<Path> {
  final double cut;
  final bool tl, tr, br, bl;
  _ChamferClipper(this.cut,
      {this.tl = false, this.tr = true, this.br = false, this.bl = true});

  @override
  Path getClip(Size size) => _chamfer(size, cut, tl: tl, tr: tr, br: br, bl: bl);

  @override
  bool shouldReclip(covariant _ChamferClipper old) =>
      old.cut != cut || old.tl != tl || old.tr != tr || old.br != br || old.bl != bl;
}

class _HudFramePainter extends CustomPainter {
  final Color color;
  final double cut;
  _HudFramePainter(this.color, this.cut);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = _chamfer(size, cut);

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [QT.panel.o(0.80), QT.bg.o(0.72)],
        ).createShader(rect),
    );

    // soft outer glow
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color.o(0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // crisp edge
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.o(0.95), color.o(0.25), QT.violet.o(0.75)],
        ).createShader(rect),
    );

    // bright corner brackets
    final tick = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    const l = 16.0;
    canvas.drawLine(const Offset(0, 0), const Offset(l, 0), tick);
    canvas.drawLine(const Offset(0, 0), const Offset(0, l), tick);
    canvas.drawLine(Offset(size.width, size.height),
        Offset(size.width - l, size.height), tick);
    canvas.drawLine(Offset(size.width, size.height),
        Offset(size.width, size.height - l), tick);

    // chamfer accents
    final acc = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas.drawLine(Offset(size.width - cut, 0), Offset(size.width, cut), acc);
    canvas.drawLine(Offset(0, size.height - cut), Offset(cut, size.height), acc);
  }

  @override
  bool shouldRepaint(covariant _HudFramePainter old) =>
      old.color != color || old.cut != cut;
}

class HudPanel extends StatelessWidget {
  final Widget child;
  final Color color;
  final double cut;
  final EdgeInsetsGeometry padding;
  final bool blur;

  const HudPanel({
    super.key,
    required this.child,
    this.color = QT.cyan,
    this.cut = 18,
    this.padding = const EdgeInsets.all(20),
    this.blur = true,
  });

  @override
  Widget build(BuildContext context) {
    final inner = Padding(padding: padding, child: child);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _HudFramePainter(color, cut),
        child: ClipPath(
          clipper: _ChamferClipper(cut),
          child: blur
              ? BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
                  child: inner,
                )
              : inner,
        ),
      ),
    );
  }
}

class _ChamferBox extends StatelessWidget {
  final double size, cut;
  final Gradient gradient;
  final Widget child;
  const _ChamferBox({
    required this.size,
    required this.cut,
    required this.gradient,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _ChamferClipper(cut, tl: true, tr: true, br: true, bl: true),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(gradient: gradient),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag(this.text, {this.color = QT.cyan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.o(0.10),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.o(0.55)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontFamily: QT.mono,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  const _Label(this.text, {this.color = QT.cyan});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            boxShadow: [BoxShadow(color: color.o(0.8), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: QT.muted,
            fontFamily: QT.mono,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.2,
          ),
        ),
      ],
    );
  }
}

class PulseDot extends StatefulWidget {
  final Color color;
  final double size;
  const PulseDot({super.key, required this.color, this.size = 9});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        return SizedBox(
          width: s * 2.4,
          height: s * 2.4,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: s + s * 1.3 * t,
                height: s + s * 1.3 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.o(0.32 * (1 - t)),
                ),
              ),
              Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                  boxShadow: [
                    BoxShadow(color: widget.color.o(0.85), blurRadius: 8),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Fades + slides its child in after [delayMs].
class Reveal extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const Reveal({super.key, required this.child, this.delayMs = 0});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late final Animation<Offset> _s =
      Tween<Offset>(begin: const Offset(0, 0.07), end: Offset.zero).animate(_a);
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(position: _s, child: widget.child),
    );
  }
}

/* ═══════════════════════════ NEON BUTTON ═══════════════════════════ */

class _BtnBasePainter extends CustomPainter {
  final List<Color> colors;
  final bool enabled;
  final double cut;
  _BtnBasePainter(this.colors, this.enabled, this.cut);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = _chamfer(size, cut, tl: true, tr: false, br: true, bl: false);
    final k = enabled ? 1.0 : 0.35;

    canvas.drawPath(
      path,
      Paint()
        ..color = colors.first.o(0.45 * k)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [colors.first.o(k), colors.last.o(k)],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.o(0.55 * k),
    );
  }

  @override
  bool shouldRepaint(covariant _BtnBasePainter old) =>
      old.enabled != enabled || old.colors != colors || old.cut != cut;
}

class _BtnShinePainter extends CustomPainter {
  final Animation<double> t;
  final double cut;
  _BtnShinePainter(this.t, this.cut) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final path = _chamfer(size, cut, tl: true, tr: false, br: true, bl: false);
    canvas.save();
    canvas.clipPath(path);
    final x = (-0.25 + 1.5 * t.value) * size.width;
    final band = Path()
      ..moveTo(x, 0)
      ..lineTo(x + 46, 0)
      ..lineTo(x + 22, size.height)
      ..lineTo(x - 24, size.height)
      ..close();
    canvas.drawPath(band, Paint()..color = Colors.white.o(0.28));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BtnShinePainter old) => false;
}

class NeonButton extends StatefulWidget {
  final String label;
  final String loadingLabel;
  final IconData? icon;
  final bool loading;
  final VoidCallback? onTap;
  final List<Color> colors;
  final Color textColor;

  const NeonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loadingLabel = 'PROCESSING',
    this.icon,
    this.loading = false,
    this.colors = const [QT.cyan, QT.blue],
    this.textColor = const Color(0xFF021018),
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();
  bool _down = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final style = TextStyle(
      color: widget.textColor,
      fontFamily: QT.mono,
      fontWeight: FontWeight.w800,
      letterSpacing: 2.4,
      fontSize: 14.5,
    );

    final Widget content = widget.loading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2.2, color: widget.textColor),
              ),
              const SizedBox(width: 12),
              Text(widget.loadingLabel, style: style),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: widget.textColor, size: 20),
                const SizedBox(width: 10),
              ],
              Text(widget.label, style: style),
            ],
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: enabled
          ? () {
              HapticFeedback.lightImpact();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: SizedBox(
          height: 56,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BtnBasePainter(
                        widget.colors, enabled || widget.loading, 14),
                  ),
                ),
              ),
              if (enabled)
                Positioned.fill(
                  child: CustomPaint(painter: _BtnShinePainter(_c, 14)),
                ),
              Center(child: content),
            ],
          ),
        ),
      ),
    );
  }
}

/* ═══════════════════════════ FORM FIELD ═══════════════════════════ */

class _HudField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final String? Function(String?) validator;
  final TextInputAction action;
  final ValueChanged<String>? onSubmitted;

  const _HudField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.obscure = false,
    this.suffix,
    this.action = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  State<_HudField> createState() => _HudFieldState();
}

class _HudFieldState extends State<_HudField> {
  final FocusNode _f = FocusNode();

  @override
  void initState() {
    super.initState();
    _f.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _f.dispose();
    super.dispose();
  }

  OutlineInputBorder _b(Color c, [double w = 1.0]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final focused = _f.hasFocus;
    return TextFormField(
      controller: widget.controller,
      focusNode: _f,
      obscureText: widget.obscure,
      autocorrect: false,
      enableSuggestions: !widget.obscure,
      textInputAction: widget.action,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      cursorColor: QT.cyan,
      style: const TextStyle(
        color: QT.text,
        fontFamily: QT.mono,
        fontSize: 15,
        letterSpacing: 0.8,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(
          color: QT.muted,
          fontFamily: QT.mono,
          fontSize: 12.5,
          letterSpacing: 1.6,
        ),
        floatingLabelStyle: const TextStyle(
          color: QT.cyan,
          fontFamily: QT.mono,
          fontSize: 13,
          letterSpacing: 1.6,
        ),
        prefixIcon: Icon(
          widget.icon,
          color: focused ? QT.cyan : QT.muted,
          size: 20,
          shadows: focused
              ? const [Shadow(color: QT.cyan, blurRadius: 10)]
              : null,
        ),
        suffixIcon: widget.suffix,
        filled: true,
        fillColor: const Color(0xFF040918).o(0.85),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        enabledBorder: _b(QT.cyan.o(0.22)),
        focusedBorder: _b(QT.cyan, 1.6),
        errorBorder: _b(QT.red),
        focusedErrorBorder: _b(QT.red, 1.6),
        errorStyle: const TextStyle(
          color: QT.red,
          fontFamily: QT.mono,
          fontSize: 11,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/* ═══════════════════════════ TEXT FX ═══════════════════════════ */

class GlitchText extends StatefulWidget {
  final String text;
  final TextStyle style;
  const GlitchText(this.text, {super.key, required this.style});

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText> {
  final Random _r = Random();
  Timer? _t;
  bool _g = false;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  void _schedule() {
    _t = Timer(Duration(milliseconds: 2400 + _r.nextInt(3200)), () {
      if (!mounted) return;
      setState(() => _g = true);
      _t = Timer(const Duration(milliseconds: 170), () {
        if (!mounted) return;
        setState(() => _g = false);
        _schedule();
      });
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Widget _layer(Color c, Offset o) => Transform.translate(
        offset: o,
        child: Text(widget.text, style: widget.style.copyWith(color: c)),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (_g) _layer(QT.cyan.o(0.85), const Offset(-3, 0)),
        if (_g) _layer(QT.magenta.o(0.85), const Offset(3, 1)),
        ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            colors: [QT.cyan, Colors.white, QT.violet],
          ).createShader(r),
          child: Text(widget.text,
              style: widget.style.copyWith(color: Colors.white)),
        ),
      ],
    );
  }
}

class ScrambleText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final int durationMs;
  const ScrambleText(
    this.text, {
    super.key,
    required this.style,
    this.durationMs = 1500,
  });

  @override
  State<ScrambleText> createState() => _ScrambleTextState();
}

class _ScrambleTextState extends State<ScrambleText> {
  static const _glyphs = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789#%&';
  final Random _r = Random();
  Timer? _t;
  int _tick = 0;
  late String _shown;

  @override
  void initState() {
    super.initState();
    _shown = _scramble(0);
    final steps = max(1, widget.durationMs ~/ 45);
    _t = Timer.periodic(const Duration(milliseconds: 45), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      _tick++;
      final p = _tick / steps;
      if (p >= 1) {
        t.cancel();
        setState(() => _shown = widget.text);
      } else {
        setState(() => _shown = _scramble(p));
      }
    });
  }

  String _scramble(double p) {
    final n = widget.text.length;
    final reveal = (n * p).floor();
    final b = StringBuffer();
    for (int i = 0; i < n; i++) {
      final ch = widget.text[i];
      if (i < reveal || ch == '-') {
        b.write(ch);
      } else {
        b.write(_glyphs[_r.nextInt(_glyphs.length)]);
      }
    }
    return b.toString();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(_shown, style: widget.style);
}

class TerminalLog extends StatefulWidget {
  final List<String> lines;
  final int charMs;
  final int lineGapMs;
  final VoidCallback? onDone;

  const TerminalLog({
    super.key,
    required this.lines,
    this.charMs = 20,
    this.lineGapMs = 260,
    this.onDone,
  });

  @override
  State<TerminalLog> createState() => _TerminalLogState();
}

class _TerminalLogState extends State<TerminalLog> {
  Timer? _timer;
  Timer? _blink;
  int _line = 0;
  int _char = 0;
  int _gap = 0;
  bool _done = false;
  bool _cursor = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(milliseconds: widget.charMs), _tick);
    _blink = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() => _cursor = !_cursor);
    });
  }

  void _tick(Timer t) {
    if (!mounted) {
      t.cancel();
      return;
    }
    if (_done || widget.lines.isEmpty) return;
    if (_gap > 0) {
      _gap--;
      return;
    }
    final cur = widget.lines[_line];
    if (_char < cur.length) {
      setState(() => _char++);
    } else if (_line < widget.lines.length - 1) {
      setState(() {
        _line++;
        _char = 0;
      });
      _gap = max(1, widget.lineGapMs ~/ widget.charMs);
    } else {
      _done = true;
      widget.onDone?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _blink?.cancel();
    super.dispose();
  }

  Color _colorFor(String s) {
    if (s.contains('TIMEOUT') ||
        s.contains('UNSUPPORTED') ||
        s.contains('FAILED')) {
      return QT.red;
    }
    if (s.endsWith('OK')) return QT.green;
    if (s.contains('ONLINE') || s.contains('ESTABLISHED')) return QT.green;
    return QT.cyan.o(0.85);
  }

  TextStyle _style(Color c) => TextStyle(
        color: c,
        fontFamily: QT.mono,
        fontSize: 11.5,
        height: 1.55,
        letterSpacing: 0.8,
      );

  @override
  Widget build(BuildContext context) {
    if (widget.lines.isEmpty) return const SizedBox.shrink();
    final children = <Widget>[];
    for (int i = 0; i < _line; i++) {
      children.add(Text(widget.lines[i], style: _style(_colorFor(widget.lines[i]))));
    }
    final cur = widget.lines[_line];
    final partial = cur.substring(0, min(_char, cur.length));
    children.add(Text(
      '$partial${_cursor ? '_' : ' '}',
      style: _style(_colorFor(cur)),
    ));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

/* ═══════════════════════════ LOGO ═══════════════════════════ */

class _OrbitPainter extends CustomPainter {
  final Animation<double> anim;
  _OrbitPainter(this.anim) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final t = anim.value;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [QT.cyan.o(0.30), QT.violet.o(0.10), Colors.transparent],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // outer dashed ring (clockwise)
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, r * 0.035)
      ..color = QT.cyan;
    final outer = Rect.fromCircle(center: c, radius: r * 0.92);
    for (int i = 0; i < 12; i++) {
      canvas.drawArc(outer, 2 * pi * t + i * (2 * pi / 12),
          (2 * pi / 12) * 0.55, false, ring);
    }

    // inner dashed ring (counter-clockwise)
    ring.color = QT.magenta.o(0.9);
    final inner = Rect.fromCircle(center: c, radius: r * 0.72);
    for (int i = 0; i < 8; i++) {
      canvas.drawArc(inner, -4 * pi * t + i * (2 * pi / 8),
          (2 * pi / 8) * 0.42, false, ring);
    }

    // hexagon core
    final hex = Path();
    for (int i = 0; i < 6; i++) {
      final ang = pi / 6 + i * pi / 3;
      final p = c + Offset(cos(ang), sin(ang)) * (r * 0.52);
      if (i == 0) {
        hex.moveTo(p.dx, p.dy);
      } else {
        hex.lineTo(p.dx, p.dy);
      }
    }
    hex.close();
    canvas.drawPath(hex, Paint()..color = QT.bg.o(0.92));
    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.2, r * 0.03)
        ..color = QT.violet,
    );

    // candles
    final cw = r * 0.1;
    final data = <List<double>>[
      [-0.24, 0.18, 1],
      [0.0, 0.28, 0],
      [0.24, 0.22, 1],
    ];
    for (final d in data) {
      final x = c.dx + d[0] * r;
      final hh = d[1] * r;
      final col = d[2] == 1 ? QT.green : QT.red;
      canvas.drawLine(
        Offset(x, c.dy - hh * 1.3),
        Offset(x, c.dy + hh * 1.3),
        Paint()
          ..color = col
          ..strokeWidth = max(1, r * 0.03),
      );
      canvas.drawRect(
        Rect.fromLTRB(x - cw / 2, c.dy - hh * 0.7, x + cw / 2, c.dy + hh * 0.5),
        Paint()..color = col,
      );
    }

    // orbiting satellite
    final ang = 2 * pi * t * 3;
    final sp = c + Offset(cos(ang), sin(ang)) * (r * 0.92);
    canvas.drawCircle(sp, r * 0.12, Paint()..color = QT.cyan.o(0.35));
    canvas.drawCircle(sp, r * 0.055, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) => false;
}

class OrbitMark extends StatefulWidget {
  final double size;
  const OrbitMark({super.key, required this.size});

  @override
  State<OrbitMark> createState() => _OrbitMarkState();
}

class _OrbitMarkState extends State<OrbitMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(painter: _OrbitPainter(_c)),
    );
  }
}

class _Logo extends StatelessWidget {
  final bool compact;
  const _Logo({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final title = GlitchText(
      'QUOTRADE',
      style: TextStyle(
        fontSize: compact ? 19 : 31,
        fontWeight: FontWeight.w900,
        letterSpacing: compact ? 4 : 8,
      ),
    );

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OrbitMark(size: 40),
          const SizedBox(width: 10),
          title,
        ],
      );
    }
    return Column(
      children: [
        const OrbitMark(size: 104),
        const SizedBox(height: 10),
        title,
        const SizedBox(height: 6),
        const Text(
          'QUANTUM TRADING TERMINAL',
          style: TextStyle(
            color: QT.muted,
            fontFamily: QT.mono,
            fontSize: 10.5,
            letterSpacing: 3.4,
          ),
        ),
      ],
    );
  }
}

/* ═══════════════════════════ MARKET SIM + CHART ═══════════════════════════ */

class Candle {
  final double o, h, l, c;
  const Candle(this.o, this.h, this.l, this.c);
}

class MarketSim {
  final Random _r = Random();
  double _price = 1842.0;

  Candle next() {
    final o = _price;
    final c = o + (_r.nextDouble() - 0.48) * 14;
    final h = max(o, c) + _r.nextDouble() * 6;
    final l = min(o, c) - _r.nextDouble() * 6;
    _price = c;
    return Candle(o, h, l, c);
  }

  List<Candle> seed(int n) => List.generate(n, (_) => next());
}

class CandlePainter extends CustomPainter {
  final List<Candle> candles;
  final Animation<double> shift;
  final double opacity;

  CandlePainter(this.candles, this.shift, {this.opacity = 1})
      : super(repaint: shift);

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.length < 3) return;
    canvas.clipRect(Offset.zero & size);

    // holographic grid
    final grid = Paint()
      ..color = QT.cyan.o(0.10 * opacity)
      ..strokeWidth = 1;
    for (int i = 1; i < 6; i++) {
      final y = size.height * i / 6;
      for (double x = 0; x < size.width; x += 10) {
        canvas.drawLine(Offset(x, y), Offset(x + 4, y), grid);
      }
    }

    double lo = candles.first.l, hi = candles.first.h;
    for (final c in candles) {
      lo = min(lo, c.l);
      hi = max(hi, c.h);
    }
    final pad = (hi - lo) * 0.12;
    lo -= pad;
    hi += pad;
    final range = max(hi - lo, 0.0001);
    double y(double v) => size.height - (v - lo) / range * size.height;

    final n = candles.length;
    final w = size.width / (n - 1);
    double xi(int i) => (i + 0.5 - shift.value) * w;

    // area under close line
    final line = Path();
    for (int i = 0; i < n; i++) {
      final px = xi(i), py = y(candles[i].c);
      if (i == 0) {
        line.moveTo(px, py);
      } else {
        line.lineTo(px, py);
      }
    }
    final area = Path.from(line)
      ..lineTo(xi(n - 1), size.height)
      ..lineTo(xi(0), size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [QT.cyan.o(0.22 * opacity), QT.cyan.o(0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = QT.cyan.o(0.65 * opacity),
    );

    // candles
    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final col = c.c >= c.o ? QT.green : QT.red;
      final x = xi(i);
      final top = y(max(c.o, c.c));
      final bottom = max(y(min(c.o, c.c)), top + 1.5);

      canvas.drawLine(
        Offset(x, y(c.h)),
        Offset(x, y(c.l)),
        Paint()
          ..color = col.o(opacity)
          ..strokeWidth = 1.3,
      );
      final body = Rect.fromLTRB(x - w * 0.27, top, x + w * 0.27, bottom);
      canvas.drawRRect(
        RRect.fromRectAndRadius(body.inflate(2.5), const Radius.circular(3)),
        Paint()..color = col.o(0.16 * opacity),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(body, const Radius.circular(1.5)),
        Paint()..color = col.o(opacity),
      );
    }

    // last-price line + tag
    final last = candles[n - 2].c;
    final ly = y(last);
    final dash = Paint()
      ..color = QT.cyan.o(0.8 * opacity)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, ly), Offset(x + 4, ly), dash);
    }
    final tp = TextPainter(
      text: TextSpan(
        text: last.toStringAsFixed(2),
        style: const TextStyle(
          color: Color(0xFF021018),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          fontFamily: QT.mono,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final tag = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width - tp.width - 12, ly - tp.height / 2 - 2,
          tp.width + 8, tp.height + 4),
      const Radius.circular(3),
    );
    canvas.drawRRect(tag, Paint()..color = QT.cyan.o(opacity));
    tp.paint(canvas, Offset(tag.left + 4, tag.top + 2));
  }

  @override
  bool shouldRepaint(covariant CandlePainter old) =>
      old.candles != candles || old.opacity != opacity;
}

/* ═══════════════════════════ TICKER ═══════════════════════════ */

class _Tick {
  final String symbol;
  double price;
  double change;
  _Tick(this.symbol, this.price, this.change);
}

String _fmtPrice(double v) => v >= 1000
    ? v.toStringAsFixed(1)
    : (v >= 10 ? v.toStringAsFixed(2) : v.toStringAsFixed(4));

class _TickerStrip extends StatefulWidget {
  final List<_Tick> ticks;
  const _TickerStrip({required this.ticks});

  @override
  State<_TickerStrip> createState() => _TickerStripState();
}

class _TickerStripState extends State<_TickerStrip> {
  final ScrollController _sc = ScrollController();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (_sc.hasClients) _sc.jumpTo(_sc.offset + 0.7);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _sc.dispose();
    super.dispose();
  }

  Widget _chip(_Tick t) {
    final up = t.change >= 0;
    final col = up ? QT.green : QT.red;
    return Row(
      children: [
        Text(t.symbol,
            style: const TextStyle(
                color: QT.text,
                fontFamily: QT.mono,
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
                letterSpacing: 0.8)),
        const SizedBox(width: 8),
        Text(_fmtPrice(t.price),
            style: const TextStyle(
                color: QT.muted, fontFamily: QT.mono, fontSize: 12)),
        const SizedBox(width: 6),
        Icon(up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            color: col, size: 20, shadows: [Shadow(color: col, blurRadius: 8)]),
        Text('${t.change.abs().toStringAsFixed(2)}%',
            style: TextStyle(
                color: col,
                fontFamily: QT.mono,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                shadows: [Shadow(color: col.o(0.7), blurRadius: 8)])),
        const SizedBox(width: 18),
        Text('◆',
            style: TextStyle(color: QT.cyan.o(0.35), fontSize: 8)),
        const SizedBox(width: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.ticks.length;
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: QT.bg.o(0.6),
        border: Border(
          top: BorderSide(color: QT.cyan.o(0.18)),
          bottom: BorderSide(color: QT.cyan.o(0.18)),
        ),
      ),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
          stops: [0.0, 0.08, 0.92, 1.0],
        ).createShader(r),
        child: ListView.builder(
          controller: _sc,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (_, i) => Center(child: _chip(widget.ticks[i % n])),
        ),
      ),
    );
  }
}

/* ═══════════════════════════ LOGIN ═══════════════════════════ */

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _sim = MarketSim();
  final Random _rnd = Random();
  late List<Candle> _candles;
  late final AnimationController _shift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 880),
  );
  Timer? _timer;
  bool _hide = true;
  bool _loading = false;
  String _stage = 'VERIFYING ID';

  final List<_Tick> _ticks = [
    _Tick('BTC/USD', 67420.5, 1.8),
    _Tick('ETH/USD', 3510.2, -0.6),
    _Tick('EUR/USD', 1.0842, 0.12),
    _Tick('GOLD', 2384.9, 0.4),
    _Tick('AAPL', 214.3, -0.2),
    _Tick('TSLA', 182.7, 2.1),
    _Tick('NVDA', 912.4, 1.1),
  ];

  @override
  void initState() {
    super.initState();
    _candles = _sim.seed(44);
    _timer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted) return;
      setState(() {
        _candles = [..._candles.skip(1), _sim.next()];
        for (final t in _ticks) {
          t.change += (_rnd.nextDouble() - 0.5) * 0.3;
          t.price *= 1 + (_rnd.nextDouble() - 0.5) * 0.0008;
        }
      });
      _shift.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shift.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    setState(() {
      _loading = true;
      _stage = 'VERIFYING ID';
    });
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _stage = 'ENCRYPTING LINK');
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _stage = 'ACCESS GRANTED');
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      _warpRoute(ConnectionPage(email: _email.text.trim())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SpaceScaffold(
      child: Stack(
        children: [
          // hologram chart behind everything
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(top: 96, bottom: 300),
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: CandlePainter(_candles, _shift, opacity: 0.5),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _TickerStrip(ticks: _ticks),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Reveal(child: _Logo()),
                          const SizedBox(height: 14),
                          const Reveal(
                            delayMs: 250,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: TerminalLog(
                                lines: [
                                  '> UPLINK ESTABLISHED',
                                  '> SANDBOX NODE ONLINE',
                                ],
                                charMs: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Reveal(delayMs: 450, child: _buildPanel()),
                          const SizedBox(height: 16),
                          const Reveal(
                            delayMs: 700,
                            child: Text(
                              'SANDBOX ENVIRONMENT // DEMO CREDENTIALS ONLY',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: QT.muted,
                                fontFamily: QT.mono,
                                fontSize: 10.5,
                                letterSpacing: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel() {
    return HudPanel(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                _Label('ACCESS TERMINAL'),
                Spacer(),
                PulseDot(color: QT.green, size: 7),
                SizedBox(width: 4),
                Text('SECURE',
                    style: TextStyle(
                        color: QT.green,
                        fontFamily: QT.mono,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Welcome back, operator',
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: QT.text)),
            const SizedBox(height: 4),
            const Text('Authenticate to enter the sandbox trading grid',
                style: TextStyle(color: QT.muted, fontSize: 13)),
            const SizedBox(height: 22),
            _HudField(
              controller: _email,
              label: 'OPERATOR ID',
              icon: Icons.badge_outlined,
              validator: (v) {
                final s = (v ?? '').trim();
                if (s.isEmpty) return 'ID required';
                if (s.length < 3) return 'Minimum 3 characters';
                return null;
              },
            ),
            const SizedBox(height: 16),
            _HudField(
              controller: _pass,
              label: 'ACCESS CODE',
              icon: Icons.lock_outline_rounded,
              obscure: _hide,
              action: TextInputAction.done,
              onSubmitted: (_) {
                if (!_loading) _login();
              },
              suffix: IconButton(
                onPressed: () => setState(() => _hide = !_hide),
                icon: Icon(
                  _hide
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: QT.muted,
                  size: 20,
                ),
              ),
              validator: (v) {
                if ((v ?? '').isEmpty) return 'Access code required';
                if (v!.length < 6) return 'Minimum 6 characters';
                return null;
              },
            ),
            const SizedBox(height: 24),
            NeonButton(
              label: 'AUTHENTICATE',
              icon: Icons.fingerprint_rounded,
              loading: _loading,
              loadingLabel: _stage,
              onTap: _loading ? null : _login,
            ),
          ],
        ),
      ),
    );
  }
}

/* ═══════════════════════════ CONNECTION ═══════════════════════════ */

class _RadarPainter extends CustomPainter {
  final Animation<double> t;
  _RadarPainter(this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = min(size.width, size.height) / 2 - 4;
    final ang = 2 * pi * t.value;

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = QT.red.o(0.28);
    for (int k = 1; k <= 4; k++) {
      canvas.drawCircle(c, r * k / 4, line);
    }
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), line);
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), line);

    // tick marks
    final tick = Paint()
      ..color = QT.red.o(0.55)
      ..strokeWidth = 1;
    for (int i = 0; i < 72; i++) {
      final a = i * pi / 36;
      final len = i % 6 == 0 ? 9.0 : 4.0;
      canvas.drawLine(
        c + Offset(cos(a), sin(a)) * r,
        c + Offset(cos(a), sin(a)) * (r - len),
        tick,
      );
    }

    // sweep
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: [QT.red.o(0), QT.red.o(0), QT.red.o(0.5)],
          stops: const [0.0, 0.72, 1.0],
          transform: GradientRotation(ang),
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawLine(
      c,
      c + Offset(cos(ang), sin(ang)) * r,
      Paint()
        ..color = QT.red
        ..strokeWidth = 1.6,
    );

    // unstable ghost contacts that flare briefly when swept
    for (final blip in const [
      [1.1, 0.62],
      [4.0, 0.42],
    ]) {
      double d = (ang - blip[0]) % (2 * pi);
      if (d < 0) d += 2 * pi;
      final k = pow(1 - d / (2 * pi), 4).toDouble();
      final p = c + Offset(cos(blip[0]), sin(blip[0])) * (r * blip[1]);
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = QT.amber.o(0.9 * k),
      );
    }

    // centre reticle
    canvas.drawCircle(c, 3, Paint()..color = QT.red);
    canvas.drawCircle(
      c,
      9,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = QT.red.o(0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => false;
}

class _SignalBars extends StatelessWidget {
  final Animation<double> a;
  const _SignalBars(this.a);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: a,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(4, (i) {
            final col = i == 0
                ? QT.red.o(0.45 + 0.55 * a.value)
                : QT.muted.o(0.25);
            return Container(
              margin: const EdgeInsets.only(left: 3),
              width: 5,
              height: 6.0 + i * 4,
              decoration: BoxDecoration(
                color: col,
                borderRadius: BorderRadius.circular(1.5),
              ),
            );
          }),
        );
      },
    );
  }
}

class ConnectionPage extends StatefulWidget {
  final String email;
  const ConnectionPage({super.key, required this.email});

  @override
  State<ConnectionPage> createState() => _ConnectionPageState();
}

class _ConnectionPageState extends State<ConnectionPage>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat(reverse: true);
  late final AnimationController _radar = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();
  late final String _apiKey;
  bool _retrying = false;
  int _logRun = 0;

  static const _retryLines = [
    '> RESOLVING RELAY NODE ........ OK',
    '> OPENING SECURE CHANNEL ...... TIMEOUT',
    '> CHECKING CLIENT BUILD ....... UNSUPPORTED',
    '> LINK FAILED: APP VERSION NOT SUPPORTED',
  ];

  static String _randomKey() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    String part(int n) =>
        List.generate(n, (_) => chars[r.nextInt(chars.length)]).join();
    return 'QT-SBX-${part(8)}-${part(8)}-${part(8)}';
  }

  @override
  void initState() {
    super.initState();
    _apiKey = _randomKey();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _radar.dispose();
    super.dispose();
  }

  void _retry() {
    HapticFeedback.selectionClick();
    setState(() {
      _retrying = true;
      _logRun++;
    });
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: _apiKey));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: QT.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: QT.cyan.o(0.6)),
        ),
        content: const Text('KEY COPIED TO CLIPBOARD',
            style: TextStyle(
                color: QT.cyan,
                fontFamily: QT.mono,
                fontSize: 12,
                letterSpacing: 1.6)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _logout() {
    Navigator.of(context).pushReplacement(_warpRoute(const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    final initial =
        widget.email.isNotEmpty ? widget.email[0].toUpperCase() : 'Q';

    return SpaceScaffold(
      glowA: QT.violet,
      glowB: QT.red,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _Logo(compact: true),
                  const Spacer(),
                  const _Tag('SANDBOX', color: QT.amber),
                  IconButton(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout_rounded, color: QT.muted),
                    tooltip: 'Log out',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // operator
              Reveal(
                child: HudPanel(
                  color: QT.violet,
                  cut: 14,
                  blur: false,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      _ChamferBox(
                        size: 46,
                        cut: 10,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [QT.cyan, QT.violet],
                        ),
                        child: Text(initial,
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: Color(0xFF021018))),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('OPERATOR',
                                style: TextStyle(
                                    color: QT.muted,
                                    fontFamily: QT.mono,
                                    fontSize: 10.5,
                                    letterSpacing: 2.2)),
                            const SizedBox(height: 2),
                            Text(widget.email,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: QT.text,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // radar + status
              Reveal(
                delayMs: 150,
                child: HudPanel(
                  color: QT.red,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('UPLINK SCAN', color: QT.red),
                      const SizedBox(height: 14),
                      Center(
                        child: SizedBox(
                          width: 190,
                          height: 190,
                          child: RepaintBoundary(
                            child: CustomPaint(painter: _RadarPainter(_radar)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const PulseDot(color: QT.red, size: 10),
                          const SizedBox(width: 6),
                          const Text('DISCONNECTED',
                              style: TextStyle(
                                  color: QT.red,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.2,
                                  fontSize: 17,
                                  shadows: [
                                    Shadow(color: QT.red, blurRadius: 14)
                                  ])),
                          const Spacer(),
                          _SignalBars(_pulse),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('NO SIGNAL  //  LATENCY -- ms',
                          style: TextStyle(
                              color: QT.muted,
                              fontFamily: QT.mono,
                              fontSize: 10.5,
                              letterSpacing: 1.6)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // api key
              Reveal(
                delayMs: 300,
                child: HudPanel(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.vpn_key_rounded, color: QT.cyan, size: 16),
                          SizedBox(width: 8),
                          _Label('SANDBOX ACCESS KEY'),
                          Spacer(),
                          _Tag('DEMO', color: QT.amber),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF040918).o(0.9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: QT.cyan.o(0.25)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: ScrambleText(
                                  _apiKey,
                                  style: const TextStyle(
                                    fontFamily: QT.mono,
                                    color: QT.green,
                                    fontSize: 14,
                                    letterSpacing: 0.8,
                                    fontWeight: FontWeight.w700,
                                    shadows: [
                                      Shadow(color: QT.green, blurRadius: 10)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _copy,
                              icon: const Icon(Icons.copy_rounded,
                                  color: QT.cyan, size: 20),
                              tooltip: 'Copy',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // disclaimer
              Reveal(
                delayMs: 450,
                child: HudPanel(
                  color: QT.amber,
                  cut: 14,
                  blur: false,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(Icons.warning_amber_rounded,
                          color: QT.amber, size: 22),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DISCLAIMER',
                                style: TextStyle(
                                    color: QT.amber,
                                    fontFamily: QT.mono,
                                    fontSize: 11,
                                    letterSpacing: 2.2,
                                    fontWeight: FontWeight.w800)),
                            SizedBox(height: 6),
                            Text(
                              "Can't connect because this app version is not "
                              "supported. This is a sandbox build: the API key "
                              "above is a demo key and does not connect to any "
                              "live trading server.",
                              style: TextStyle(
                                  color: QT.muted, height: 1.5, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              Reveal(
                delayMs: 600,
                child: NeonButton(
                  label: 'RETRY CONNECTION',
                  icon: Icons.sync_rounded,
                  loading: _retrying,
                  loadingLabel: 'SCANNING RELAYS',
                  colors: const [QT.violet, QT.magenta],
                  textColor: Colors.white,
                  onTap: _retrying ? null : _retry,
                ),
              ),

              if (_logRun > 0) ...[
                const SizedBox(height: 16),
                HudPanel(
                  color: QT.violet,
                  cut: 12,
                  blur: false,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('CONNECTION LOG // SIMULATED',
                          color: QT.violet),
                      const SizedBox(height: 10),
                      TerminalLog(
                        key: ValueKey(_logRun),
                        lines: _retryLines,
                        onDone: () {
                          if (mounted) setState(() => _retrying = false);
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const Center(
                child: Text('QUOTRADE // SANDBOX BUILD',
                    style: TextStyle(
                        color: QT.muted,
                        fontFamily: QT.mono,
                        fontSize: 10,
                        letterSpacing: 2.4)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
