import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储服务
///
/// 基于 SharedPreferences 封装，提供类型安全的存储接口
@singleton
class StorageService {
  late SharedPreferences _prefs;

  static StorageService? _instance;

  /// 初始化存储服务，在 main() 中调用
  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  static Future<StorageService> getInstance() async {
    if (_instance != null) return _instance!;
    final service = StorageService();
    await service.init();
    _instance = service;
    return service;
  }

  /// 同步获取实例（需要先调用 getInstance）
  static StorageService get instance {
    if (_instance == null) {
      throw StateError('StorageService not initialized. Call getInstance() first.');
    }
    return _instance!;
  }

  // ─── String ───────────────────────────────────────────────────────────────

  Future<bool> setString(String key, String value) => _prefs.setString(key, value);

  String? getString(String key) => _prefs.getString(key);

  // ─── int ──────────────────────────────────────────────────────────────────

  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);

  int? getInt(String key) => _prefs.getInt(key);

  // ─── bool ─────────────────────────────────────────────────────────────────

  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  // ─── double ───────────────────────────────────────────────────────────────

  Future<bool> setDouble(String key, double value) => _prefs.setDouble(key, value);

  double? getDouble(String key) => _prefs.getDouble(key);

  // ─── List<String> ─────────────────────────────────────────────────────────

  Future<bool> setStringList(String key, List<String> value) => _prefs.setStringList(key, value);

  List<String>? getStringList(String key) => _prefs.getStringList(key);

  // ─── Object (JSON) ────────────────────────────────────────────────────────

  /// 存储对象（自动 JSON 序列化）
  Future<bool> setObject(String key, Object value) {
    return setString(key, jsonEncode(value));
  }

  /// 读取对象（自动 JSON 反序列化）
  T? getObject<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final json = getString(key);
    if (json == null) return null;
    try {
      return fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ─── 通用操作 ─────────────────────────────────────────────────────────────

  /// 检查 key 是否存在
  bool containsKey(String key) => _prefs.containsKey(key);

  /// 删除指定 key
  Future<bool> remove(String key) => _prefs.remove(key);

  /// 清空所有存储
  Future<bool> clear() => _prefs.clear();

  /// 获取所有 key
  Set<String> getKeys() => _prefs.getKeys();

  // ─── Auth 专用方法 ────────────────────────────────────────────────────────

  String? getAccessToken() => getString('access_token');
  Future<bool> setAccessToken(String value) => setString('access_token', value);

  String? getRefreshToken() => getString('refresh_token');
  Future<bool> setRefreshToken(String value) => setString('refresh_token', value);

  Future<bool> setAccessTokenExpireTime(int value) => setInt('access_token_expire', value);
  Future<bool> setRefreshTokenExpireTime(int value) => setInt('refresh_token_expire', value);

  bool isTokenExpired() {
    final expireTime = getInt('access_token_expire');
    if (expireTime == null) return true;
    return DateTime.now().millisecondsSinceEpoch > expireTime;
  }

  Map<String, dynamic>? getUserInfo() {
    final jsonStr = getString('user_info');
    if (jsonStr == null) return null;
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<bool> setUserInfo(Map<String, dynamic> value) => setString('user_info', jsonEncode(value));

  Future<void> clearAuthData() async {
    await remove('access_token');
    await remove('refresh_token');
    await remove('access_token_expire');
    await remove('refresh_token_expire');
    await remove('user_info');
  }

  // ─── App Settings 专用方法 ────────────────────────────────────────────────

  bool? getCareMode() => getBool('care_mode');
  Future<bool> setCareMode(bool value) => setBool('care_mode', value);

  int? getFontSizeLevel() => getInt('font_size_level');
  Future<bool> setFontSizeLevel(int value) => setInt('font_size_level', value);

  bool? getExamGuideVisited() => getBool('exam_guide_visited');
  Future<bool> setExamGuideVisited(bool value) => setBool('exam_guide_visited', value);
}
