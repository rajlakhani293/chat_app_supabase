import 'package:flutter_bloc/flutter_bloc.dart';
import '../../helper/network_utils.dart';
import '../../model/request/send_otp_request.dart';
import '../../network/api_repository.dart';
import '../../network/error_callback.dart';
import '../../resource/app_strings.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final APIRepository repository;

  AuthCubit({required this.repository}) : super(AuthInitial());

  Future<void> sendLoginOTP(SendOTPRequest request) async {
    // emit(UserActionLoading());
    if (!await NetworkUtils.checkInternetConnection()) {
      emit(CommonError(AppString.no_internet));
      return;
    }

    try {
      final response = await repository.sendLoginOTP(request);
      emit(SendLoginOTPSuccess(response));
    } on ApiException catch (e) {
      emit(CommonError(e.error));
    } catch (e) {
      emit(CommonError(e.toString()));
    }
  }
}