import 'package:shared_preferences/shared_preferences.dart';

class TourService {
  static const String _helperMarketTourKey = 'hasSeenHelperMarketTour';
  static const String _helperProjectsTourKey = 'hasSeenHelperProjectsTour';
  static const String _helperProfileTourKey = 'hasSeenHelperProfileTour';

  static const String _hostMarketTourKey = 'hasSeenHostMarketTour';
  static const String _hostProjectsTourKey = 'hasSeenHostProjectsTour';
  static const String _hostProfileTourKey = 'hasSeenHostProfileTour';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Helper Tabs
  static Future<bool> hasSeenHelperMarketTour(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${_helperMarketTourKey}_$userId') ?? false;
  }
  static bool hasSeenHelperMarketTourSync(String userId) {
    return _prefs?.getBool('${_helperMarketTourKey}_$userId') ?? false;
  }
  static Future<void> markHelperMarketTourSeen(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_helperMarketTourKey}_$userId', true);
    await _prefs?.setBool('${_helperMarketTourKey}_$userId', true);
  }

  static Future<bool> hasSeenHelperProjectsTour(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${_helperProjectsTourKey}_$userId') ?? false;
  }
  static bool hasSeenHelperProjectsTourSync(String userId) {
    return _prefs?.getBool('${_helperProjectsTourKey}_$userId') ?? false;
  }
  static Future<void> markHelperProjectsTourSeen(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_helperProjectsTourKey}_$userId', true);
    await _prefs?.setBool('${_helperProjectsTourKey}_$userId', true);
  }

  static Future<bool> hasSeenHelperProfileTour(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${_helperProfileTourKey}_$userId') ?? false;
  }
  static bool hasSeenHelperProfileTourSync(String userId) {
    return _prefs?.getBool('${_helperProfileTourKey}_$userId') ?? false;
  }
  static Future<void> markHelperProfileTourSeen(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_helperProfileTourKey}_$userId', true);
    await _prefs?.setBool('${_helperProfileTourKey}_$userId', true);
  }

  // Host Tabs
  static Future<bool> hasSeenHostMarketTour(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${_hostMarketTourKey}_$userId') ?? false;
  }
  static bool hasSeenHostMarketTourSync(String userId) {
    return _prefs?.getBool('${_hostMarketTourKey}_$userId') ?? false;
  }
  static Future<void> markHostMarketTourSeen(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_hostMarketTourKey}_$userId', true);
    await _prefs?.setBool('${_hostMarketTourKey}_$userId', true);
  }

  static Future<bool> hasSeenHostProjectsTour(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${_hostProjectsTourKey}_$userId') ?? false;
  }
  static bool hasSeenHostProjectsTourSync(String userId) {
    return _prefs?.getBool('${_hostProjectsTourKey}_$userId') ?? false;
  }
  static Future<void> markHostProjectsTourSeen(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_hostProjectsTourKey}_$userId', true);
    await _prefs?.setBool('${_hostProjectsTourKey}_$userId', true);
  }

  static Future<bool> hasSeenHostProfileTour(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${_hostProfileTourKey}_$userId') ?? false;
  }
  static bool hasSeenHostProfileTourSync(String userId) {
    return _prefs?.getBool('${_hostProfileTourKey}_$userId') ?? false;
  }
  static Future<void> markHostProfileTourSeen(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_hostProfileTourKey}_$userId', true);
    await _prefs?.setBool('${_hostProfileTourKey}_$userId', true);
  }
}
