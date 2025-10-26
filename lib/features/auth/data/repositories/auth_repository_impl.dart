import 'dart:io';
import 'package:tharad_task/core/local_storage.dart';
import 'package:tharad_task/features/auth/data/datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl {
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl(this.remote);

  Future<String> register({
    required String username,
    required String email,
    required String password,
    File? image,
  }) async {
    final r = await remote.register(
      username: username,
      email: email,
      password: password,
      image: image,
    );
    if (r['status'] == 'success') return r['data']?['email'] ?? email;
    throw Exception(r['message'] ?? 'فشل التسجيل');
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final r = await remote.login(email, password);
    if (r['status'] == 'success') {
      final token = r['data']?['token']?.toString();
      if (token != null) {
        await LocalStorage.saveToken(token);
        return token;
      } else {
        throw Exception('Token مفقود');
      }
    }
    throw Exception(r['message'] ?? 'فشل تسجيل الدخول');
  }

  Future<bool> verifyOtp(String email, String otp) async {
    final r = await remote.verifyOtp(email, otp);
    return r['status'] == 'success';
  }

  Future<UserModel> getProfile() async {
    return await remote.getProfile();
  }

  Future<UserModel> updateProfile({
    required String username,
    required String email,
    required String password,
    String? newPassword,
    File? image,
  }) async {
    final user = await remote.updateProfile(
      username: username,
      email: email,
      password: password,
      newPassword: newPassword,
      image: image,
    );
    return user;
  }

  Future<void> logout() async {
    await remote.logout();
    await LocalStorage.clear();
  }
}
