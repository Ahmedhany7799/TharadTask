import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tharad_task/core/constants.dart';
import 'package:tharad_task/features/auth/presentation/screens/widgets/customtextfield.dart';
import '../cubit/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _obscure = true;
  bool _rememberMe = false;
  String? _errorMessage; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Center(
                child: Image.asset(
                  'assets/images.png',
                  width: 250,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 100),
              const Text(
                'تسجيل الدخول',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Tajawal',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),

              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Customtextfield(
                      controller: _email,
                      label: 'البريد الإلكتروني',
                      hint: 'Tharad@gmail.com',
                     

                      icon: Icons.email_outlined,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
                    ),
                    const SizedBox(height: 14),

                    
                    const SizedBox(height: 14),

                    Customtextfield(
                      controller: _pass,
                      
                      label: 'كلمة المرور',
                      hint: 'أدخل كلمة المرور',
                      icon: Icons.lock_outline,
                      obscure: _obscure, 
                       suffix: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.teal,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),                
                      validator: (v) => v == null || v.length < 6
                          ? 'يجب أن تكون 6 أحرف على الأقل'
                          : null,
                    ),

                    const SizedBox(height: 10),
Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              activeColor: Colors.teal,
                              onChanged: (val) =>
                                  setState(() => _rememberMe = val ?? false),
                            ),
                            const Text(
                              'تذكرني',
                              style: TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          child: const Text(
                            'هل نسيت كلمة المرور؟',
                            style: TextStyle(
                              color: Colors.teal,
                              fontSize: 13,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                        
                      ],
                    ),

                    const SizedBox(height: 10),

                    if (_errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.redAccent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    BlocConsumer<AuthCubit, AuthState>(
                      listener: (context, state) {
                        if (state is AuthAuthenticated) {
                          setState(() => _errorMessage = null);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم تسجيل الدخول بنجاح'),
                              backgroundColor: AppConstants.kPrimaryColor,
                            ),
                          );
                          Navigator.pushReplacementNamed(context, '/profile');
                        } else if (state is AuthError) {
                          setState(() {
                            _errorMessage = state.message.isNotEmpty
                                ? state.message
                                : 'Incorrect email or password';
                          });
                        }
                      },
                      builder: (context, state) {
                        final loading = state is AuthLoading;
                        return Column(
                          children: [
                            Container(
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
                                        if (!_form.currentState!.validate()) {
                                          return;
                                        }
                                        setState(() => _errorMessage = null);
                                        context.read<AuthCubit>().login(
                                              _email.text.trim(),
                                              _pass.text.trim(),
                                            );
                                      },
                                child: loading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white)
                                    : const Text(
                                        'تسجيل الدخول',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Tajawal',
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('ليس لديك حساب؟',
                                    style: TextStyle(fontFamily: 'Tajawal')),
                                TextButton(
                                  onPressed: () => Navigator.pushNamed(
                                      context, '/register'),
                                  child: const Text(
                                    'إنشاء حساب جديد',
                                    style: TextStyle(
                                      color: Colors.teal,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
