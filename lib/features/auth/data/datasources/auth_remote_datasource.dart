
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:tharad_task/core/dio_clint.dart';
import '../models/user_model.dart';



class AuthRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    File? image,
  }) async {
    final form = FormData.fromMap({
      'username': username,
      'email': email,
      'password': password,
      'password_confirmation': password,
      if (image != null)
        'image': await MultipartFile.fromFile(
          image.path,
          filename: image.path.split('/').last,
        ),
    });

    final res = await _dio.post('auth/register', data: form);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final form = FormData.fromMap({'email': email, 'password': password});
    final res = await _dio.post('auth/login', data: form);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final res = await _dio.get('otp', queryParameters: {'email': email, 'otp': otp});
    return res.data as Map<String, dynamic>;
  }

  Future<UserModel> getProfile() async {
    final res = await _dio.get('profile-details');
    return UserModel.fromJson(Map<String, dynamic>.from(res.data['data']));
  }

  Future<UserModel> updateProfile({
    required String username,
    required String email,
    required String password,
    String? newPassword,
    File? image,
  }) async {
    final form = FormData.fromMap({
      'username': username,
      'email': email,
      'password': password,
      if (newPassword != null && newPassword.isNotEmpty) ...{
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      },
      '_method': 'PUT',
      if (image != null)
        'image': await MultipartFile.fromFile(
          image.path,
          filename: image.path.split('/').last,
        ),
    });

    final res = await _dio.post('Update-Profile', data: form);
    return UserModel.fromJson(Map<String, dynamic>.from(res.data['data']));
  }

  Future<void> logout() async {
    await _dio.delete('auth/logout');
  }
}
