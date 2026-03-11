/// 执法记录文件模型
class LawRecordItem {
  final dynamic id;
  final String fileName;
  final String officerName;
  final String badgeNumber;
  final String orgName;
  final String deviceId;
  final String fileCategory; // 'video' | 'image' | 'audio'
  final String uploadTime;
  final int? fileSize;
  final int? duration;

  LawRecordItem({
    required this.id,
    required this.fileName,
    required this.officerName,
    required this.badgeNumber,
    required this.orgName,
    required this.deviceId,
    required this.fileCategory,
    required this.uploadTime,
    this.fileSize,
    this.duration,
  });

  factory LawRecordItem.fromJson(Map<String, dynamic> json) {
    return LawRecordItem(
      id: json['id'],
      fileName: json['fileName'] ?? '',
      officerName: json['officerName'] ?? '',
      badgeNumber: json['badgeNumber'] ?? '',
      orgName: json['orgName'] ?? '',
      deviceId: json['deviceId'] ?? '',
      fileCategory: json['fileCategory'] ?? '',
      uploadTime: json['uploadTime'] ?? '',
      fileSize: json['fileSize'],
      duration: json['duration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'officerName': officerName,
      'badgeNumber': badgeNumber,
      'orgName': orgName,
      'deviceId': deviceId,
      'fileCategory': fileCategory,
      'uploadTime': uploadTime,
      'fileSize': fileSize,
      'duration': duration,
    };
  }
}

/// 执法记录分页响应
class LawRecordPageResponse {
  final List<LawRecordItem> list;
  final int total;

  LawRecordPageResponse({
    required this.list,
    required this.total,
  });

  factory LawRecordPageResponse.fromJson(Map<String, dynamic> json) {
    return LawRecordPageResponse(
      list: (json['list'] as List?)
              ?.map((item) => LawRecordItem.fromJson(item))
              .toList() ??
          [],
      total: json['total'] ?? 0,
    );
  }
}

/// 文件URL响应
class LawRecordUrlsResponse {
  final String previewUrl;
  final String downloadUrl;

  LawRecordUrlsResponse({
    required this.previewUrl,
    required this.downloadUrl,
  });

  factory LawRecordUrlsResponse.fromJson(Map<String, dynamic> json) {
    return LawRecordUrlsResponse(
      previewUrl: json['previewUrl'] ?? '',
      downloadUrl: json['downloadUrl'] ?? '',
    );
  }
}
