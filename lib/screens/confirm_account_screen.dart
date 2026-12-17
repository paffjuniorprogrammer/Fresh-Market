import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:potato_app/screens/auth_router.dart';
import 'package:potato_app/screens/login_screen.dart';
import 'package:potato_app/services/ui_service.dart';
import 'package:potato_app/utils/supabase_errors.dart';
import 'package:potato_app/utils/app_ui.dart';
import 'package:potato_app/utils/constants.dart';

class ConfirmAccountScreen extends StatefulWidget {
  final String email;
  final String? phone;
  final String title;
  final String message;
  final String instruction;
  final String buttonLabel;

  const ConfirmAccountScreen({
    super.key,
    required this.email,
    this.phone,
    this.title = 'Confirm Your Email',
    this.message =
        'Please enter the 6-digit verification code sent to your email. The code will expire in 5 minutes.',
    this.instruction =
        'Check your inbox and spam folder. Enter the code below to confirm and activate your account.',
    this.buttonLabel = 'Verify & Login',
  });

  @override
  State<ConfirmAccountScreen> createState() => _ConfirmAccountScreenState();
}

class _ConfirmAccountScreenState extends State<ConfirmAccountScreen> {
  final _otpController = TextEditingController();
  bool _isResending = false;
  bool _isVerifying = false;
  int _secondsRemaining = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() {
      _secondsRemaining = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _resendConfirmationOtp() async {
    if (_isResending || _secondsRemaining > 0) return;

    setState(() => _isResending = true);
    try {
      await Supabase.instance.client.auth.resend(
        email: widget.email,
        type: OtpType.signup,
        emailRedirectTo: AppConstants.authConfirmationRedirectUrl,
      );

      if (!mounted) return;
      PotatoNotification.show(
        context,
        message: 'A new 6-digit code has been sent to your email.',
        type: PotatoNotificationType.success,
      );
      _startTimer();
    } on AuthException catch (e) {
      if (mounted) {
        PotatoNotification.show(
          context,
          message: friendlyAuthErrorMessage(
            e,
            fallbackMessage: 'We could not resend the code. Please try again.',
          ),
          type: PotatoNotificationType.error,
        );
      }
    } catch (_) {
      if (mounted) {
        PotatoNotification.show(
          context,
          message: 'We could not resend the code. Please try again.',
          type: PotatoNotificationType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otpController.text.trim();
    if (code.length != 6) {
      PotatoNotification.show(
        context,
        message: 'Please enter a valid 6-digit code.',
        type: PotatoNotificationType.error,
      );
      return;
    }

    setState(() => _isVerifying = true);
    try {
      await Supabase.instance.client.auth.verifyOTP(
        email: widget.email,
        token: code,
        type: OtpType.signup,
      );

      if (!mounted) return;
      PotatoNotification.show(
        context,
        message: 'Account confirmed successfully! Welcome to PAFLY.',
        type: PotatoNotificationType.success,
      );

      // Successfully confirmed; navigate to bootstrapping/dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AppBootstrapScreen()),
      );
    } on AuthException catch (e) {
      if (mounted) {
        PotatoNotification.show(
          context,
          message: friendlyAuthErrorMessage(
            e,
            fallbackMessage: 'Verification failed. Please check the code and try again.',
          ),
          type: PotatoNotificationType.error,
        );
      }
    } catch (e) {
      if (mounted) {
        PotatoNotification.show(
          context,
          message: 'An unexpected error occurred: ${e.toString()}',
          type: PotatoNotificationType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = widget.phone?.trim() ?? '';
    final showPhone = phone.isNotEmpty;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF0F4FF), Color(0xFFE0E7FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.mark_email_read_rounded,
                        size: 64,
                        color: AppUi.primary,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: AppUi.dark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.message,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      _InfoTile(label: 'Email', value: widget.email),
                      if (showPhone) ...[
                        const SizedBox(height: 10),
                        _InfoTile(label: 'Phone', value: phone),
                      ],
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F4FF),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppUi.primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Text(
                          widget.instruction,
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // OTP INPUT FIELD
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 10,
                          color: AppUi.dark,
                        ),
                        decoration: InputDecoration(
                          hintText: '000000',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            letterSpacing: 10,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: AppUi.primary, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // VERIFY BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isVerifying ? null : _verifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppUi.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: _isVerifying
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : Text(
                                  widget.buttonLabel,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),
                      Text(
                        'Did not get the code?',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // TIMER / RESEND BUTTON
                      _secondsRemaining > 0
                          ? Text(
                              'Request another code in $_secondsRemaining seconds',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                          : TextButton(
                              onPressed: _isResending ? null : _resendConfirmationOtp,
                              child: _isResending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Resend verification code',
                                      style: TextStyle(
                                        color: AppUi.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Back to Login',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }
}
