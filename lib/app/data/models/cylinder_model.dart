/// 气瓶数据模型
class CylinderModel {
  final int id;
  final String? code;
  final String? propertyCode;
  final String? property;
  final String? isEvaluation;
  final String? barcode;
  final String? barStatus;
  final String? regulationName;
  final String? cylinderType;
  final String? cylinderTypeName;
  final String? stationcode;
  final String? stationName;
  final String? regulationDate;
  final String? mediumcode;
  final String? mediumName;
  final String? regulationCertificateNo;
  final String? inspection;
  final String? factorycode;
  final String? factoryName;
  final String? factorynumber;
  final String? factorydate;
  final String? servicelifeDate;
  final String? lastinspectdate;
  final String? nextinspectdate;
  final String? scrappeddate;
  final String? registercode;
  final String? nominalpressure;
  final String? cylindervolume;
  final String? designthickness;
  final String? weight;
  final String? wallThickness;
  final String? status;
  final String? proofmaterial;
  final String? ownnumber;
  final String? actualmediumname;
  final String? enterdate;
  final String? recorddate;
  final String? specification;
  final String? specificationName;
  final String? recordstatus;
  final String? lastinspectnumber;
  final String? lastregisternumber;
  final String? data01;
  final String? data02;
  final String? isnewcylinder;
  final String? auditStatus;
  final String? issuanceStatus;
  final String? auditDesc;
  final String? auditagency;
  final String? auditperson;
  final String? auditdate;
  final String? photos;
  final String? valveImage;
  final String? valveUrl;
  final String? valveId;
  final String? delayissuing;
  final String? recordflag;
  final String? sendercode;
  final String? auditChangeDesc;
  final String? memo;
  final String? purchase;
  final String? createTime;
  final String? sourceBy;
  final String? creatorDept;
  final String? creator;
  final String? regionName;
  final String? updaterDept;
  final String? updateTime;

  CylinderModel({
    required this.id,
    this.code,
    this.propertyCode,
    this.property,
    this.isEvaluation,
    this.barcode,
    this.barStatus,
    this.regulationName,
    this.cylinderType,
    this.cylinderTypeName,
    this.stationcode,
    this.stationName,
    this.regulationDate,
    this.mediumcode,
    this.mediumName,
    this.regulationCertificateNo,
    this.inspection,
    this.factorycode,
    this.factoryName,
    this.factorynumber,
    this.factorydate,
    this.servicelifeDate,
    this.lastinspectdate,
    this.nextinspectdate,
    this.scrappeddate,
    this.registercode,
    this.nominalpressure,
    this.cylindervolume,
    this.designthickness,
    this.weight,
    this.wallThickness,
    this.status,
    this.proofmaterial,
    this.ownnumber,
    this.actualmediumname,
    this.enterdate,
    this.recorddate,
    this.specification,
    this.specificationName,
    this.recordstatus,
    this.lastinspectnumber,
    this.lastregisternumber,
    this.data01,
    this.data02,
    this.isnewcylinder,
    this.auditStatus,
    this.issuanceStatus,
    this.auditDesc,
    this.auditagency,
    this.auditperson,
    this.auditdate,
    this.photos,
    this.valveImage,
    this.valveUrl,
    this.valveId,
    this.delayissuing,
    this.recordflag,
    this.sendercode,
    this.auditChangeDesc,
    this.memo,
    this.purchase,
    this.createTime,
    this.sourceBy,
    this.creatorDept,
    this.creator,
    this.regionName,
    this.updaterDept,
    this.updateTime,
  });

