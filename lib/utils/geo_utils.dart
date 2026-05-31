import 'dart:math' as math;

/// Bearing from [from] to [to] in degrees (0 = north, clockwise).
double bearingDegrees({
  required double fromLat,
  required double fromLon,
  required double toLat,
  required double toLon,
}) {
  final lat1 = _toRad(fromLat);
  final lat2 = _toRad(toLat);
  final dLon = _toRad(toLon - fromLon);

  final y = math.sin(dLon) * math.cos(lat2);
  final x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
  final bearing = math.atan2(y, x);

  return (_toDeg(bearing) + 360) % 360;
}

/// Haversine distance in meters.
double distanceMeters({
  required double fromLat,
  required double fromLon,
  required double toLat,
  required double toLon,
}) {
  const earthRadius = 6371000.0;
  final dLat = _toRad(toLat - fromLat);
  final dLon = _toRad(toLon - fromLon);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRad(fromLat)) *
          math.cos(_toRad(toLat)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

String formatDistance(double meters) {
  if (meters < 1000) {
    return '${meters.round()}m';
  }
  return '${(meters / 1000).toStringAsFixed(1)}km';
}

String formatCoordinates(double latitude, double longitude) {
  return '${latitude.toStringAsFixed(5)}°, ${longitude.toStringAsFixed(5)}°';
}

double _toRad(double degrees) => degrees * math.pi / 180;

double _toDeg(double radians) => radians * 180 / math.pi;
