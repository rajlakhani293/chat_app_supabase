import 'package:chat_app/domain/app_colors.dart';
import 'package:chat_app/domain/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher_string.dart';

class OTPVerificationPage extends StatefulWidget {
  const OTPVerificationPage({super.key});

  @override
  State<OTPVerificationPage> createState() => _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());

  bool _isVerifying = false;
  bool _isOtpWrong = false;

  final String phoneNumber = '+911111111111';

  Timer? _timer;
  static const int _timerDuration = 30;
  static const int attempts = 2;
  int _resendSeconds = _timerDuration;
  int _resendAttempts = 0;
  bool _showTroubleText = false;
  bool _troubleResendUsed = false;
  bool _isBlocked = false;
  bool _showTroubleTimer = false;
  bool _willShowTroubleAfterTimer = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var n in _focusNodes) n.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer({bool fromTrouble = false}) {
    _timer?.cancel();

    setState(() {
      _resendSeconds = _timerDuration;
      _showTroubleTimer = fromTrouble;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = _resendSeconds - 1;

      if (next >= 0) {
        // update remaining seconds
        setState(() {
          _resendSeconds = next;
        });
      }

      if (next <= 0) {
        timer.cancel();

        setState(() {
          _resendSeconds = 0;
          _showTroubleTimer = false;

          if (fromTrouble) {
            _isBlocked = true;
            _troubleResendUsed = true;
            _showTroubleText = true;
            _willShowTroubleAfterTimer = false;
          } else {
            if (_willShowTroubleAfterTimer || _resendAttempts >= attempts) {
              _showTroubleText = true;
              _willShowTroubleAfterTimer = false;
            }
          }
        });
      }
    });
  }

  bool get isButtonEnabled =>
      !_isBlocked && _controllers.every((c) => c.text.isNotEmpty);

  void _handleVerify() async {
    if (!isButtonEnabled) return;
    for (var n in _focusNodes) n.unfocus();

    setState(() => _isVerifying = true);
    await Future.delayed(const Duration(milliseconds: 500));

    String otp = _controllers.map((c) => c.text).join();

    if (otp == '1234') {
      setState(() => _isVerifying = false);
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.user_info_page,
        (Route<dynamic> route) => false,
      );
    } else {
      setState(() {
        _isVerifying = false;
        _isOtpWrong = true;
      });
    }
  }

  void _handleResend() {
    if (_isBlocked) return;
    if (_resendAttempts >= attempts) return;

    setState(() {
      _resendAttempts++;
      for (var c in _controllers) c.clear();
      _isOtpWrong = false;
    });

    if (_resendAttempts >= attempts) {
      _willShowTroubleAfterTimer = true;
    }

    _startResendTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('OTP resent successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showTroubleBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Container(
              //   width: 50,
              //   height: 5,
              //   decoration: BoxDecoration(
              //     color: Colors.grey[300],
              //     borderRadius: BorderRadius.circular(10),
              //   ),
              // ),
              // const SizedBox(height: 24),
              const Text(
                'Need Help?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose an option below',
                style: TextStyle(fontSize: 15, color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),

              // Contact Support
              _buildTroubleButton(
                icon: Icons.phone_in_talk_rounded,
                title: 'Contact Support',
                subtitle: 'Talk to our support team',
                active: true,
                color: const Color(0xFF667eea),
                onTap: () async {
                  Navigator.pop(context);
                  // const phoneNumber = '+911111111111';
                  final uri = 'tel:$phoneNumber';
                  final launched = await launchUrlString(uri);
                  if (!launched) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open dialer'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),

              // Resend OTP from Having Trouble
              _buildTroubleButton(
                icon: Icons.refresh_rounded,
                title: 'Resend OTP',
                subtitle: _troubleResendUsed
                    ? 'You’ve already requested OTP'
                    : _resendSeconds > 0
                    ? 'Resend available in $_resendSeconds s'
                    : 'Send a new verification code',
                active: !_troubleResendUsed && _resendSeconds == 0,
                color: const Color(0xFFf5576c),
                onTap: () {
                  if (_troubleResendUsed || _resendSeconds > 0) return;
                  Navigator.pop(context);

                  setState(() {
                    _troubleResendUsed = true;
                    _isOtpWrong = false;
                    for (var c in _controllers) c.clear();
                  });

                  _startResendTimer(fromTrouble: true);
                  setState(() {
                    _showTroubleText =
                        true; // keep showing trouble section always
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('OTP resent successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTroubleButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool active,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: active ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.1) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? color : Colors.grey[400]!,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? color : Colors.grey, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.black : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: active ? Colors.grey[700] : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: active ? color : Colors.grey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _handleFieldChange(int index, String value) {
    if (_isOtpWrong && value.isEmpty) {
      setState(() => _isOtpWrong = false);
    }

    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    } else if (value.length == 1 && index < 3) {
      _focusNodes[index + 1].requestFocus();
    }

    if (_controllers.every((c) => c.text.isNotEmpty)) {
      _handleVerify();
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final phone = args?['phone'] ?? '';
    final countryCode = args?['countryCode'] ?? '';
    final fullNumber = args?['fullNumber'] ?? '$countryCode $phone';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // back
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: Colors.black,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: 40),

              // Title
              Center(
                child: Column(
                  children: [
                    const Text(
                      'OTP Verification',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Enter the OTP sent to your Phone Number',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          fullNumber,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.blueAccent,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),

              // OTP Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    width: 62,
                    height: 62,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _isOtpWrong ? Colors.red : Colors.black,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(35),
                          borderSide: BorderSide(
                            color: _isOtpWrong
                                ? Colors.red
                                : Colors.grey.shade400,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(35),
                          borderSide: BorderSide(
                            color: _isOtpWrong ? Colors.red : Colors.black,
                            width: 2,
                          ),
                        ),
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) => _handleFieldChange(index, value),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Resend or Trouble section
              Center(
                child: _showTroubleText
                    ? Column(
                        children: [
                          GestureDetector(
                            onTap: _showTroubleBottomSheet,
                            behavior: HitTestBehavior.opaque,
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[700],
                                ),
                                children: [
                                  const TextSpan(text: 'Having trouble '),
                                  TextSpan(
                                    text: 'receiving OTP',
                                    style: TextStyle(
                                      color: _showTroubleTimer
                                          ? Colors.grey[400]
                                          : Colors.orange[700],
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const TextSpan(text: '?'),
                                ],
                              ),
                            ),
                          ),
                          if (_showTroubleTimer && _resendSeconds > 0) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.blue[200]!,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 18,
                                    color: Colors.blue[700],
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Resend in $_resendSeconds seconds',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_isBlocked) ...[
                            const SizedBox(height: 14),
                            Text(
                              'Too many attempts. Please try after some time.',
                              style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      )
                    : Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Didn't receive OTP? ",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey[600],
                                ),
                              ),
                              GestureDetector(
                                onTap:
                                    (_resendSeconds == 0 &&
                                        _resendAttempts < attempts)
                                    ? _handleResend
                                    : null,
                                child: Text(
                                  'Resend OTP',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        (_resendSeconds == 0 &&
                                            _resendAttempts < attempts)
                                        ? Colors.blueAccent
                                        : Colors.grey[400],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_resendSeconds > 0) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.blue[200]!,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 18,
                                    color: Colors.blue[700],
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Resend in $_resendSeconds seconds',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 30),

              // Continue Button
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  color: isButtonEnabled
                      ? AppColors.buttonlightmode
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: isButtonEnabled
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isButtonEnabled && !_isVerifying
                        ? _handleVerify
                        : null,
                    borderRadius: BorderRadius.circular(30),
                    child: Center(
                      child: _isVerifying
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Verifying...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              'Continue',
                              style: TextStyle(
                                color: isButtonEnabled
                                    ? Colors.white
                                    : Colors.grey[600],
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
