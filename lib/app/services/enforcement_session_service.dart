import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../data/models/enforcement_session.dart';
import '../data/models/enforcement_file.dart';
import '../core/utils/app_logger.dart';

/// 执法会话管理服务
class EnforcementSessionService extends GetxService {
  static const String _currentSessionKey = 'current_enforcement_session';
  static const String _sessionsKey = 'enforcement_sessions';

  late SharedPreferences _prefs;
  final currentSession = Rx<EnforcementSession?>(null);
  final hasActiveSession = false.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _prefs = await SharedPreferences.getInstance();
    _loadCurrentSession();
  }

  /// 加载当前会话
  void _loadCurrentSession() {
    try {
      final jsonString = _prefs.getString(_currentSessionKey);
      if (jsonString != null) {
        currentSession.value = EnforcementSession.fromJson(
          jsonDecode(jsonString),
        );
        hasActiveSession.value =
            currentSession.value?.status == SessionStatus.active;
      }
    } catch (e, stackTrace) {
      AppLogger.e('加载当前会话失败', error: e, stackTrace: stackTrace);
    }
  }

  /// 开始新会话
  EnforcementSession startSession({String? deviceId, LocationInfo? location}) {
    if (hasActiveSession.value) {
      endSession();
    }

    final session = EnforcementSession(
      sessionId:
          'session_${DateTime.now().millisecondsSinceEpoch}_${_generateRandomId()}',
      startTime: DateTime.now(),
      files: [],
      deviceId: deviceId,
      location: location,
      status: SessionStatus.active,
    );

    currentSession.value = session;
    hasActiveSession.value = true;
    _saveCurrentSession();

    return session;
  }

  /// 结束当前会话
  void endSession() {
    if (currentSession.value == null) return;

    currentSession.value!.status = SessionStatus.ended;
    currentSession.value!.endTime = DateTime.now();
    _saveToSessionList(currentSession.value!);

    currentSession.value = null;
    hasActiveSession.value = false;
    _prefs.remove(_currentSessionKey);
  }

  /// 添加文件到当前会话
  void addFileToSession(EnforcementFile file) {
    if (currentSession.value == null) {
      startSession();
    }

    if (currentSession.value != null) {
      currentSession.value!.files.add(file);
      _saveCurrentSession();
    }
  }

  /// 从会话中移除文件
  void removeFileFromSession(String fileId) {
    if (currentSession.value == null) return;
    currentSession.value!.files.removeWhere((f) => f.id == fileId);
    _saveCurrentSession();
  }

  /// 更新会话位置
  void updateSessionLocation(LocationInfo location) {
    if (currentSession.value != null) {
      currentSession.value!.location = location;
      _saveCurrentSession();
    }
  }

  /// 保存当前会话
  void _saveCurrentSession() {
    if (currentSession.value != null) {
      _prefs.setString(
        _currentSessionKey,
        jsonEncode(currentSession.value!.toJson()),
      );
    }
  }

  /// 保存到会话列表
  void _saveToSessionList(EnforcementSession session) {
    try {
      final sessions = getAllSessions();
      sessions.insert(0, session);
      final jsonList = sessions.map((s) => s.toJson()).toList();
      _prefs.setString(_sessionsKey, jsonEncode(jsonList));
    } catch (e, stackTrace) {
      AppLogger.e('保存会话列表失败', error: e, stackTrace: stackTrace);
    }
  }

  /// 获取所有会话
  List<EnforcementSession> getAllSessions() {
    try {
      final jsonString = _prefs.getString(_sessionsKey);
      if (jsonString == null) return [];
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => EnforcementSession.fromJson(json)).toList();
    } catch (e, stackTrace) {
      AppLogger.e('获取会话列表失败', error: e, stackTrace: stackTrace);
      return [];
    }
  }

  /// 删除会话
  void deleteSession(String sessionId) {
    try {
      final sessions = getAllSessions();
      sessions.removeWhere((s) => s.sessionId == sessionId);
      final jsonList = sessions.map((s) => s.toJson()).toList();
      _prefs.setString(_sessionsKey, jsonEncode(jsonList));
    } catch (e, stackTrace) {
      AppLogger.e('删除会话失败', error: e, stackTrace: stackTrace);
    }
  }

  /// 获取会话统计
  Map<String, dynamic>? getSessionStatistics(String sessionId) {
    final sessions = getAllSessions();
    final session = sessions.firstWhereOrNull((s) => s.sessionId == sessionId);
    if (session == null) return null;

    final duration = session.endTime != null
        ? session.endTime!.difference(session.startTime).inSeconds
        : DateTime.now().difference(session.startTime).inSeconds;

    return {
      'totalFiles': session.files.length,
      'photoCount': session.files.where((f) => f.type == FileType.photo).length,
      'videoCount': session.files.where((f) => f.type == FileType.video).length,
      'audioCount': session.files.where((f) => f.type == FileType.audio).length,
      'totalSize': session.files.fold<int>(0, (sum, f) => sum + f.fileSize),
      'duration': duration,
    };
  }

  String _generateRandomId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().microsecondsSinceEpoch;
    return List.generate(
      9,
      (index) => chars[(random + index) % chars.length],
    ).join();
  }

  int get fileCount => currentSession.value?.files.length ?? 0;

  int get sessionDuration {
    if (currentSession.value == null) return 0;
    return DateTime.now().difference(currentSession.value!.startTime).inSeconds;
  }

  String get formatSessionDuration {
    final duration = sessionDuration;
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
