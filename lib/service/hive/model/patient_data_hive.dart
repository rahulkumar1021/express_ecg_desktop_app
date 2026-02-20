import 'dart:typed_data';

import 'package:hive/hive.dart';

part 'patient_data_hive.g.dart';

@HiveType(typeId: 0)
class PatientDataHive extends HiveObject {
  PatientDataHive({
    this.salutationId,
    this.salutationName,
    this.fName,
    this.mName,
    this.lName,
    this.age,
    this.dob,
    this.genderId,
    this.genderName,
    this.address,
    this.mobileNumber,
    this.systolic,
    this.diastolic,
    this.mean,
    this.spo2,
    this.pulse,
    this.temperature,
    this.height,
    this.weight,
    this.bmi,
    this.ecgImage,
    this.hr,
    this.pr,
    this.st,
    this.rr,
    this.qt,
    this.qtc,
    this.qrs,
    this.pxis,
    this.qxis,
    this.txis,
    this.imageList,
    this.score,
    this.bmiState,
    this.bfr,
    this.bfrState,
    this.muscleRate,
    this.muscleRateState,
    this.bodyWater,
    this.bodyWaterState,
    this.boneMass,
    this.boneMassState,
    this.bmr,
    this.bmrState,
    this.visceralFatIndex,
    this.visceralFatIndexState,
    this.subcutaneousfat,
    this.subcutaneousfatState,
    this.proteinrate,
    this.proteinRateState,
    this.metabolicAge,
    this.metabolicAgeState,
    this.standardWeight,
    this.standardWeightState,
    this.weightControl,
    this.weightControlState,
    this.fatMass,
    this.fatMassState,
    this.weightWithoutFat,
    this.weightWithoutFatState,
    this.muscleMass,
    this.muscleMassState,
    this.proteinMass,
    this.proteinMassState,
    this.obesityLevel,
    this.bodyType,
    this.city,
    this.reportedPatient,
    this.dateTime,
    this.mpScopeImageTitle,
    this.mpScopeImageDescription,
    this.deviceId,
    bool? isVisible,
  }) : _isVisible = isVisible ?? true;
  bool _isVisible;

  set isVisible(bool value) {
    _isVisible = value;
  }

  @HiveField(0)
  String? salutationId;
  @HiveField(1)
  String? salutationName;
  @HiveField(2)
  String? fName;
  @HiveField(3)
  String? mName;
  @HiveField(4)
  String? lName;
  @HiveField(5)
  String? age;
  @HiveField(6)
  String? dob;
  @HiveField(7)
  String? genderId;
  @HiveField(8)
  String? genderName;
  @HiveField(9)
  String? address;
  @HiveField(10)
  String? mobileNumber;
  @HiveField(11)
  String? systolic;
  @HiveField(12)
  String? diastolic;
  @HiveField(13)
  String? mean;
  @HiveField(14)
  String? spo2;
  @HiveField(15)
  String? pulse;
  @HiveField(16)
  String? temperature;
  @HiveField(17)
  String? height;
  @HiveField(18)
  String? weight;
  @HiveField(19)
  String? bmi;
  @HiveField(20)
  Uint8List? ecgImage;
  @HiveField(21)
  String? hr;
  @HiveField(22)
  String? pr;
  @HiveField(23)
  String? st;
  @HiveField(24)
  String? rr;
  @HiveField(25)
  String? qt;
  @HiveField(26)
  String? qtc;
  @HiveField(27)
  String? qrs;
  @HiveField(28)
  String? pxis;
  @HiveField(29)
  String? qxis;
  @HiveField(30)
  String? txis;
  @HiveField(31)
  List<String>? imageList;
  @HiveField(32)
  String? score;
  @HiveField(33)
  String? bmiState;
  @HiveField(34)
  String? bfr;
  @HiveField(35)
  String? bfrState;
  @HiveField(36)
  String? muscleRate;
  @HiveField(37)
  String? muscleRateState;
  @HiveField(38)
  String? bodyWater;
  @HiveField(39)
  String? bodyWaterState;
  @HiveField(40)
  String? boneMass;
  @HiveField(41)
  String? boneMassState;
  @HiveField(42)
  String? bmr;
  @HiveField(43)
  String? bmrState;
  @HiveField(44)
  String? visceralFatIndex;
  @HiveField(45)
  String? visceralFatIndexState;
  @HiveField(46)
  String? subcutaneousfat;
  @HiveField(47)
  String? subcutaneousfatState;
  @HiveField(48)
  String? proteinrate;
  @HiveField(49)
  String? proteinRateState;
  @HiveField(50)
  String? metabolicAge;
  @HiveField(51)
  String? metabolicAgeState;
  @HiveField(52)
  String? standardWeight;
  @HiveField(53)
  String? standardWeightState;
  @HiveField(54)
  String? weightControl;
  @HiveField(55)
  String? weightControlState;
  @HiveField(56)
  String? fatMass;
  @HiveField(57)
  String? fatMassState;
  @HiveField(58)
  String? weightWithoutFat;
  @HiveField(59)
  String? weightWithoutFatState;
  @HiveField(60)
  String? muscleMass;
  @HiveField(61)
  String? muscleMassState;
  @HiveField(62)
  String? proteinMass;
  @HiveField(63)
  String? proteinMassState;
  @HiveField(64)
  String? obesityLevel;
  @HiveField(65)
  String? bodyType;
  @HiveField(66)
  String? city;
  @HiveField(67)
  bool? reportedPatient;
  @HiveField(68)
  DateTime? dateTime;
  @HiveField(69)
  String? mpScopeImageTitle;
  @HiveField(70)
  String? mpScopeImageDescription;

  @HiveField(72)
  bool get isVisible => _isVisible;

  @HiveField(73)
  String? deviceId;
}