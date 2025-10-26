part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthRegistered extends AuthState {
  final String email;
  const AuthRegistered(this.email);
  @override List<Object?> get props => [email];
}
class AuthOtpVerified extends AuthState {}
class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
  @override List<Object?> get props => [user];
}
class AuthLoggedOut extends AuthState {}
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override List<Object?> get props => [message];
}
class AuthSuccessMessage extends AuthState {
  final String message;
  const AuthSuccessMessage(this.message);

  @override
  List<Object?> get props => [message];
}