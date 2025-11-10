class SendOTPRequest {
  final String mobile;

  SendOTPRequest({required this.mobile});

  factory SendOTPRequest.fromJson(Map<String, dynamic> json) {
    return SendOTPRequest(mobile: json['mobile'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'mobile': mobile};
  }
}
