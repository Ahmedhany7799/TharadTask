import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:tharad_task/core/constants.dart';
import '../../data/models/user_model.dart';
import '../cubit/auth_cubit.dart';



class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isOldVisible = false;
  bool _isNewVisible = false;
  bool _isConfirmVisible = false;

  File? _picked;

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().fetchProfile();
  }

  void _fillData(UserModel user) {
    _usernameController.text = user.username;
    _emailController.text = user.email;
  }

  // 🔹 Pick image from gallery
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (pickedFile != null) {
      setState(() {
        _picked = File(pickedFile.path);
      });
    }
  }

  void _updateProfile(UserModel currentUser) {
    if (_oldPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال كلمة المرور الحالية')),
      );
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('كلمة المرور الجديدة غير متطابقة')),
      );
      return;
    }

    context.read<AuthCubit>().updateProfile(
      username: _usernameController.text,
      email: _emailController.text,
      password: _oldPasswordController.text,
      newPassword:
          _newPasswordController.text.isNotEmpty ? _newPasswordController.text : null,
      image: _picked,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 80,
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppConstants.kAccentColor, AppConstants.kPrimaryColor],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
          ),
          title: const Text(
            'الملف الشخصي',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),

        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم حفظ التغييرات بنجاح، ${state.user.username}'),
                  backgroundColor: AppConstants.kPrimaryColor,
                ),
              );
              _oldPasswordController.clear();
              _newPasswordController.clear();
              _confirmPasswordController.clear();
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.redAccent),
              );
            } else if (state is AuthLoggedOut) {
              Navigator.of(context).pushReplacementNamed('/login');
            }
          },
          builder: (context, state) {
            UserModel? currentUser;
            bool isLoading = false;

            if (state is AuthLoading) isLoading = true;
            if (state is AuthAuthenticated) {
              currentUser = state.user;
              if (_usernameController.text.isEmpty && _emailController.text.isEmpty) {
                _fillData(currentUser);
              }
            }

            if (currentUser == null) {
              return const Center(child: CircularProgressIndicator(color: AppConstants.kPrimaryColor));
            }

            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField('اسم المستخدم', _usernameController),
                      const SizedBox(height: 20),
                      _buildTextField('البريد الإلكتروني', _emailController, isEmail: true),
                      const SizedBox(height: 24),

                      const Text('الصورة الشخصية',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _pickImage,
                        child: DottedBorder(
                          options: RoundedRectDottedBorderOptions(
                            radius: const Radius.circular(12),
                            color: const Color(0xFFB8C9C2),
                            strokeWidth: 1.5,
                            dashPattern: const [12, 8],
                          ),
                          child: Container(
                            height: 100,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FBFA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _picked == null && (currentUser.image?.isEmpty ?? true)
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.camera_alt_outlined,
                                          color: Colors.teal, size: 36),
                                      SizedBox(height: 6),
                                      Text(
                                        'الملفات المسموح بها: JPG , PNG',
                                        style: TextStyle(fontSize: 13, color: Colors.grey),
                                      ),
                                      Text(
                                        'الحد الأقصى: 5MB',
                                        style: TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: _picked != null
                                        ? Image.file(_picked!,
                                            fit: BoxFit.cover, width: double.infinity)
                                        : Image.network(currentUser.image!,
                                            fit: BoxFit.cover),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildPasswordField(
                        'كلمة المرور الحالية',
                        _oldPasswordController,
                        _isOldVisible,
                        (v) => setState(() => _isOldVisible = v),
                      ),
                      _buildPasswordField(
                        'كلمة المرور الجديدة',
                        _newPasswordController,
                        _isNewVisible,
                        (v) => setState(() => _isNewVisible = v),
                      ),
                      _buildPasswordField(
                        'تأكيد كلمة المرور الجديدة',
                        _confirmPasswordController,
                        _isConfirmVisible,
                        (v) => setState(() => _isConfirmVisible = v),
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : () => _updateProfile(currentUser!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.kSaveButtonColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 3,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2),
                                )
                              : const Text(
                                  'حفظ التغييرات',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed:
                              isLoading ? null : () => context.read<AuthCubit>().logout(),
                          child: const Text(
                            'تسجيل الخروج',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.kLogoutColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
                if (isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(
                      child: CircularProgressIndicator(color: AppConstants.kPrimaryColor),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isEmail = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 8.0),
            border: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey, width: 1.0)),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppConstants.kPrimaryColor, width: 2.0)),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller,
      bool isVisible, ValueChanged<bool> toggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: !isVisible,
          decoration: InputDecoration(
            hintText: '********',
            hintStyle: TextStyle(color: Colors.grey.shade400),
            suffixIcon: InkWell(
              onTap: () => toggle(!isVisible),
              child: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: AppConstants.kPrimaryColor,
              ),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppConstants.kPrimaryColor, width: 2.0),
            ),
          ),
        ),
      ],
    );
  }
}
