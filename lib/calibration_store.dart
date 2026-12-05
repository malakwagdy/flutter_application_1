import 'package:shared_preferences/shared_preferences.dart';

class CalibrationStore {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static Future<void> save(List<double> offsets) async {
    await _prefs.setDouble('offset_x', offsets[0]);
    await _prefs.setDouble('offset_y', offsets[1]);
    await _prefs.setDouble('offset_z', offsets[2]);
  }

  static Future<List<double>> load() async {
    return [
      await _prefs.getDouble('offset_x') ?? 0.0,
      await _prefs.getDouble('offset_y') ?? 0.0,
      await _prefs.getDouble('offset_z') ?? 0.0,
    ];
  }
}
