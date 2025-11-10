class SendOTPResponse {
  final bool? success;
  final String? message;
  final String? otp;

  SendOTPResponse({this.success, this.message, this.otp});

  factory SendOTPResponse.fromJson(Map<String, dynamic> json) {
    return SendOTPResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      otp: json['otp'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': otp};
  }
}
