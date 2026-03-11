import 'enforcement_file.dart';

/// 执法记录会话
class EnforcementSession {
  final String sessionId;
  final DateTime startTime;
  DateTime? endTime;
  final List<EnforcementFile> files;
  final String? deviceId;
  LocationInfo? location;
  SessionStatus status;

  EnforcementSession({
    required this.sessionId,
    required this.startTime,
    this.endTime,
    required this.files,
    this.deviceId,
    this.location,
    this.status = SessionStatus.active,
  });

  Map<String, dynamic> toJson() => {
        'sessionId': sessionId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'files': files.map((f) => f.toJson()).toList(),
        'deviceId': deviceId,
        'location': location?.toJson(),
        'status': status.name,
      };

  factory EnforcementSession.fromJson(Map<String, dynamic> json) =>
      EnforcementSession(
        sessionId: json['sessionId'],
        startTime: DateTime.parse(json['startTime']),
        endTime:
            json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
        files: (json['files'] as List)
            .map((f) => EnforcementFile.fromJson(f))
            .toList(),
        deviceId: json['deviceId'],
        location: json['location'] != null
            ? LocationInfo.fromJson(json['location'])
            : null,
        status: SessionStatus.values
            .firstWhere((e) => e.name == json['status']),
      );
}

/// 会话状态
enum SessionStatus {
  active,
  ended,
}

/// 文件统计信息
class FileStatistics {
  final int totalCount;
  final int photoCount;
  final int videoCount;
  final int audioCount;
  final int totalSize;
  final int uploadedCount;

  FileStatistics({
    required this.totalCount,
    required this.photoCount,
    required this.videoCount,
    required this.audioCount,
    required this.totalSize,
    required this.uploadedCount,
  });
}
