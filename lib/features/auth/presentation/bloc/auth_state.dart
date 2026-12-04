import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {
  const AuthInitialState();
}

class AuthLoadingState extends AuthState {
  const AuthLoadingState();
}

class AuthenticatedState extends AuthState {
  final User user;

  const AuthenticatedState(this.user);

  @override
  List<Object?> get props => [user.id];
}

class UnauthenticatedState extends AuthState {
  const UnauthenticatedState();
}

class AuthEmailConfirmationRequiredState extends AuthState {
  const AuthEmailConfirmationRequiredState();
}

class AuthPasswordResetSentState extends AuthState {
  const AuthPasswordResetSentState();
}

class AuthErrorState extends AuthState {
  final String message;

  const AuthErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
