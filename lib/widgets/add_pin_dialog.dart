import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pin_compas/l10n/app_localizations.dart';

class AddPinResult {
  const AddPinResult({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;
}

Future<AddPinResult?> showAddPinDialog({
  required BuildContext context,
  required Future<Position?> Function() getCurrentPosition,
}) {
  return showDialog<AddPinResult>(
    context: context,
    builder: (context) => _AddPinDialog(getCurrentPosition: getCurrentPosition),
  );
}

class _AddPinDialog extends StatefulWidget {
  const _AddPinDialog({required this.getCurrentPosition});

  final Future<Position?> Function() getCurrentPosition;

  @override
  State<_AddPinDialog> createState() => _AddPinDialogState();
}

class _AddPinDialogState extends State<_AddPinDialog> {
  final _nameController = TextEditingController();
  double? _latitude;
  double? _longitude;
  bool _loadingLocation = true;
  bool _locationFailed = false;

  bool get _canSave =>
      !_loadingLocation && !_locationFailed && _latitude != null && _longitude != null;

  @override
  void initState() {
    super.initState();
    _captureLocation();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _captureLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationFailed = false;
      _latitude = null;
      _longitude = null;
    });

    final position = await widget.getCurrentPosition();
    if (!mounted) {
      return;
    }

    if (position == null) {
      setState(() {
        _loadingLocation = false;
        _locationFailed = true;
      });
      return;
    }

    setState(() {
      _loadingLocation = false;
      _locationFailed = false;
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  void _save() {
    if (!_canSave) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.nameRequired)),
      );
      return;
    }

    Navigator.of(context).pop(
      AddPinResult(
        name: name,
        latitude: _latitude!,
        longitude: _longitude!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.addLocation),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.pinName,
              border: const OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 12),
          if (_loadingLocation)
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.gettingLocation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            )
          else if (_locationFailed)
            Text(
              l10n.locationUnavailable,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            )
          else
            Row(
              children: [
                Icon(
                  Icons.my_location,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${_latitude!.toStringAsFixed(5)}°, ${_longitude!.toStringAsFixed(5)}°',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _canSave ? _save : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
