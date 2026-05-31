import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_pin.dart';

class PinStorage {
  static const _storageKey = 'saved_pins';

  Future<List<SavedPin>> loadPins() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      return SavedPin.decodeList(raw);
    } catch (_) {
      await prefs.remove(_storageKey);
      return [];
    }
  }

  Future<void> savePins(List<SavedPin> pins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, SavedPin.encodeList(pins));
  }
}
