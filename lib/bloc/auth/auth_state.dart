import '../../model/response/send_otp_response.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class CommonError extends AuthState {
  final String error;

  CommonError(this.error);
}

class SendLoginOTPSuccess extends AuthState {
  final SendOTPResponse response;

  SendLoginOTPSuccess(this.response);
}