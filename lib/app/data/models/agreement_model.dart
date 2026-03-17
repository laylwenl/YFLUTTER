/// 协议模型
class AgreementModel {
  final int id;
  final String agreementType;
  final String agreementTypeName;
  final String title;
  final String content;
  final String version;
  final String? appCode;
  final String? publishTime;
  final String? effectiveTime;

  AgreementModel({
    required this.id,
    required this.agreementType,
    required this.agreementTypeName,
    required this.title,
    required this.content,
    required this.version,
    this.appCode,
    this.publishTime,
    this.effectiveTime,
  });

  factory AgreementModel.fromJson(Map<String, dynamic> json) {
    return AgreementModel(
      id: json['id'] as int,
      agreementType: json['agreementType'] as String,
      agreementTypeName: json['agreementTypeName'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      version: json['version'] as String,
      appCode: json['appCode'] as String?,
      publishTime: json['publishTime'] as String?,
      effectiveTime: json['effectiveTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agreementType': agreementType,
      'agreementTypeName': agreementTypeName,
      'title': title,
      'content': content,
      'version': version,
      'appCode': appCode,
      'publishTime': publishTime,
      'effectiveTime': effectiveTime,
    };
  }
}
