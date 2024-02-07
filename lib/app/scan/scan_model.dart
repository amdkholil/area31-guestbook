class Scan {
  int? nomorvisit;
  String? status;
  bool? error;
  String? detail;
  String? code;
  Data? data;

  Scan({
    this.nomorvisit,
    this.status,
    this.error,
    this.detail,
    this.data,
    this.code,
  });

  Scan.fromJson(Map<String, dynamic> json) {
    nomorvisit = json['nomorvisit'];
    status = json['status'];
    error = json['error'];
    detail = json['detail'];
    code = json['code'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['nomorvisit'] = nomorvisit;
    data['status'] = status;
    data['error'] = error;
    data['code'] = code;
    data['detail'] = detail;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? nomorvisit;
  String? typevisitor;
  bool? urgent;
  bool? validasidata;
  String? validasidataAt;
  bool? leveloneValidation;
  String? leveloneValidationAt;
  String? name;
  String? company;
  String? email;
  String? mobilephone;
  String? idcardType;
  String? idcardNo;
  String? expireddate;
  String? idcardFile;
  String? visitfordescription;
  String? status;
  String? checkinAt;
  String? checkoutAt;
  String? duration;
  String? accesscardNo;
  String? photo;
  String? photoData;
  int? createGroupBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  bool? isMulti;
  String? currentStatus;
  int? invitationId;
  int? validasidataBy;
  int? leveloneValidationBy;
  int? createdBy;

  Data(
      {this.id,
      this.nomorvisit,
      this.typevisitor,
      this.urgent,
      this.validasidata,
      this.validasidataAt,
      this.leveloneValidation,
      this.leveloneValidationAt,
      this.name,
      this.company,
      this.email,
      this.mobilephone,
      this.idcardType,
      this.idcardNo,
      this.expireddate,
      this.idcardFile,
      this.visitfordescription,
      this.status,
      this.checkinAt,
      this.checkoutAt,
      this.duration,
      this.accesscardNo,
      this.photo,
      this.photoData,
      this.createGroupBy,
      this.updatedBy,
      this.createdAt,
      this.updatedAt,
      this.isMulti,
      this.currentStatus,
      this.invitationId,
      this.validasidataBy,
      this.leveloneValidationBy,
      this.createdBy});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nomorvisit = json['nomorvisit'];
    typevisitor = json['typevisitor'];
    urgent = json['urgent'];
    validasidata = json['validasidata'];
    validasidataAt = json['validasidata_at'];
    leveloneValidation = json['levelone_validation'];
    leveloneValidationAt = json['levelone_validation_at'];
    name = json['name'];
    company = json['company'];
    email = json['email'];
    mobilephone = json['mobilephone'];
    idcardType = json['idcard_type'];
    idcardNo = json['idcard_no'];
    expireddate = json['expireddate'];
    idcardFile = json['idcard_file'];
    visitfordescription = json['visitfordescription'];
    status = json['status'];
    checkinAt = json['checkin_at'];
    checkoutAt = json['checkout_at'];
    duration = json['duration'];
    accesscardNo = json['accesscard_no'];
    photo = json['photo'];
    photoData = json['photo_data'];
    createGroupBy = json['create_group_by'];
    updatedBy = json['updated_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    isMulti = json['is_multi'];
    currentStatus = json['current_status'];
    invitationId = json['invitation_id'];
    validasidataBy = json['validasidata_by'];
    leveloneValidationBy = json['levelone_validation_by'];
    createdBy = json['created_by'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['nomorvisit'] = nomorvisit;
    data['typevisitor'] = typevisitor;
    data['urgent'] = urgent;
    data['validasidata'] = validasidata;
    data['validasidata_at'] = validasidataAt;
    data['levelone_validation'] = leveloneValidation;
    data['levelone_validation_at'] = leveloneValidationAt;
    data['name'] = name;
    data['company'] = company;
    data['email'] = email;
    data['mobilephone'] = mobilephone;
    data['idcard_type'] = idcardType;
    data['idcard_no'] = idcardNo;
    data['expireddate'] = expireddate;
    data['idcard_file'] = idcardFile;
    data['visitfordescription'] = visitfordescription;
    data['status'] = status;
    data['checkin_at'] = checkinAt;
    data['checkout_at'] = checkoutAt;
    data['duration'] = duration;
    data['accesscard_no'] = accesscardNo;
    data['photo'] = photo;
    data['photo_data'] = photoData;
    data['create_group_by'] = createGroupBy;
    data['updated_by'] = updatedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['is_multi'] = isMulti;
    data['current_status'] = currentStatus;
    data['invitation_id'] = invitationId;
    data['validasidata_by'] = validasidataBy;
    data['levelone_validation_by'] = leveloneValidationBy;
    data['created_by'] = createdBy;
    return data;
  }
}
