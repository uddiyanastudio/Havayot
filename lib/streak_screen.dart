import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'screens.dart';
import 'streak.dart';
import 'theme.dart';

class StreakScreen extends StatelessWidget {
  final int streak;
  final int totalDays;
  final List<bool> week;
  final int todayIndex;
  final VoidCallback onContinue;

  const StreakScreen({
    super.key,
    required this.streak,
    required this.totalDays,
    required this.week,
    required this.todayIndex,
    required this.onContinue,
  });

  static const _dayLetters = ['א׳', 'ב׳', 'ג׳', 'ד׳', 'ה׳', 'ו׳', 'ש׳'];

  String get _message {
    final next = nextMilestone(streak);
    final left = daysText(next - streak);
    if (streak <= 1) return 'התחלה נהדרת.\nחוזרים מחר כדי להמשיך את הרצף.';
    if (isMilestone(streak)) {
      return 'אבן דרך! הגעתם ל־${daysText(streak)} רצופים.\nאבן הדרך הבאה בעוד $left.';
    }
    return 'עבודה מצוינת. שמרתם על הרצף.\nאבן הדרך הבאה בעוד $left.';
  }

  @override
  Widget build(BuildContext context) {
    final next = nextMilestone(streak);
    final fraction = (streak / next).clamp(0.0, 1.0);
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(child: _content(next, fraction)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PillButton(label: 'המשך', onTap: onContinue, height: 62),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(int next, double fraction) {
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                groupDigits(totalDays),
                style: ts(30, w: 500, color: C.ink.withOpacity(0.75)),
              ),
              Text(
                'ימים בסך הכל',
                style: ts(16, color: C.ink.withOpacity(0.6)),
              ),
            ],
          ),
        ),
        const Spacer(flex: 2),
        SizedBox(
          width: 290,
          height: 250,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(290, 250),
                painter: _LaurelPainter(),
              ),
              Text(
                '$streak',
                style: ts(streak >= 100 ? 78 : 96, w: 300, height: 1.0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(streak == 1 ? 'יום רצוף' : 'ימים רצופים', style: ts(34, w: 800)),
        const Spacer(flex: 2),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      _dayLetters[i],
                      style: ts(
                        18,
                        w: i == todayIndex ? 800 : 400,
                        color: i == todayIndex ? C.orangeDark : C.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: week[i] ? C.orange : C.divider,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        _MilestoneBar(fraction: fraction),
        const SizedBox(height: 30),
        Text(_message, textAlign: TextAlign.center, style: ts(19, height: 1.6)),
        const Spacer(flex: 2),
      ],
    );
  }
}

class _MilestoneBar extends StatelessWidget {
  final double fraction;
  const _MilestoneBar({required this.fraction});

  @override
  Widget build(BuildContext context) {
    const h = 30.0;
    return LayoutBuilder(
      builder: (context, box) {
        final fill = math.max(h, box.maxWidth * fraction);
        return SizedBox(
          height: h,
          width: double.infinity,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E8E2),
                  borderRadius: BorderRadius.circular(h),
                ),
              ),
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: fill,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(h),
                    gradient: const LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [Color(0xFFFF6B3D), Color(0xFFFFB08A)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: C.orange.withOpacity(0.35),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: C.orange.withOpacity(0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.star_rounded,
                    size: 20,
                    color: C.orange.withOpacity(0.55),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LaurelPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width / 2, cy = s.height * 0.5;
    final r = s.height * 0.4;
    final len = s.height * 0.17;
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 9; i++) {
        final t =
            0.35 + i * 0.30; // radians from straight down, going up the side
        final px = cx + side * r * math.sin(t);
        final py = cy + r * math.cos(t);
        final tangent = side < 0
            ? math.atan2(-math.sin(t), -math.cos(t))
            : math.atan2(-math.sin(t), math.cos(t));
        final shade = 0.55 + 0.35 * (i / 8);
        final paint = Paint()
          ..color = const Color(0xFFF2C7B3).withOpacity(shade);
        final scale = 1.0 - i * 0.03;
        _leaf(
          c,
          Offset(px, py),
          tangent - 0.65 * side * -1,
          len * scale,
          paint,
        );
        _leaf(
          c,
          Offset(px, py),
          tangent + 0.65 * side * -1,
          len * scale * 0.9,
          paint,
        );
      }
    }
  }

  void _leaf(Canvas c, Offset base, double angle, double len, Paint p) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -len * 0.3, len, 0)
      ..quadraticBezierTo(len * 0.5, len * 0.3, 0, 0);
    c.drawPath(path, p);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
