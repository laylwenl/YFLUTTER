import 'dart:io';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../data/models/enforcement_file.dart';
import '../data/models/enforcement_session.dart';
import '../core/utils/app_logger.dart';

/// 文件存储服务
class FileStorageService extends GetxService {
  static const String _filesKey = 'enforcement_files';
  static const String _sessionsKey = 'enforcement_sessions';
  static const String _currentSessionKey = 'current_session';

  late SharedPreferences _prefs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _prefs = await SharedPreferences.getInstance();
    await _initDirectories();
  }

  /// 初始化目录
  Future<void> _initDirectories() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final enforcementDir = Directory('${directory.path}/enforcement');
      
      if (!await enforcementDir.exists()) {
        await enforcementDir.create(recursive: true);
      }

      // 创建子目录
      await Directory('${enforcementDir.path}/photos').create();
      await Directory('${enforcementDir.path}/videos').create();
      await Directory('${enforcementDir.path}/audios').create();

    } catch (e, stackTrace) {
      AppLogger.e('目录初始化失败: $e', error: e, stackTrace: stackTrace);
    }
  }

  /// 保存文件
  Future<String> saveFile(String tempPath, String fileName, FileType type) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      String subDir;
      
      switch (type) {
        case FileType.photo:
          subDir = 'photos';
          break;
        case FileType.video:
          subDir = 'videos';
          break;
        case FileType.audio:
          subDir = 'audios';
          break;
      }

      final targetPath = '${directory.path}/enforcement/$subDir/$fileName';
      final file = File(tempPath);
      
      if (await file.exists()) {
        await file.copy(targetPath);
        return targetPath;
      } else {
        throw Exception('临时文件不存在');
      }
    } catch (e, stackTrace) {
      AppLogger.e('保存文件失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// 删除文件
  Future<void> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e, stackTrace) {
      AppLogger.e('删除文件失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// 获取文件大小
  Future<int> getFileSize(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e, stackTrace) {
      AppLogger.e('获取文件大小失败: $e', error: e, stackTrace: stackTrace);
      return 0;
    }
  }

  /// 保存执法文件记录
  Future<void> saveEnforcementFile(EnforcementFile file) async {
    try {
      final files = getAllFiles();
      
      // 检查文件是否已存在
      final existingIndex = files.indexWhere((f) => f.id == file.id);
      
      if (existingIndex >= 0) {
        // 文件已存在，更新它
        files[existingIndex] = file;
      } else {
        // 文件不存在，添加新文件到列表开头
        files.insert(0, file);
      }
      
      final jsonList = files.map((f) => f.toJson()).toList();
      await _prefs.setString(_filesKey, jsonEncode(jsonList));
      
    } catch (e, stackTrace) {
      AppLogger.e('保存文件记录失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// 获取所有文件记录
  List<EnforcementFile> getAllFiles() {
    try {
      final jsonString = _prefs.getString(_filesKey);
      if (jsonString == null) return [];
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => EnforcementFile.fromJson(json)).toList();
    } catch (e, stackTrace) {
      AppLogger.e('获取文件记录失败: $e', error: e, stackTrace: stackTrace);
      return [];
    }
  }

  /// 删除文件记录
  Future<void> deleteEnforcementFile(String fileId) async {
    try {
      final files = getAllFiles();
      final file = files.firstWhere((f) => f.id == fileId);
      
      // 删除物理文件
      await deleteFile(file.filePath);
      
      // 删除记录
      files.removeWhere((f) => f.id == fileId);
      final jsonList = files.map((f) => f.toJson()).toList();
      await _prefs.setString(_filesKey, jsonEncode(jsonList));
      
    } catch (e, stackTrace) {
      AppLogger.e('删除文件记录失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// 保存会话
  Future<void> saveSession(EnforcementSession session) async {
    try {
      final sessions = getAllSessions();
      final index = sessions.indexWhere((s) => s.sessionId == session.sessionId);
      
      if (index >= 0) {
        sessions[index] = session;
      } else {
        sessions.insert(0, session);
      }
      
      final jsonList = sessions.map((s) => s.toJson()).toList();
      await _prefs.setString(_sessionsKey, jsonEncode(jsonList));
      
    } catch (e, stackTrace) {
      AppLogger.e('保存会话失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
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
      AppLogger.e('获取会话失败: $e', error: e, stackTrace: stackTrace);
      return [];
    }
  }

  /// 保存当前会话
  Future<void> saveCurrentSession(EnforcementSession? session) async {
    try {
      if (session == null) {
        await _prefs.remove(_currentSessionKey);
      } else {
        await _prefs.setString(_currentSessionKey, jsonEncode(session.toJson()));
      }
    } catch (e, stackTrace) {
      AppLogger.e('保存当前会话失败: $e', error: e, stackTrace: stackTrace);
    }
  }

  /// 获取当前会话
  EnforcementSession? getCurrentSession() {
    try {
      final jsonString = _prefs.getString(_currentSessionKey);
      if (jsonString == null) return null;
      
      return EnforcementSession.fromJson(jsonDecode(jsonString));
    } catch (e, stackTrace) {
      AppLogger.e('获取当前会话失败: $e', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  /// 获取文件统计
  FileStatistics getStatistics() {
    final files = getAllFiles();
    
    return FileStatistics(
      totalCount: files.length,
      photoCount: files.where((f) => f.type == FileType.photo).length,
      videoCount: files.where((f) => f.type == FileType.video).length,
      audioCount: files.where((f) => f.type == FileType.audio).length,
      totalSize: files.fold(0, (sum, f) => sum + f.fileSize),
      uploadedCount: files.where((f) => f.uploaded).length,
    );
  }

  /// 获取临时文件路径
  Future<String> getTempFilePath(String fileName) async {
    try {
      final tempDir = await getTemporaryDirectory();
      return '${tempDir.path}/$fileName';
    } catch (e, stackTrace) {
      AppLogger.e('获取临时文件路径失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }
}
