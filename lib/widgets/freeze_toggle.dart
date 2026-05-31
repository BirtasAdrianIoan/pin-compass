import 'package:flutter/material.dart';
import 'package:pin_compas/l10n/app_localizations.dart';

class FreezeToggle extends StatelessWidget {
  const FreezeToggle({
    super.key,
    required this.isLive,
    required this.isRefreshing,
    required this.onFreeze,
    required this.onRefreshOnce,
    required this.onLive,
  });

  final bool isLive;
  final bool isRefreshing;
  final VoidCallback onFreeze;
  final VoidCallback onRefreshOnce;
  final VoidCallback onLive;

  static ButtonStyle _compactStyle(
    BuildContext context, {
    Color? background,
    Color? foregroundColor,
    FontWeight? fontWeight,
  }) {
    final theme = Theme.of(context);
    final selected = background != null;

    return OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      minimumSize: const Size(0, 33),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      textStyle: theme.textTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: fontWeight,
        color: foregroundColor,
      ),
      foregroundColor: foregroundColor,
      backgroundColor: background,
      side: BorderSide(
        width: 2,
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.outline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final busy = isRefreshing;
    final isFrozen = !isLive && !isRefreshing;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(fontSize: 11);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onFreeze,
                  style: _compactStyle(
                    context,
                    background: isFrozen
                        ? theme.colorScheme.primaryContainer
                        : null,
                    foregroundColor: isFrozen
                        ? theme.colorScheme.onPrimaryContainer
                        : null,
                    fontWeight: isFrozen ? FontWeight.w600 : null,
                  ),
                  child: _ButtonLabel(
                    icon: Icons.pause_circle_outline,
                    label: l10n.freeze,
                    style: labelStyle?.copyWith(
                      color: isFrozen
                          ? theme.colorScheme.onPrimaryContainer
                          : null,
                      fontWeight: isFrozen ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  onPressed: busy || isLive ? null : onRefreshOnce,
                  style: _compactStyle(context),
                  child: busy
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : _ButtonLabel(
                          icon: Icons.refresh,
                          label: l10n.refreshOnce,
                          style: labelStyle,
                        ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  onPressed: busy || isLive ? null : onLive,
                  style: _compactStyle(
                    context,
                    background: isLive
                        ? theme.colorScheme.primaryContainer
                        : null,
                    foregroundColor: isLive
                        ? theme.colorScheme.onPrimaryContainer
                        : null,
                    fontWeight: isLive ? FontWeight.w600 : null,
                  ),
                  child: _ButtonLabel(
                    icon: Icons.sensors,
                    label: l10n.live,
                    style: labelStyle?.copyWith(
                      color: isLive
                          ? theme.colorScheme.onPrimaryContainer
                          : null,
                      fontWeight: isLive ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            isLive ? l10n.liveHint : l10n.frozenHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.icon,
    required this.label,
    this.style,
  });

  final IconData icon;
  final String label;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
