import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

/// A decoy (mirror) vault was created.
class AuthMirrorSuccess extends AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {}

/// The session is still saved but the vault is locked (encryption key wiped).
/// The user must unlock it again on the lock screen.
class AuthLocked extends AuthState {}

class AuthSuccessSignUp extends AuthState {
  final String username;
  final int userId;

  const AuthSuccessSignUp({required this.username, required this.userId});

  @override
  List<Object> get props => [username, userId];
}

class AuthLoggedOut extends AuthState {}

class AuthFailure extends AuthState {
  final String error;
  const AuthFailure(this.error);
  @override
  List<Object> get props => [error];
}
