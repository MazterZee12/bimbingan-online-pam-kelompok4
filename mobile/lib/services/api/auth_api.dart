import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/user_model.dart';

class AuthApi {
  AuthApi(this._api);
  final ApiClient _api;

  /// F01: tukar Firebase ID Token menjadi data pengguna dan role dari backend.
  Future<UserModel> login(String idToken) async {
    final res = await _api.post('/auth/login', body: {'id_token': idToken}, auth: false);
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<UserModel> me() async {
    final res = await _api.get('/me');
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<UserModel> updateMe({String? name, String? phone}) async {
    final res = await _api.put('/me', body: {if (name != null) 'name': name, 'phone': phone});
    return UserModel.fromJson(Json.map(res['data']) ?? {});
  }
}
