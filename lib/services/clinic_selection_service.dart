import 'package:shared_preferences/shared_preferences.dart';

class ClinicSelectionService {
  static const _key = 'selected_clinic_id';

  // Save selected clinic ID
  static Future<void> setSelectedClinicId(int? clinicId) async {
    final prefs = await SharedPreferences.getInstance();
    if (clinicId != null) {
      await prefs.setInt(_key, clinicId);
    } else {
      await prefs.remove(_key);
    }
  }

  // Get selected clinic ID
  static Future<int?> getSelectedClinicId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key);
  }
}
