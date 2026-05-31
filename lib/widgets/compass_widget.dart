import 'package:flutter/material.dart';

import '../models/compass_target.dart';
import 'compass_painter.dart';

class CompassWidget extends StatelessWidget {
  const CompassWidget({
    super.key,
    this.size = 220,
    required this.headingDegrees,
    required this.hasHeading,
    this.targets = const [],
    this.headingLabel,
  });

  final double size;
  final double headingDegrees;
  final bool hasHeading;
  final List<CompassTarget> targets;
  final String? headingLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: CompassPainter(
              headingDegrees: headingDegrees,
              showLiveHeading: hasHeading,
              targets: targets,
            ),
          ),
        ),
        if (headingLabel != null) ...[
          const SizedBox(height: 8),
          Text(
            headingLabel!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ],
    );
  }
}

class MiniCompassArrow extends StatelessWidget {
  const MiniCompassArrow({
    super.key,
    required this.size,
    required this.headingDegrees,
    required this.hasHeading,
    required this.targetBearingDegrees,
    required this.arrowColor,
  });

  final double size;
  final double headingDegrees;
  final bool hasHeading;
  final double targetBearingDegrees;
  final Color arrowColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: CompassPainter(
          headingDegrees: headingDegrees,
          showLiveHeading: hasHeading,
          targets: [
            CompassTarget(
              bearingDegrees: targetBearingDegrees,
              color: arrowColor,
            ),
          ],
          compact: true,
        ),
      ),
    );
  }
}