  factory CylinderModel.fromJson(Map<String, dynamic> json) {
    return CylinderModel(
      id: json['id'] as int,
      code: json['code'] as String?,
      propertyCode: json['propertyCode'] as String?,
      property: json['property'] as String?,
      isEvaluation: json['isEvaluation'] as String?,
      barcode: json['barcode'] as String?,
      barStatus: json['barStatus'] as String?,
      regulationName: json['regulationName'] as String?,
      cylinderType: json['cylinderType'] as String?,
      cylinderTypeName: json['cylinderTypeName'] as String?,
      stationcode: json['stationcode'] as String?,
      stationName: json['stationName'] as String?,
      regulationDate: json['regulationDate'] as String?,
      mediumcode: json['mediumcode'] as String?,
      mediumName: json['mediumName'] as String?,
      regulationCertificateNo: json['regulationCertificateNo'] as String?,
      inspection: json['inspection'] as String?,
      factorycode: json['factorycode'] as String?,
      factoryName: json['factoryName'] as String?,
      factorynumber: json['factorynumber'] as String?,
      factorydate: json['factorydate'] as String?,
      servicelifeDate: json['servicelifeDate'] as String?,
      lastinspectdate: json['lastinspectdate'] as String?,
      nextinspectdate: json['nextinspectdate'] as String?,
      scrappeddate: json['scrappeddate'] as String?,
      registercode: json['registercode'] as String?,
      nominalpressure: json['nominalpressure'] as String?,
      cylindervolume: json['cylindervolume'] as String?,
      designthickness: json['designthickness'] as String?,
      weight: json['weight'] as String?,
      wallThickness: json['wallThickness'] as String?,
      status: json['status'] as String?,
      proofmaterial: json['proofmaterial'] as String?,
      ownnumber: json['ownnumber'] as String?,
      actualmediumname: json['actualmediumname'] as String?,
      enterdate: json['enterdate'] as String?,
      recorddate: json['recorddate'] as String?,
      specification: json['specification'] as String?,
      specificationName: json['specificationName'] as String?,
      recordstatus: json['recordstatus'] as String?,
      lastinspectnumber: json['lastinspectnumber'] as String?,
      lastregisternumber: json['lastregisternumber'] as String?,
      data01: json['data01'] as String?,
      data02: json['data02'] as String?,
      isnewcylinder: json['isnewcylinder'] as String?,
      auditStatus: json['auditStatus'] as String?,
      issuanceStatus: json['issuanceStatus'] as String?,
      auditDesc: json['auditDesc'] as String?,
      auditagency: json['auditagency'] as String?,
      auditperson: json['auditperson'] as String?,
      auditdate: json['auditdate'] as String?,
      photos: json['photos'] as String?,
      valveImage: json['valveImage'] as String?,
      valveUrl: json['valveUrl'] as String?,
      valveId: json['valveId'] as String?,
      delayissuing: json['delayissuing'] as String?,
      recordflag: json['recordflag'] as String?,
      sendercode: json['sendercode'] as String?,
      auditChangeDesc: json['auditChangeDesc'] as String?,
      memo: json['memo'] as String?,
      purchase: json['purchase'] as String?,
      createTime: json['createTime'] as String?,
      sourceBy: json['sourceBy'] as String?,
      creatorDept: json['creatorDept'] as String?,
      creator: json['creator'] as String?,
      regionName: json['regionName'] as String?,
      updaterDept: json['updaterDept'] as String?,
      updateTime: json['updateTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'propertyCode': propertyCode,
      'property': property,
      'isEvaluation': isEvaluation,
      'barcode': barcode,
      'barStatus': barStatus,
      'regulationName': regulationName,
      'cylinderType': cylinderType,
      'cylinderTypeName': cylinderTypeName,
      'stationcode': stationcode,
      'stationName': stationName,
      'regulationDate': regulationDate,
      'mediumcode': mediumcode,
      'mediumName': mediumName,
      'regulationCertificateNo': regulationCertificateNo,
      'inspection': inspection,
      'factorycode': factorycode,
      'factoryName': factoryName,
      'factorynumber': factorynumber,
      'factorydate': factorydate,
      'servicelifeDate': servicelifeDate,
      'lastinspectdate': lastinspectdate,
      'nextinspectdate': nextinspectdate,
      'scrappeddate': scrappeddate,
      'registercode': registercode,
      'nominalpressure': nominalpressure,
      'cylindervolume': cylindervolume,
      'designthickness': designthickness,
      'weight': weight,
      'wallThickness': wallThickness,
      'status': status,
      'proofmaterial': proofmaterial,
      'ownnumber': ownnumber,
      'actualmediumname': actualmediumname,
      'enterdate': enterdate,
      'recorddate': recorddate,
      'specification': specification,
      'specificationName': specificationName,
      'recordstatus': recordstatus,
      'lastinspectnumber': lastinspectnumber,
      'lastregisternumber': lastregisternumber,
      'data01': data01,
      'data02': data02,
      'isnewcylinder': isnewcylinder,
      'auditStatus': auditStatus,
      'issuanceStatus': issuanceStatus,
      'auditDesc': auditDesc,
      'auditagency': auditagency,
      'auditperson': auditperson,
      'auditdate': auditdate,
      'photos': photos,
      'valveImage': valveImage,
      'valveUrl': valveUrl,
      'valveId': valveId,
      'delayissuing': delayissuing,
      'recordflag': recordflag,
      'sendercode': sendercode,
      'auditChangeDesc': auditChangeDesc,
      'memo': memo,
      'purchase': purchase,
      'createTime': createTime,
      'sourceBy': sourceBy,
      'creatorDept': creatorDept,
      'creator': creator,
      'regionName': regionName,
      'updaterDept': updaterDept,
      'updateTime': updateTime,
    };
  }
}
