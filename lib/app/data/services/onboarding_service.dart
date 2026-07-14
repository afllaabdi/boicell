import 'package:shared_preferences/shared_preferences.dart';

class OnboardingService {
  static const _key = 'is_first_launch';

  /// cek apakah onboarding perlu ditampilkan
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? true;
  }

  /// simpan bahwa onboarding sudah selesai
  static Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, false);
  }
}
