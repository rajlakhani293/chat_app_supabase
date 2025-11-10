import '../helper/log_util.dart';
import '../model/request/send_otp_request.dart';
import '../model/response/send_otp_response.dart';
import 'api_helper.dart';

class APIRepository {
  final api = ApiHelper();

  Future<SendOTPResponse> sendLoginOTP(SendOTPRequest request) async {
    try {
      final response = await api.post(
        '/auth/v1/otp',
        data: request.toJson(),
      );

      LogUtil().log(
        "RESPONSE DATA: [${response.statusCode}] = ${response.data}",
      );
      return SendOTPResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}