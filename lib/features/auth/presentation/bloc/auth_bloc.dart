import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class SendOTPEvent extends AuthEvent {
  final String phoneNumber;

  const SendOTPEvent({required this.phoneNumber});

  @override
  List<Object> get props => [phoneNumber];
}

class VerifyOTPEvent extends AuthEvent {
  final String phoneNumber;
  final String otp;

  const VerifyOTPEvent({required this.phoneNumber, required this.otp});

  @override
  List<Object> get props => [phoneNumber, otp];
}

class LoginWithPasswordEvent extends AuthEvent {
  final String phoneNumber;
  final String password;

  const LoginWithPasswordEvent({
    required this.phoneNumber,
    required this.password,
  });

  @override
  List<Object> get props => [phoneNumber, password];
}

class RegisterShopEvent extends AuthEvent {
  final String phoneNumber;
  final String name;
  final String email;
  final String businessName;
  final String password;

  const RegisterShopEvent({
    required this.phoneNumber,
    required this.name,
    required this.email,
    required this.businessName,
    required this.password,
  });

  @override
  List<Object> get props => [phoneNumber, name, email, businessName, password];
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class OTPSentState extends AuthState {
  final String phoneNumber;

  const OTPSentState({required this.phoneNumber});

  @override
  List<Object> get props => [phoneNumber];
}

class OTPVerifiedState extends AuthState {
  final bool isNewUser;

  const OTPVerifiedState({required this.isNewUser});

  @override
  List<Object> get props => [isNewUser];
}

class ShopRegisteredState extends AuthState {
  const ShopRegisteredState();
}

class AuthenticatedState extends AuthState {
  final Map<String, dynamic> user;

  const AuthenticatedState({required this.user});

  @override
  List<Object> get props => [user];
}

class UnauthenticatedState extends AuthState {
  const UnauthenticatedState();
}

class AuthErrorState extends AuthState {
  final String message;

  const AuthErrorState({required this.message});

  @override
  List<Object> get props => [message];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage;

  AuthBloc({
    required SecureStorage secureStorage,
    required DioClient dioClient,
  })  : _secureStorage = secureStorage,
        _authRepository = AuthRepository(dioClient: dioClient),
        super(AuthInitial()) {
    on<SendOTPEvent>(_onSendOTP);
    on<VerifyOTPEvent>(_onVerifyOTP);
    on<LoginWithPasswordEvent>(_onLoginWithPassword);
    on<RegisterShopEvent>(_onRegisterShop);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LogoutEvent>(_onLogout);
  }

  Future<void> _onSendOTP(SendOTPEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.sendOTP(event.phoneNumber);
      emit(OTPSentState(phoneNumber: event.phoneNumber));
    } catch (e) {
      String errorMessage = 'Failed to send OTP: ${e.toString()}';
      if (e.toString().contains('Connection refused') || 
          e.toString().contains('Failed to connect')) {
        errorMessage = 'Cannot connect to server. Is backend running on localhost:8080?';
      }
      emit(AuthErrorState(message: errorMessage));
    }
  }

  Future<void> _onVerifyOTP(
      VerifyOTPEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.verifyOTP(
        event.phoneNumber,
        event.otp,
      );

      final token = response['accessToken'];
      if (token != null) {
        await _secureStorage.saveToken(token);
      }

      // Backend currently returns accessToken + userId. We'll treat
      // OTP-verified users as existing users for now and navigate to home.
      emit(const OTPVerifiedState(isNewUser: false));
    } catch (e) {
      String errorMessage = 'Failed to verify OTP: ${e.toString()}';
      if (e.toString().contains('401') || e.toString().contains('Invalid OTP')) {
        errorMessage = 'Invalid OTP. Please try again.';
      } else if (e.toString().contains('Connection refused')) {
        errorMessage = 'Cannot connect to server. Is backend running on localhost:8080?';
      }
      emit(AuthErrorState(message: errorMessage));
    }
  }

  Future<void> _onLoginWithPassword(
      LoginWithPasswordEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final loginResponse = await _authRepository.loginWithPassword(
        phoneNumber: event.phoneNumber,
        password: event.password,
      );

      final token = loginResponse['accessToken'];
      if (token != null) {
        await _secureStorage.saveToken(token);
      }

      final user = await _authRepository.getCurrentUser();
      await _secureStorage.saveUser(user);

      emit(AuthenticatedState(user: user));
    } catch (e) {
      String errorMessage = 'Login failed: ${e.toString()}';
      if (e.toString().contains('404') || e.toString().contains('User not found')) {
        errorMessage = 'User not found. Please register first';
      } else if (e.toString().contains('401') || e.toString().contains('Invalid credentials')) {
        errorMessage = 'Invalid phone number or password';
      } else if (e.toString().contains('Connection refused') || 
                 e.toString().contains('Failed to connect')) {
        errorMessage = 'Cannot connect to server. Is backend running on localhost:8080?';
      }
      emit(AuthErrorState(message: errorMessage));
    }
  }

  Future<void> _onRegisterShop(
      RegisterShopEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.registerShop(
        phoneNumber: event.phoneNumber,
        name: event.name,
        email: event.email,
        businessName: event.businessName,
        password: event.password,
      );

      final userId = response['id'];
      if (userId != null) {
        try {
          final loginResponse = await _authRepository.loginWithPassword(
            phoneNumber: event.phoneNumber,
            password: event.password,
          );

          final token = loginResponse['accessToken'];
          if (token != null) {
            await _secureStorage.saveToken(token);
          }

          final user = await _authRepository.getCurrentUser();
          await _secureStorage.saveUser(user);
          emit(ShopRegisteredState());
          emit(AuthenticatedState(user: user));
        } catch (loginError) {
          // Registration succeeded but auto-login failed - still a success
          emit(ShopRegisteredState());
          emit(const AuthenticatedState(user: {}));
        }
      } else {
        emit(const AuthErrorState(message: 'Registration failed: Invalid response'));
      }
    } catch (e) {
      String errorMessage = 'Failed to register shop: ${e.toString()}';
      if (e.toString().contains('409') || e.toString().contains('User exists')) {
        errorMessage = 'User already exists with this phone number';
      } else if (e.toString().contains('400')) {
        errorMessage = 'Invalid registration data - check all fields';
      } else if (e.toString().contains('Connection refused') || 
                 e.toString().contains('Failed to connect')) {
        errorMessage = 'Cannot connect to server. Is backend running on localhost:8080?';
      }
      emit(AuthErrorState(message: errorMessage));
    }
  }

  Future<void> _onCheckAuthStatus(
      CheckAuthStatusEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await _secureStorage.getToken();
      if (token != null) {
        final user = await _secureStorage.getUser();
        if (user != null) {
          emit(AuthenticatedState(user: user));
        } else {
          emit(UnauthenticatedState());
        }
      } else {
        emit(UnauthenticatedState());
      }
    } catch (e) {
      emit(UnauthenticatedState());
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      await _secureStorage.clearAll();
      emit(UnauthenticatedState());
    } catch (e) {
      emit(UnauthenticatedState());
    }
  }
}
