import 'dart:io';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tharad_task/features/auth/data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final repo = AuthRepositoryImpl(AuthRemoteDataSource());

  AuthCubit() : super(AuthInitial());

  Future<void> registerLocal({required String username, required String email, required String password, File? image}) async {
    emit(AuthLoading());
    try {
      final emailRes = await repo.register(username: username, email: email, password: password, image: image);
      emit(AuthRegistered(emailRes));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> verifyOtp(String email, String otp) async {
    emit(AuthLoading());
    try {
      final ok = await repo.verifyOtp(email, otp);
      if (ok) {
        emit(AuthOtpVerified());
      } else {
        emit(const AuthError('رمز التحقق غير صحيح'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    try {
      final profile = await repo.getProfile();
      emit(AuthAuthenticated(profile));
    } catch (e) {
  if (e is DioException) {
    final statusCode = e.response?.statusCode;
    String message;

    if (statusCode == 401 || statusCode == 422) {
      message = 'Incorrect email or password';
    } else {
      message = e.response?.data['message'] ?? 'Login failed';
    }

    emit(AuthError(message));
  } else {
    emit(AuthError('An unexpected error occurred'));
  }
}

  }

  Future<void> fetchProfile() async {
    emit(AuthLoading());
    try {
      final profile = await repo.getProfile();
      emit(AuthAuthenticated(profile));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> updateProfile({required String username, required String email, required String password, String? newPassword, File? image}) async {
    emit(AuthLoading());
    try {
      final user = await repo.updateProfile(username: username, email: email, password: password, newPassword: newPassword, image: image);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    try {
      await repo.logout();
      emit(AuthLoggedOut());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
