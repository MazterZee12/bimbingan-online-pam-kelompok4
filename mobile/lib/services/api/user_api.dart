import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/user_model.dart';

/// F02: kelola pengguna (admin).
class UserApi {
  UserApi(this._api);
  final ApiClient _api;

  Future<List<UserModel>> list({String? role, String? q}) async {
    final res = await _api.get('/admin/users', query: {'role': role, 'q': q});
    return Json.list(res['data']).map(UserModel.fromJson).toList();
  }

  Future<UserModel> show(int id) async {
    final res = await _api.get('/admin/users/$id');
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<UserModel> create({required String name, required String email, required String role, String? phone}) async {
    final res = await _api.post('/admin/users', body: {'name': name, 'email': email, 'role': role, 'phone': phone});
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<UserModel> update(int id, {required String name, required String role, String? phone}) async {
    final res = await _api.put('/admin/users/$id', body: {'name': name, 'role': role, 'phone': phone});
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<UserModel> setActive(int id, bool active) async {
    final res = await _api.patch('/admin/users/$id/active', body: {'is_active': active});
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }
}
