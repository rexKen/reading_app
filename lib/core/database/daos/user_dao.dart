import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'user_dao.g.dart';

/// 用户 DAO：本地仅保存当前登录用户。
@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  /// 保存/更新当前用户。
  Future<void> saveUser(UsersCompanion user) =>
      into(users).insertOnConflictUpdate(user);

  /// 读取当前用户（表内约定只存一条）。
  Future<UserRow?> currentUser() => select(users).getSingleOrNull();

  /// 监听当前用户变化。
  Stream<UserRow?> watchCurrentUser() => select(users).watchSingleOrNull();

  /// 退出登录：清空本地用户。
  Future<void> clear() => delete(users).go();
}
