import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// 本地存储服务
class StorageService {

  StorageService._();
  static StorageService? _instance;
  late SharedPreferences _prefs;

  static Future<StorageService> getInstance() async {
    if (_instance == null) {
      _instance = StorageService._();
      await _instance!._init();
    }
    return _instance!;
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== Token 相关 ====================

  /// 保存 Access Token
  Future<bool> setAccessToken(String token) async {
    return await _prefs.setString(AppConstants.keyAccessToken, token);
  }

  /// 获取 Access Token
  String? getAccessToken() {
    return _prefs.getString(AppConstants.keyAccessToken);
  }

  /// 保存 Refresh Token
  Future<bool> setRefreshToken(String token) async {
    return await _prefs.setString(AppConstants.keyRefreshToken, token);
  }

  /// 获取 Refresh Token
  String? getRefreshToken() {
    return _prefs.getString(AppConstants.keyRefreshToken);
  }

  /// 保存 Access Token 过期时间
  Future<bool> setAccessTokenExpireTime(int timestamp) async {
    return await _prefs.setInt(
        AppConstants.keyAccessTokenExpireTime, timestamp);
  }

  /// 获取 Access Token 过期时间
  int? getAccessTokenExpireTime() {
    return _prefs.getInt(AppConstants.keyAccessTokenExpireTime);
  }

  /// 保存 Refresh Token 过期时间
  Future<bool> setRefreshTokenExpireTime(int timestamp) async {
    return await _prefs.setInt(
        AppConstants.keyRefreshTokenExpireTime, timestamp);
  }

  /// 获取 Refresh Token 过期时间
  int? getRefreshTokenExpireTime() {
    return _prefs.getInt(AppConstants.keyRefreshTokenExpireTime);
  }

  /// 检查 Token 是否过期
  bool isTokenExpired() {
    final expireTime = getAccessTokenExpireTime();
    if (expireTime == null) return true;
    return DateTime.now().millisecondsSinceEpoch >= expireTime;
  }

  /// 检查 Refresh Token 是否过期
  bool isRefreshTokenExpired() {
    final expireTime = getRefreshTokenExpireTime();
    if (expireTime == null) return true;
    return DateTime.now().millisecondsSinceEpoch >= expireTime;
  }

  /// 清除所有 Token
  Future<void> clearTokens() async {
    await _prefs.remove(AppConstants.keyAccessToken);
    await _prefs.remove(AppConstants.keyRefreshToken);
    await _prefs.remove(AppConstants.keyAccessTokenExpireTime);
    await _prefs.remove(AppConstants.keyRefreshTokenExpireTime);
  }

  // ==================== 用户信息相关 ====================

  /// 保存用户信息
  Future<bool> setUserInfo(Map<String, dynamic> userInfo) async {
    return await _prefs.setString(
      AppConstants.keyUserInfo,
      jsonEncode(userInfo),
    );
  }

  /// 获取用户信息
  Map<String, dynamic>? getUserInfo() {
    final userInfoStr = _prefs.getString(AppConstants.keyUserInfo);
    if (userInfoStr == null) return null;
    return jsonDecode(userInfoStr) as Map<String, dynamic>;
  }

  /// 清除用户信息
  Future<bool> clearUserInfo() async {
    return await _prefs.remove(AppConstants.keyUserInfo);
  }

  /// 保存企业信息
  Future<bool> setEnterprise(Map<String, dynamic> enterprise) async {
    return await _prefs.setString(
      AppConstants.keyEnterprise,
      jsonEncode(enterprise),
    );
  }

  /// 获取企业信息
  Map<String, dynamic>? getEnterprise() {
    final enterpriseStr = _prefs.getString(AppConstants.keyEnterprise);
    if (enterpriseStr == null) return null;
    return jsonDecode(enterpriseStr) as Map<String, dynamic>;
  }

  /// 清除企业信息
  Future<bool> clearEnterprise() async {
    return await _prefs.remove(AppConstants.keyEnterprise);
  }

  // ==================== 应用设置相关 ====================

  /// 保存关怀模式
  Future<bool> setCareMode(bool enabled) async {
    return await _prefs.setBool(AppConstants.keyCareMode, enabled);
  }

  /// 获取关怀模式
  bool getCareMode() {
    return _prefs.getBool(AppConstants.keyCareMode) ?? false;
  }

  /// 保存字体大小级别
  Future<bool> setFontSizeLevel(int level) async {
    return await _prefs.setInt(AppConstants.keyFontSizeLevel, level);
  }

  /// 获取字体大小级别
  int getFontSizeLevel() {
    return _prefs.getInt(AppConstants.keyFontSizeLevel) ?? 0;
  }

  /// 保存考试引导页访问状态
  Future<bool> setExamGuideVisited(bool visited) async {
    return await _prefs.setBool(AppConstants.keyExamGuideVisited, visited);
  }

  /// 获取考试引导页访问状态
  bool getExamGuideVisited() {
    return _prefs.getBool(AppConstants.keyExamGuideVisited) ?? false;
  }

  // ==================== 通用方法 ====================

  /// 保存字符串
  Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  /// 获取字符串
  String? getString(String key) {
    return _prefs.getString(key);
  }

  /// 保存整数
  Future<bool> setInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  /// 获取整数
  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  /// 保存布尔值
  Future<bool> setBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  /// 获取布尔值
  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  /// 保存双精度浮点数
  Future<bool> setDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  /// 获取双精度浮点数
  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  /// 删除指定键
  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  /// 清除所有数据
  Future<bool> clear() async {
    return await _prefs.clear();
  }

  /// 检查键是否存在
  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  /// 清除所有认证相关数据
  Future<void> clearAuthData() async {
    await clearTokens();
    await clearUserInfo();
    await clearEnterprise();
  }
}
