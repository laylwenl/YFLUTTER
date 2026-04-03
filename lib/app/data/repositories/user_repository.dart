import 'package:injectable/injectable.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../../core/network/result.dart';

@lazySingleton
class UserRepository {
  final UserProvider _userProvider;

  UserRepository(this._userProvider);

  Future<Result<UserModel>> getUserInfo() async {
    return _userProvider.getUserInfo();
  }

  Future<Result<List<UserModel>>> getUserList({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _userProvider.getUserList(
      page: page,
      pageSize: pageSize,
    );
  }
}
