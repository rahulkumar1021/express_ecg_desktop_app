import 'package:hive/hive.dart';

part 'user_data_hive.g.dart';

@HiveType(typeId: 1)
class UserDataHive extends HiveObject {
  @HiveField(0)
  String? email;

  @HiveField(1)
  String? password;

  @HiveField(2)
  DateTime? createdAt;

  @HiveField(3)
  String? plainPassword;

  UserDataHive({
    this.email,
    this.password,
    this.createdAt,
    this.plainPassword,
  });
}