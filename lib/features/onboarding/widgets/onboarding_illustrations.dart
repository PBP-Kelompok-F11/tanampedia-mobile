import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

// Every illustration is drawn in this square and scaled to fit by the page.
const double _stage = 300;

// Gold used for the crown, matching the leaderboard podium.
const Color _gold = Color(0xFFFFD66B);

/// A smooth bob that loops seamlessly because [cycles] is a whole number.
double _bob(double t, double phase, {double amplitude = 6, int cycles = 6}) {
  return math.sin((t * cycles + phase) * 2 * math.pi) * amplitude;
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BaseColors.white100.withValues(alpha: opacity),
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  const _IconChip({required this.icon});

  static const double _size = 44;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BaseColors.white90,
        boxShadow: [
          BoxShadow(
            color: BaseColors.black20,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, size: _size * 0.5, color: BaseColors.primary700),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: BaseColors.white90,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: BaseColors.black20,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: BaseColors.primary700),
          const SizedBox(width: 6),
          Text(
            label,
            style: FontTheme.labelLarge.copyWith(
              fontSize: 12,
              color: BaseColors.primary800,
            ),
          ),
        ],
      ),
    );
  }
}

/// A stylised potted plant, drawn with paths so it stays crisp at any size.
class PlantPainter extends CustomPainter {
  const PlantPainter({
    required this.leafColors,
    required this.potColor,
    required this.rimColor,
  });

  final List<Color> leafColors;
  final Color potColor;
  final Color rimColor;

  static const _angles = [-64.0, -40.0, -16.0, 16.0, 40.0, 64.0];
  static const _lengths = [0.46, 0.60, 0.72, 0.72, 0.60, 0.46];
  // Outer leaves first, so the inner ones overlap them.
  static const _order = [0, 5, 1, 4, 2, 3];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final base = Offset(w * 0.5, h * 0.72);

    for (final i in _order) {
      _leaf(canvas, base, _angles[i], _lengths[i] * h, leafColors[i % leafColors.length]);
    }

