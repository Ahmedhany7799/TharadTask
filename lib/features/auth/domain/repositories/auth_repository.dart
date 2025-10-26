import '../../data/models/user_model.dart';
import 'dart:io';

abstract class AuthRepository {
  Future<String> login(String email, String password);
  Future<String> register(String username, String email, String password);
  Future<bool> verifyOtp(String email, String otp);
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile({required String username, required String email, required String password, String? newPassword, File? image});
  Future<void> logout();
}
