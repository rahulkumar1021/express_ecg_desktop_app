import 'dart:convert';
MeasurementsModel measurementModelFromJson(String str) => MeasurementsModel.fromJson(json.decode(str));
String measurementModelToJson(MeasurementsModel data) => json.encode(data.toJson());
class MeasurementsModel {
  MeasurementsModel({
      this.name,
      this.value,
      this.uom,});

  MeasurementsModel.fromJson(dynamic json) {
    name = json['name'];
    value = json['value'];
    uom = json['uom'];
  }
  String? name;
  String? value;
  String? uom;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['name'] = name;
    map['value'] = value;
    map['uom'] = uom;
    return map;
  }

}