    final pot = Path()
      ..moveTo(w * 0.28, h * 0.70)
      ..lineTo(w * 0.72, h * 0.70)
      ..lineTo(w * 0.65, h * 0.96)
      ..quadraticBezierTo(w * 0.64, h * 0.99, w * 0.60, h * 0.99)
      ..lineTo(w * 0.40, h * 0.99)
      ..quadraticBezierTo(w * 0.36, h * 0.99, w * 0.35, h * 0.96)
      ..close();
    canvas.drawPath(pot, Paint()..color = potColor);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.25, h * 0.67, w * 0.50, h * 0.07),
        Radius.circular(h * 0.035),
      ),
      Paint()..color = rimColor,
    );
  }

  void _leaf(Canvas canvas, Offset base, double degrees, double length, Color color) {
    final width = length * 0.36;
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(degrees * math.pi / 180);

    final path = Path()
      ..cubicTo(width, -length * 0.22, width * 0.75, -length * 0.82, 0, -length)
      ..cubicTo(-width * 0.75, -length * 0.82, -width, -length * 0.22, 0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawLine(
      Offset.zero,
      Offset(0, -length * 0.88),
      Paint()
        ..color = BaseColors.white40
        ..strokeWidth = math.max(1, length * 0.025)
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PlantPainter oldDelegate) => false;
}

class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({required this.motion, super.key});

  final Animation<double> motion;

  static const _icons = [
    Icons.menu_book_rounded,
    Icons.forum_rounded,
    Icons.quiz_rounded,
    Icons.view_in_ar_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: _stage,
        height: _stage,
        child: AnimatedBuilder(
          animation: motion,
          builder: (context, _) {
            final t = motion.value;
            const orbit = 118.0;
            return Stack(
              alignment: Alignment.center,
              children: [
                const _Glow(size: 300, opacity: 0.07),
                const _Glow(size: 236, opacity: 0.09),
                Container(
                  width: 236,
                  height: 236,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: BaseColors.white30, width: 1.5),
                  ),
                ),
                for (var i = 0; i < _icons.length; i++)
                  Positioned(
                    left: _stage / 2 + math.cos(2 * math.pi * (t + i / 4)) * orbit - 22,
                    top:
                        _stage / 2 +
                        math.sin(2 * math.pi * (t + i / 4)) * orbit -
                        22 +
                        _bob(t, i * 0.25, amplitude: 3),
                    child: _IconChip(icon: _icons[i]),
                  ),
                Container(
                  width: 128,
                  height: 128,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: BaseColors.white100,
                    boxShadow: [
                      BoxShadow(
                        color: BaseColors.black30,
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Image.asset('assets/icons/tanampedia-logo.png', fit: BoxFit.contain),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class CatalogIllustration extends StatelessWidget {
  const CatalogIllustration({required this.motion, super.key});

  final Animation<double> motion;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: _stage,
        height: _stage,
        child: AnimatedBuilder(
          animation: motion,
          builder: (context, _) {
            final t = motion.value;
            return Stack(
              children: [
                const Positioned.fill(child: Center(child: _Glow(size: 280, opacity: 0.08))),
                const Positioned(left: 55, top: 6, child: _SearchPill()),
                Positioned(
                  left: 26,
                  top: 74 + _bob(t, 0.35),
                  child: Transform.rotate(
                    angle: -0.12,
                    child: const _PlantCard(
                      name: 'Monstera',
                      scientific: 'Monstera deliciosa',
                      light: 0.55,
                      humidity: 0.8,
                    ),
                  ),
                ),
                Positioned(
                  right: 26,
                  top: 62 + _bob(t, 0),
                  child: Transform.rotate(
                    angle: 0.07,
                    child: const _PlantCard(
                      name: 'Lidah mertua',
                      scientific: 'Dracaena trifasciata',
                      light: 0.85,
                      humidity: 0.4,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: BaseColors.white90,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: BaseColors.black20,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 18, color: BaseColors.primary700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Cari nama tanaman...',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FontTheme.bodySmall.copyWith(color: BaseColors.grey500),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({
    required this.name,
    required this.scientific,
    required this.light,
    required this.humidity,
  });

  final String name;
  final String scientific;
  final double light;
  final double humidity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 138,
      height: 184,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: BaseColors.white100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BaseColors.black20,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [BaseColors.primary200, BaseColors.primary400],
                ),
              ),
              padding: const EdgeInsets.all(8),
              child: const CustomPaint(
                painter: PlantPainter(
                  leafColors: [
                    BaseColors.primary800,
                    BaseColors.primary700,
                    BaseColors.primary600,
                  ],
                  potColor: BaseColors.white100,
                  rimColor: BaseColors.primary100,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FontTheme.titleMedium.copyWith(fontSize: 13, color: BaseColors.textPrimary),
          ),
          Text(
            scientific,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FontTheme.bodySmall.copyWith(
              fontSize: 9.5,
              fontStyle: FontStyle.italic,
              color: BaseColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          _CareBar(icon: Icons.wb_sunny_rounded, value: light),
          const SizedBox(height: 5),
          _CareBar(icon: Icons.water_drop_rounded, value: humidity),
        ],
      ),
    );
  }
}

class _CareBar extends StatelessWidget {
  const _CareBar({required this.icon, required this.value});

  final IconData icon;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 11, color: BaseColors.primary600),
        const SizedBox(width: 5),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 5,
                backgroundColor: BaseColors.primary100,
                valueColor: const AlwaysStoppedAnimation(BaseColors.primary500),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ArIllustration extends StatelessWidget {
  const ArIllustration({required this.motion, super.key});

  final Animation<double> motion;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: _stage,
        height: _stage,
        child: AnimatedBuilder(
          animation: motion,
          builder: (context, _) {
            final t = motion.value;
            return Stack(
              children: [
                Positioned(
                  left: 22,
                  right: 22,
                  top: 6,
                  bottom: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: BaseColors.white10,
                      border: Border.all(color: BaseColors.white30, width: 1.5),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 38,
                  height: 70,
                  child: CustomPaint(painter: _FloorPainter()),
                ),
                Positioned(
                  left: 78,
                  top: 56 + _bob(t, 0, amplitude: 3),
                  width: 144,
                  height: 170,
                  child: const CustomPaint(
                    painter: PlantPainter(
                      leafColors: [
                        BaseColors.primary300,
                        BaseColors.primary200,
                        BaseColors.primary400,
                      ],
                      potColor: BaseColors.white90,
                      rimColor: BaseColors.white100,
                    ),
                  ),
                ),
                Positioned(
                  left: 58,
                  top: 54,
                  width: 184,
                  height: 184,
                  child: CustomPaint(
                    painter: _ReticlePainter(
                      scale: 1 + 0.025 * math.sin(2 * math.pi * t * 6),
                    ),
                  ),
                ),
                const Positioned(
                  right: 38,
                  top: 78,
                  height: 148,
                  child: _DimensionLine(),
                ),
                const Positioned(
                  left: 36,
                  top: 16,
                  child: _LabelChip(icon: Icons.view_in_ar_rounded, label: 'AR'),
                ),
                const Positioned(
                  right: 48,
                  top: 140,
                  child: _LabelChip(icon: Icons.straighten_rounded, label: '1:1'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FloorPainter extends CustomPainter {
  const _FloorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.55);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 150, height: 26),
      Paint()..color = BaseColors.black20,
    );
    const radii = [(100.0, 22.0, 0.20), (74.0, 16.0, 0.30), (48.0, 10.0, 0.40)];
    for (final (rx, ry, alpha) in radii) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = BaseColors.white100.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloorPainter oldDelegate) => false;
}

class _ReticlePainter extends CustomPainter {
  const _ReticlePainter({required this.scale});

  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * scale,
      height: size.height * scale,
    );
    const len = 22.0;
    final paint = Paint()
      ..color = BaseColors.white100
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final corner in [
      (rect.topLeft, 1.0, 1.0),
      (rect.topRight, -1.0, 1.0),
      (rect.bottomLeft, 1.0, -1.0),
      (rect.bottomRight, -1.0, -1.0),
    ]) {
      final (point, dx, dy) = corner;
      canvas.drawPath(
        Path()
          ..moveTo(point.dx, point.dy + dy * len)
          ..lineTo(point.dx, point.dy)
          ..lineTo(point.dx + dx * len, point.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) => oldDelegate.scale != scale;
}

class _DimensionLine extends StatelessWidget {
  const _DimensionLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      child: CustomPaint(painter: _DimensionPainter()),
    );
  }
}

class _DimensionPainter extends CustomPainter {
  const _DimensionPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BaseColors.white70
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    canvas.drawLine(Offset(0, 0), Offset(size.width, 0), paint);
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _DimensionPainter oldDelegate) => false;
}

class CommunityIllustration extends StatelessWidget {
  const CommunityIllustration({required this.motion, super.key});

  final Animation<double> motion;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: _stage,
        height: _stage,
        child: AnimatedBuilder(
          animation: motion,
          builder: (context, _) {
            final t = motion.value;
            return Stack(
              children: [
                const Positioned.fill(child: Center(child: _Glow(size: 280, opacity: 0.07))),
                const Positioned(left: 30, bottom: 26, child: _PodiumBar(rank: 2, width: 72, height: 92)),
                const Positioned(left: 111, bottom: 26, child: _PodiumBar(rank: 1, width: 78, height: 124)),
                const Positioned(left: 198, bottom: 26, child: _PodiumBar(rank: 3, width: 72, height: 70)),
                Positioned(
                  left: 30 + (72 - 44) / 2,
                  bottom: 26 + 92 + 8 + _bob(t, 0.30, amplitude: 3),
                  child: const _Avatar(size: 44),
                ),
                Positioned(
                  left: 111 + (78 - 48) / 2,
                  bottom: 26 + 124 + 8 + _bob(t, 0, amplitude: 3),
                  child: const _Avatar(size: 48, crown: true),
                ),
                Positioned(
                  left: 198 + (72 - 44) / 2,
                  bottom: 26 + 70 + 8 + _bob(t, 0.60, amplitude: 3),
                  child: const _Avatar(size: 44),
                ),
                Positioned(
                  left: 12,
                  top: 24 + _bob(t, 0.20),
                  child: const _LabelChip(icon: Icons.military_tech_rounded, label: 'Level naik'),
                ),
                Positioned(
                  right: 8,
                  top: 62 + _bob(t, 0.70),
                  child: const _LabelChip(icon: Icons.eco_rounded, label: '+10 PediaPoint'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PodiumBar extends StatelessWidget {
  const _PodiumBar({required this.rank, required this.width, required this.height});

  final int rank;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.topCenter,
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [BaseColors.white100, BaseColors.white100.withValues(alpha: 0.55)],
        ),
      ),
      child: Text(
        '#$rank',
        style: FontTheme.headlineMedium.copyWith(color: BaseColors.primary700),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size, this.crown = false});

  final double size;
  final bool crown;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BaseColors.white100,
        border: Border.all(color: crown ? _gold : BaseColors.primary200, width: 3),
        boxShadow: [
          BoxShadow(
            color: BaseColors.black20,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(Icons.person_rounded, size: size * 0.55, color: BaseColors.primary600),
    );
    if (!crown) return avatar;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.workspace_premium_rounded, size: 26, color: _gold),
        const SizedBox(height: 2),
        avatar,
      ],
    );
  }
}
