import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Manages initialization of Hive and SharedPreferences for offline persistence.
class LocalStorageService {
  LocalStorageService({
    required this.prefs,
    required this.artworkBox,
  });

  final SharedPreferences prefs;
  final Box<Map<dynamic, dynamic>> artworkBox;

  static Future<LocalStorageService> initialize() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<Map<dynamic, dynamic>>(
      AppConstants.artworkBoxName,
    );
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs: prefs, artworkBox: box);
  }
}
