import '../models/user_model.dart';
import '../providers/user_provider.dart';

class UserRepository {
  final UserProvider _userProvider = UserProvider();

  Future<UserModel> getUserInfo() async {
    try {
      return await _userProvider.getUserInfo();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<UserModel>> getUserList({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      return await _userProvider.getUserList(
        page: page,
        pageSize: pageSize,
      );
    } catch (e) {
      rethrow;
    }
  }
}
