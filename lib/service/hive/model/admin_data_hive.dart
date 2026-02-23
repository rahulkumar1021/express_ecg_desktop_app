import 'package:hive/hive.dart';

part 'admin_data_hive.g.dart';

@HiveType(typeId: 2)
class AdminDataHive extends HiveObject {
  @HiveField(0)
  String? username;

  @HiveField(1)
  String? passwordHash;

  @HiveField(2)
  DateTime? createdAt;

  @HiveField(3)
  String? supportSecretKey;

  AdminDataHive({
    this.username,
    this.passwordHash,
    this.createdAt,
    this.supportSecretKey,
  });
}
