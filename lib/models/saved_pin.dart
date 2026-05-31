import 'dart:convert';

import 'package:flutter/material.dart';

class SavedPin {
  const SavedPin({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    required this.colorValue,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final int colorValue;

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'createdAt': createdAt.toIso8601String(),
        'colorValue': colorValue,
      };

  factory SavedPin.fromJson(Map<String, dynamic> json) => SavedPin(
        id: json['id'] as String,
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        colorValue: json['colorValue'] as int,
      );

  static String encodeList(List<SavedPin> pins) =>
      jsonEncode(pins.map((p) => p.toJson()).toList());

  static List<SavedPin> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SavedPin.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

const maxSavedPins = 5;

/// Distinct row colors assigned when a pin is created (at least [maxSavedPins]).
const pinPalette = <Color>[
  Color(0xFF1565C0),
  Color(0xFF2E7D32),
  Color(0xFF6A1B9A),
  Color(0xFFE65100),
  Color(0xFF00838F),
  Color(0xFFC62828),
  Color(0xFF4527A0),
  Color(0xFF558B2F),
];

/// First palette color not already used by [pins].
Color pickUnusedPinColor(List<SavedPin> pins) {
  final used = pins.map((p) => p.colorValue).toSet();
  for (final color in pinPalette) {
    if (!used.contains(color.toARGB32())) {
      return color;
    }
  }
  return pinPalette.first;
}
