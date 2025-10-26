import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:tharad_task/features/auth/presentation/screens/widgets/customtextfield.dart';
import '../cubit/auth_cubit.dart'; 

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirmPass = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  File? _picked;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _picking = false;

  Future<void> _pickImage() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked == null) return;
      final file = File(picked.path);
      if (await file.length() > 5 * 1024 * 1024) {
        _showMessage('حجم الصورة أكبر من 5 ميغابايت');
        return;
      }
      setState(() => _picked = file);
    } finally {
      setState(() => _picking = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, textDirection: TextDirection.rtl)),
    );
  }

  String _friendlyError(String raw) {
    final r = raw.toLowerCase();
    if (r.contains('422')) return 'تأكد من صحة البيانات المدخلة.';
    if (r.contains('401')) return 'بيانات الدخول غير صحيحة.';
    if (r.contains('network') || r.contains('timeout')) return 'تحقق من الاتصال بالإنترنت.';
    return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _pass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(colors: [Colors.white, Colors.green.shade50]);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(gradient: gradient),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),
                  Image.asset('assets/images.png', width: 200, fit: BoxFit.contain),
                  const SizedBox(height: 25),
                  const Text(
                    'إنشاء حساب جديد',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                  const SizedBox(height: 16),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'الصورة الشخصية',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickImage,
                    child: DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                      color: const Color(0xFFB8C9C2),
                      strokeWidth: 1.5,
                      dashPattern: const [12, 8],
                     // borderType: BorderType.RRect,
                      radius: const Radius.circular(12),
                      ),
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FBFA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _picked == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt_outlined,
                                      color: Colors.teal.shade400, size: 36),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'الملفات المسموح بها: JPG , PNG',
                                    style: TextStyle(
                                      fontFamily: 'Tajawal',
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const Text(
                                    'الحد الأقصى: 5MB',
                                    style: TextStyle(
                                      fontFamily: 'Tajawal',
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(_picked!, fit: BoxFit.cover),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Customtextfield(
                    label: 'اسم المستخدم',
                    hint: 'أدخل اسم المستخدم',
                    controller: _username,
                    icon: Icons.person_outline,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'الرجاء إدخال اسم المستخدم';
                      if (v.length < 3) return 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  Customtextfield(
                    label: 'البريد الإلكتروني',
                    hint: "Tharad@gmail.com",
                    controller: _email,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'الرجاء إدخال البريد الإلكتروني';
                      if (!v.contains('@')) return 'الرجاء إدخال بريد إلكتروني صالح';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  Customtextfield(
                    label: 'كلمة المرور',
                    hint: "أدخل كلمة المرور",
                    controller: _pass,
                    icon: Icons.lock_outline,
                    obscure: _obscure,
                    suffix: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.teal,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'الرجاء إدخال كلمة المرور';
                      if (v.length < 6) return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  Customtextfield(
                    label: 'تأكيد كلمة المرور',
                    hint: "أعد إدخال كلمة المرور",
                    controller: _confirmPass,
                    icon: Icons.lock_outline,
                    obscure: _obscureConfirm,
                    suffix: IconButton(
                      icon: Icon(
                        _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.teal,
                      ),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'الرجاء تأكيد كلمة المرور';
                      if (v != _pass.text) return 'كلمتا المرور غير متطابقتين';
                      return null;
                    },
                  ),

                  const SizedBox(height: 25),

                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is AuthRegistered) {
                        Navigator.pushNamed(context, '/otp', arguments: {'email': state.email});
                      } else if (state is AuthError) {
                        final msg = _friendlyError(state.message);
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('خطأ'),
                            content: Text(msg, textDirection: TextDirection.rtl),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('حسناً')),
                            ],
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      final loading = state is AuthLoading;
                      return Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [Color(0xFF4EBB9A), Color(0xFF124C42)]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: loading ? null : _onRegisterPressed,
                              child: loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2.5),
                                    )
                                  : const Text('إنشاء حساب جديد',
                                      style: TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('لديك حساب؟ ',
                                  style: TextStyle(fontFamily: 'Tajawal')),
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pushNamed(context, '/login'),
                                  child: const Text('تسجيل الدخول',
                                      style: TextStyle(
                                          color: Colors.teal,
                                          fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onRegisterPressed() {
    if (_formKey.currentState!.validate()) {
      try {
        context.read<AuthCubit>().registerLocal(
              username: _username.text.trim(),
              email: _email.text.trim(),
              password: _pass.text.trim(),
              image: _picked,
            );
      } catch (e) {
        _showMessage('حدث خطأ أثناء التسجيل');
      }
    }
  }

}