import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_localizations.dart';
import '../models/compass_target.dart';
import '../models/saved_pin.dart';
import '../services/location_service.dart';
import '../services/pin_storage.dart';
import '../utils/geo_utils.dart';
import '../widgets/add_pin_dialog.dart';
import '../widgets/compass_widget.dart';
import '../widgets/freeze_toggle.dart';
import '../widgets/pin_list_tile.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _pinStorage = PinStorage();
  final _locationService = LocationService();
  final _uuid = const Uuid();

  List<SavedPin> _pins = [];
  final Set<String> _selectedPinIds = {};
  Position? _position;
  bool _locationDenied = false;

  double _headingDegrees = 0;
  bool _hasHeading = false;
  bool _isLive = false;
  bool _isRefreshing = false;
  int _refreshSession = 0;
  bool _refreshGotSensorUpdate = false;

  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<Position>? _positionSub;

  @override
  void initState() {
    super.initState();
    _loadPins();
    _initLocationPermission();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshOnce());
  }

  @override
  void dispose() {
    _refreshSession++;
    _stopLiveSensors();
    super.dispose();
  }

  Future<void> _loadPins() async {
    final pins = await _pinStorage.loadPins();
    if (mounted) {
      setState(() => _pins = pins);
    }
  }

  Future<void> _initLocationPermission() async {
    final allowed = await _locationService.ensurePermission();
    if (!mounted) {
      return;
    }
    if (!allowed) {
      setState(() => _locationDenied = true);
    }
  }

  bool get _sensorsUpdating => _isLive || _isRefreshing;

  void _markRefreshSensorUpdate() {
    if (_isRefreshing) {
      _refreshGotSensorUpdate = true;
    }
  }

  void _stopLiveSensors() {
    _compassSub?.cancel();
    _compassSub = null;
    _positionSub?.cancel();
    _positionSub = null;
  }

  void _startLiveSensors() {
    _stopLiveSensors();
    _compassSub = FlutterCompass.events?.listen(_onCompassEvent);
    _positionSub = _locationService.positionStream().listen(_onPosition);
  }

  void _onCompassEvent(CompassEvent event) {
    if (!_sensorsUpdating || !mounted) {
      return;
    }
    final heading = event.heading;
    final hasHeading = heading != null && !heading.isNaN;
    _markRefreshSensorUpdate();
    setState(() {
      _hasHeading = hasHeading;
      _headingDegrees = hasHeading ? heading : _headingDegrees;
    });
  }

  void _onPosition(Position position) {
    if (!_sensorsUpdating || !mounted) {
      return;
    }
    _markRefreshSensorUpdate();
    setState(() => _position = position);
  }

  void _freeze() {
    _refreshSession++;
    _stopLiveSensors();
    if (mounted) {
      setState(() {
        _isLive = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _goLive() async {
    if (_isLive || _isRefreshing || !mounted) {
      return;
    }
    setState(() => _isLive = true);
    _startLiveSensors();

    final position = await _locationService.getCurrentPosition();
    if (mounted && position != null) {
      setState(() => _position = position);
    }
  }

  Future<void> _refreshOnce({bool userInitiated = false}) async {
    if (_isRefreshing || _isLive || !mounted) {
      return;
    }

    _refreshSession++;
    final session = _refreshSession;
    _refreshGotSensorUpdate = false;
    _stopLiveSensors();

    setState(() {
      _isLive = false;
      _isRefreshing = true;
    });

    _startLiveSensors();

    final position = await _locationService.getCurrentPosition();
    if (!mounted || session != _refreshSession) {
      return;
    }
    if (position != null) {
      setState(() => _position = position);
      _refreshGotSensorUpdate = true;
    }

    final minDuration = userInitiated
        ? const Duration(seconds: 5)
        : const Duration(seconds: 2);
    const maxWaitForUpdate = Duration(seconds: 3);
    final started = DateTime.now();

    while (mounted && session == _refreshSession) {
      final elapsed = DateTime.now().difference(started);
      if (elapsed >= minDuration && _refreshGotSensorUpdate) {
        break;
      }
      if (elapsed >= minDuration + maxWaitForUpdate) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    if (mounted && session == _refreshSession) {
      _stopLiveSensors();
      setState(() => _isRefreshing = false);
    }
  }

  List<CompassTarget> _compassTargets() {
    final targets = <CompassTarget>[];
    for (final pin in _pins) {
      if (!_selectedPinIds.contains(pin.id)) {
        continue;
      }
      final bearing = _bearingToPin(pin);
      if (bearing != null) {
        targets.add(
          CompassTarget(bearingDegrees: bearing, color: pin.color),
        );
      }
    }
    return targets;
  }

  double? _bearingToPin(SavedPin pin) {
    final position = _position;
    if (position == null) {
      return null;
    }
    return bearingDegrees(
      fromLat: position.latitude,
      fromLon: position.longitude,
      toLat: pin.latitude,
      toLon: pin.longitude,
    );
  }

  String _distanceLabel(SavedPin pin) {
    final position = _position;
    if (position == null) {
      return '—';
    }
    final meters = distanceMeters(
      fromLat: position.latitude,
      fromLon: position.longitude,
      toLat: pin.latitude,
      toLon: pin.longitude,
    );
    return formatDistance(meters);
  }

  Future<void> _addPin() async {
    final l10n = AppLocalizations.of(context)!;
    if (_pins.length >= maxSavedPins) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maxPinsReached(maxSavedPins))),
      );
      return;
    }

    final result = await showAddPinDialog(
      context: context,
      getCurrentPosition: _locationService.getCurrentPosition,
    );
    if (result == null || !mounted) {
      return;
    }

    if (_pins.length >= maxSavedPins) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maxPinsReached(maxSavedPins))),
      );
      return;
    }

    final updated = List<SavedPin>.from(_pins);
    final pin = SavedPin(
      id: _uuid.v4(),
      name: result.name,
      latitude: result.latitude,
      longitude: result.longitude,
      createdAt: DateTime.now(),
      colorValue: pickUnusedPinColor(updated).toARGB32(),
    );

    updated.add(pin);
    await _pinStorage.savePins(updated);
    if (mounted) {
      setState(() => _pins = updated);
    }
  }

  Future<void> _deletePin(String pinId) async {
    final updated = _pins.where((p) => p.id != pinId).toList();
    await _pinStorage.savePins(updated);
    if (!mounted) {
      return;
    }
    setState(() {
      _pins = updated;
      _selectedPinIds.remove(pinId);
    });
  }

  void _onPinSelected(String pinId, bool? selected) {
    setState(() {
      if (selected == true) {
        _selectedPinIds.add(pinId);
      } else {
        _selectedPinIds.remove(pinId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final compassTargets = _compassTargets();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      Text(
                        l10n.poweredBy,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 10,
                            ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _addPin,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(l10n.addPin),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: CompassWidget(
                size: 200,
                headingDegrees: _headingDegrees,
                hasHeading: _hasHeading,
                targets: compassTargets,
                headingLabel: _hasHeading
                    ? '${_headingDegrees.round()}°'
                    : l10n.compassUnavailable,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: FreezeToggle(
                isLive: _isLive,
                isRefreshing: _isRefreshing,
                onFreeze: _freeze,
                onRefreshOnce: () => _refreshOnce(userInitiated: true),
                onLive: _goLive,
              ),
            ),
            if (_locationDenied)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l10n.locationPermissionDenied,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
              child: Text(
                l10n.savedPins,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Expanded(
              child: _pins.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noPinsYet,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: _pins.length,
                      itemBuilder: (context, index) {
                        final pin = _pins[index];
                        final bearing = _bearingToPin(pin);

                        return PinListTile(
                          pin: pin,
                          createdLabel: formatPinCreatedAt(
                            pin.createdAt,
                            locale,
                          ),
                          distanceLabel: _distanceLabel(pin),
                          bearingDegrees: bearing,
                          headingDegrees: _headingDegrees,
                          hasHeading: _hasHeading,
                          isSelected: _selectedPinIds.contains(pin.id),
                          onSelected: (value) =>
                              _onPinSelected(pin.id, value),
                          deleteTooltip: l10n.deletePin,
                          onDelete: () => _deletePin(pin.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
