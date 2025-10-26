import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import '../cubit/auth_cubit.dart';

class OtpPage extends StatefulWidget {
  final String email;
  const OtpPage({super.key, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  String _code = '';
  int _seconds = 59;
  late final _timer;

  @override
  void initState() {
    super.initState();
    _timer = Stream.periodic(const Duration(seconds: 1), (i) => i).take(60).listen((_) {
      if (_seconds > 0) {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                child: Image.asset(
                  'assets/images.png',
                  width: 250,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 40),

              /// Title
              const Text(
                'رمز التحقق',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Tajawal',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),

              /// Subtitle
              const Text(
                'لاستكمال فتح حسابك أدخل رمز التحقق المرسل عبر البريد الإلكتروني',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Tajawal',
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 30),

              /// OTP Fields
              Directionality(
                textDirection: TextDirection.ltr,
                child: OtpTextField(
                  numberOfFields: 4,
                  fieldWidth: 55,
                  borderRadius: BorderRadius.circular(10),
                  borderWidth: 1.5,
                  borderColor: const Color(0xFF4EBB9A),
                  showFieldAsBox: true,
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  keyboardType: TextInputType.number,
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  onSubmit: (code) => _code = code,
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _seconds == 0 ? () {
                      setState(() => _seconds = 59);
                    } : null,
                    child: Text(
                      'لم يصلك رمز ؟ إعادة إرسال',
                      style: TextStyle(
                        color: _seconds == 0 ? const Color(0xFF4EBB9A) : Colors.grey,
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    '00:${_seconds.toString().padLeft(2, '0')} Sec',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontFamily: 'Tajawal',
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              /// Confirm Button
              BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is AuthOtpVerified) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم التحقق بنجاح')),
                    );
                    Navigator.pushReplacementNamed(context, '/login');
                  } else if (state is AuthError) {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        title: const Text('حدث خطأ'),
                        content: Text(state.message),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('حسنًا'),
                          )
                        ],
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final loading = state is AuthLoading;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF4EBB9A),
                          Color(0xFF124C42),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      onPressed: loading
                          ? null
                          : () {
                              if (_code.length != 4) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('الرجاء إدخال 4 أرقام صحيحة'),
                                  ),
                                );
                                return;
                              }
                              context
                                  .read<AuthCubit>()
                                  .verifyOtp(widget.email, _code);
                            },
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'المتابعة',
                              style: TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
