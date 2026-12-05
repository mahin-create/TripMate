import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(const AuthInitialState()) {
    on<AuthCheckEvent>(_onAuthCheck);
    on<LogInEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
    on<LogOutEvent>(_onLogout);
    on<ForgotPasswordEvent>(_onPasswordReset);
  }

  void _onAuthCheck(AuthCheckEvent event, Emitter<AuthState> emit) {
    final user = _repository.currentUser;

    if (user != null) {
      emit(AuthenticatedState(user));
    } else {
      emit(const UnauthenticatedState());
    }
  }

  Future<void> _onLogin(LogInEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoadingState());

    try {
      final response = await _repository.signIn(
        email: event.email,
        password: event.password,
      );

      if (response.user != null) {
        emit(AuthenticatedState(response.user!));
      } else {
        emit(const UnauthenticatedState());
      }
    } catch (error) {
      emit(AuthErrorState(_friendlyMessage(error)));
    }
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoadingState());

    try {
      final response = await _repository.signUp(
        name: event.name,
        email: event.email,
        password: event.password,
      );

      if (response.session != null && response.user != null) {
        emit(AuthenticatedState(response.user!));
      } else {
        emit(const AuthEmailConfirmationRequiredState());
      }
    } catch (error) {
      emit(AuthErrorState(_friendlyMessage(error)));
    }
  }

  Future<void> _onLogout(LogOutEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoadingState());

    try {
      await _repository.signOut();
      emit(const UnauthenticatedState());
    } catch (error) {
      emit(AuthErrorState(_friendlyMessage(error)));
    }
  }

  Future<void> _onPasswordReset(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());

    try {
      await _repository.forgotPassword(event.email);
      emit(const AuthPasswordResetSentState());
    } catch (error) {
      emit(AuthErrorState(_friendlyMessage(error)));
    }
  }

  String _friendlyMessage(Object error) {
    final message = error.toString();

    if (message.toLowerCase().contains('invalid login credentials')) {
      return 'Incorrect email or password.';
    }

    if (message.toLowerCase().contains('user already registered')) {
      return 'An account already exists with this email.';
    }

    if (message.toLowerCase().contains('password should be')) {
      return 'Your password does not meet the requirements.';
    }

    return message.replaceFirst('Exception: ', '');
  }
}
