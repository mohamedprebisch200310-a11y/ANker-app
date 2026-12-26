import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;
  UserRole _selectedRole = UserRole.customer;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      AppComponents.showMessage(context, 'الرجاء تعبئة جميع الحقول المطلوبة', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newUser = UserModel(
        name: name,
        email: email,
        password: password,
        role: _selectedRole,
      );

      await DatabaseHelper.instance.registerUser(newUser);

      if (!mounted) return;
      AppComponents.showMessage(context, 'تم إنشاء الحساب بنجاح، يمكنك تسجيل الدخول الآن');
      Navigator.pop(context);
    } on DatabaseException {
      if (!mounted) return;
      AppComponents.showMessage(context, 'هذا البريد الإلكتروني مسجل مسبقاً', isError: true);
    } catch (_) {
      if (!mounted) return;
      AppComponents.showMessage(context, 'حدث خطأ أثناء إنشاء الحساب', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'أهلاً بك في أنكر',
                    style: TextStyle(fontSize: 28, height: 1.3, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'أنشئ حسابك وحدد نوع الصلاحية',
                    style: TextStyle(color: AppTheme.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _nameController,
                    hint: 'الاسم الكامل',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _emailController,
                    hint: 'البريد الإلكتروني',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _passwordController,
                    hint: 'كلمة المرور',
                    icon: Icons.lock_outline,
                    obscureText: _hidePassword,
                    suffixIcon: IconButton(
                      tooltip: _hidePassword ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                      icon: Icon(
                        _hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 21,
                      ),
                      onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppDropdown<UserRole>(
                    value: _selectedRole,
                    options: {for (final role in UserRole.values) role: role.labelAr},
                    onChanged: (value) => setState(() => _selectedRole = value),
                  ),
                  const SizedBox(height: 26),
                  FilledButton(
                    onPressed: _isLoading ? null : _submitRegister,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4),
                          )
                        : const Text('إنشاء الحساب'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
