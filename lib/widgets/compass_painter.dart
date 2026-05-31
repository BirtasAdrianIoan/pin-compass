import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/compass_target.dart';

class CompassPainter extends CustomPainter {
  CompassPainter({
    required this.headingDegrees,
    required this.showLiveHeading,
    this.targets = const [],
    this.compact = false,
  });

  final double headingDegrees;
  final bool showLiveHeading;
  final List<CompassTarget> targets;
  final bool compact;

  static const _cardinals = <String, double>{
    'N': 0,
    'E': 90,
    'S': 180,
    'W': 270,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    if (showLiveHeading) {
      canvas.rotate(-headingDegrees * math.pi / 180);
    }

    if (!compact) {
      _drawDial(canvas, radius);
      _drawCardinals(canvas, radius);
      _drawNeedle(canvas, radius * 0.72);
    } else {
      _drawCompactDial(canvas, radius);
    }

    for (var i = 0; i < targets.length; i++) {
      final target = targets[i];
      if (compact) {
        _drawCompactPinArrow(
          canvas,
          radius * 0.92,
          target.bearingDegrees,
          target.color,
        );
      } else {
        final lengthScale = (0.82 - i * 0.04).clamp(0.62, 0.82);
        _drawTargetArrow(
          canvas,
          radius * lengthScale,
          target.bearingDegrees,
          target.color,
        );
      }
    }

    canvas.restore();

    if (!compact) {
      _drawCenterCap(canvas, center);
    }
  }

  void _drawDial(Canvas canvas, double radius) {
    final outerRing = Paint()
      ..color = const Color(0xFF1E3A5F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.06;

    final fill = Paint()..color = const Color(0xFFF4F7FB);
    canvas.drawCircle(Offset.zero, radius * 0.92, fill);
    canvas.drawCircle(Offset.zero, radius * 0.92, outerRing);

    final tickPaint = Paint()
      ..color = const Color(0xFF5C6B7A)
      ..strokeCap = StrokeCap.round;

    for (var degrees = 0; degrees < 360; degrees += 10) {
      final radians = degrees * math.pi / 180;
      final isMajor = degrees % 30 == 0;
      final inner = radius * (isMajor ? 0.72 : 0.78);
      final outer = radius * 0.88;
      canvas.drawLine(
        Offset(math.sin(radians) * inner, -math.cos(radians) * inner),
        Offset(math.sin(radians) * outer, -math.cos(radians) * outer),
        tickPaint..strokeWidth = isMajor ? 2.5 : 1.2,
      );
    }
  }

  void _drawCompactDial(Canvas canvas, double radius) {
    final ring = Paint()
      ..color = const Color(0xFF90A4AE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset.zero, radius * 0.9, ring);
  }

  void _drawCompactPinArrow(
    Canvas canvas,
    double reach,
    double bearingDegrees,
    Color color,
  ) {
    final radians = bearingDegrees * math.pi / 180;
    canvas.save();
    canvas.rotate(radians);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final headLength = reach * 0.48;
    final shaftLength = reach - headLength;
    final shaftHalf = reach * 0.10;
    final headHalf = reach * 0.30;
    final tipY = -reach;
    final headBaseY = -shaftLength;

    final path = Path()
      ..moveTo(0, tipY)
      ..lineTo(-headHalf, headBaseY)
      ..lineTo(-shaftHalf, headBaseY)
      ..lineTo(-shaftHalf, 0)
      ..lineTo(shaftHalf, 0)
      ..lineTo(shaftHalf, headBaseY)
      ..lineTo(headHalf, headBaseY)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawCardinals(Canvas canvas, double radius) {
    for (final entry in _cardinals.entries) {
      final radians = entry.value * math.pi / 180;
      final labelRadius = radius * 0.58;
      final offset = Offset(
        math.sin(radians) * labelRadius,
        -math.cos(radians) * labelRadius,
      );

      final isNorth = entry.key == 'N';
      final textPainter = TextPainter(
        text: TextSpan(
          text: entry.key,
          style: TextStyle(
            color: isNorth ? const Color(0xFFC62828) : const Color(0xFF263238),
            fontSize: isNorth ? radius * 0.2 : radius * 0.16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        offset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawNeedle(Canvas canvas, double length) {
    final northPaint = Paint()
      ..color = const Color(0xFFC62828)
      ..style = PaintingStyle.fill;
    final southPaint = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.fill;

    final northPath = Path()
      ..moveTo(0, -length)
      ..lineTo(length * 0.12, 0)
      ..lineTo(-length * 0.12, 0)
      ..close();

    final southPath = Path()
      ..moveTo(0, length * 0.55)
      ..lineTo(length * 0.1, 0)
      ..lineTo(-length * 0.1, 0)
      ..close();

    canvas.drawPath(northPath, northPaint);
    canvas.drawPath(southPath, southPaint);
  }

  void _drawTargetArrow(
    Canvas canvas,
    double length,
    double bearingDegrees,
    Color color,
  ) {
    final radians = bearingDegrees * math.pi / 180;
    canvas.save();
    canvas.rotate(radians);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final width = length * 0.16;
    final path = Path()
      ..moveTo(0, -length)
      ..lineTo(width, -length * 0.35)
      ..lineTo(-width, -length * 0.35)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawCenterCap(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 10, Paint()..color = const Color(0xFF1E3A5F));
    canvas.drawCircle(center, 5, Paint()..color = const Color(0xFFECEFF1));
  }

  @override
  bool shouldRepaint(covariant CompassPainter oldDelegate) {
    return oldDelegate.headingDegrees != headingDegrees ||
        oldDelegate.showLiveHeading != showLiveHeading ||
        oldDelegate.targets != targets ||
        oldDelegate.compact != compact;
  }
}
