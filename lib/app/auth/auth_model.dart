class AuthModel {
  String? access;
  String? refresh;
  String? detail;

  AuthModel({
    this.access,
    this.refresh,
    this.detail,
  });

  AuthModel.fromJson(Map<String, dynamic> json) {
    access = json['access'];
    refresh = json['refresh'];
    detail = json['detail'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['access'] = access;
    data['refresh'] = refresh;
    data['detail'] = detail;
    return data;
  }
}
