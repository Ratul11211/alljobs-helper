import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final map = profile.toMap();
    for (final entry in map.entries) {
      await prefs.setString(entry.key, entry.value);
    }
    await prefs.setBool('is_onboarded', true);
  }

  Future<UserProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = UserProfile().toMap().keys;
    final map = <String, String?>{};
    for (final key in keys) {
      map[key] = prefs.getString(key);
    }
    return UserProfile.fromMap(map);
  }

  Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_onboarded') ?? false;
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
