/// 执法文件类型
enum FileType {
  photo,
  video,
  audio,
}

/// 位置信息
class LocationInfo {
  final double longitude;
  final double latitude;
  final String? address;
  final double? altitude;
  final double? speed;
  final double? direction;

  LocationInfo({
    required this.longitude,
    required this.latitude,
    this.address,
    this.altitude,
    this.speed,
    this.direction,
  });

  Map<String, dynamic> toJson() => {
        'longitude': longitude,
        'latitude': latitude,
        'address': address,
        'altitude': altitude,
        'speed': speed,
        'direction': direction,
      };

  factory LocationInfo.fromJson(Map<String, dynamic> json) => LocationInfo(
        longitude: json['longitude'] ?? 0.0,
        latitude: json['latitude'] ?? 0.0,
        address: json['address'],
        altitude: json['altitude'],
        speed: json['speed'],
        direction: json['direction'],
      );
}

/// 执法文件记录
class EnforcementFile {
  final String id;
  final FileType type;
  final String filePath;
  final String fileName;
  final int fileSize;
  final int? duration; // 时长(秒) - 仅视频/音频
  final String? thumbnail; // 缩略图路径 - 仅视频
  final DateTime createTime;
  final LocationInfo? location;
  final String? deviceId;
  final int? userId;
  bool uploaded;
  DateTime? uploadTime;
  String? uploadUrl;
  String? remoteFileId;

  EnforcementFile({
    required this.id,
    required this.type,
    required this.filePath,
    required this.fileName,
    required this.fileSize,
    this.duration,
    this.thumbnail,
    required this.createTime,
    this.location,
    this.deviceId,
    this.userId,
    this.uploaded = false,
    this.uploadTime,
    this.uploadUrl,
    this.remoteFileId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'filePath': filePath,
        'fileName': fileName,
        'fileSize': fileSize,
        'duration': duration,
        'thumbnail': thumbnail,
        'createTime': createTime.toIso8601String(),
        'location': location?.toJson(),
        'deviceId': deviceId,
        'userId': userId,
        'uploaded': uploaded,
        'uploadTime': uploadTime?.toIso8601String(),
        'uploadUrl': uploadUrl,
        'remoteFileId': remoteFileId,
      };

  factory EnforcementFile.fromJson(Map<String, dynamic> json) =>
      EnforcementFile(
        id: json['id'],
        type: FileType.values.firstWhere((e) => e.name == json['type']),
        filePath: json['filePath'],
        fileName: json['fileName'],
        fileSize: json['fileSize'],
        duration: json['duration'],
        thumbnail: json['thumbnail'],
        createTime: DateTime.parse(json['createTime']),
        location: json['location'] != null
            ? LocationInfo.fromJson(json['location'])
            : null,
        deviceId: json['deviceId'],
        userId: json['userId'],
        uploaded: json['uploaded'] ?? false,
        uploadTime: json['uploadTime'] != null
            ? DateTime.parse(json['uploadTime'])
            : null,
        uploadUrl: json['uploadUrl'],
        remoteFileId: json['remoteFileId'],
      );
}
