import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/saved_pin.dart';
import '../utils/geo_utils.dart';
import 'compass_widget.dart';

class PinListTile extends StatelessWidget {
  const PinListTile({
    super.key,
    required this.pin,
    required this.createdLabel,
    required this.distanceLabel,
    required this.bearingDegrees,
    required this.headingDegrees,
    required this.hasHeading,
    required this.isSelected,
    required this.onSelected,
    required this.deleteTooltip,
    required this.onDelete,
  });

  final SavedPin pin;
  final String createdLabel;
  final String distanceLabel;
  final double? bearingDegrees;
  final double headingDegrees;
  final bool hasHeading;
  final bool isSelected;
  final ValueChanged<bool?> onSelected;
  final String deleteTooltip;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coords = formatCoordinates(pin.latitude, pin.longitude);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: pin.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? pin.color : pin.color.withValues(alpha: 0.35),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(2, 12, 2, 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Transform.scale(
                    scale: 0.85,
                    child: Checkbox(
                      value: isSelected,
                      onChanged: onSelected,
                      activeColor: pin.color,
                      side: BorderSide(color: pin.color, width: 1.5),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => onSelected(!isSelected),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            pin.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: pin.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            createdLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            coords,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      distanceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: pin.color,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                if (bearingDegrees != null)
                  Center(
                    child: MiniCompassArrow(
                      size: 44,
                      headingDegrees: headingDegrees,
                      hasHeading: hasHeading,
                      targetBearingDegrees: bearingDegrees!,
                      arrowColor: pin.color,
                    ),
                  ),
                Center(
                  child: IconButton(
                    onPressed: onDelete,
                    tooltip: deleteTooltip,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints.tightFor(width: 32, height: 32),
                    icon: Icon(Icons.remove, color: pin.color, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String formatPinCreatedAt(DateTime createdAt, Locale locale) {
  return DateFormat('dd-MMM-yyyy HH:mm:ss', locale.toLanguageTag())
      .format(createdAt);
}
