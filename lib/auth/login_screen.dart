import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordObscured = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppGradients.adminEnd,
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.admin),
        child: SafeArea(
          child: LayoutBuilder(
            builder:
                (context, constraints) => SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.of(context).padding.bottom + AppSpacing.sm,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildWhiteCard(context),
                        const SizedBox(height: AppSpacing.lg),
                        _buildFooter(),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          Text(
            'مرحبا بعودتك',
            style: AppTypography.headline1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'سجل دخولك للمتابعة واستقبال الطلبات بسرعة',
            style: AppTypography.bodyText1.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _buildWhiteCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildEmailField(),
              const SizedBox(height: AppSpacing.md),
              _buildPasswordField(),
              const SizedBox(height: AppSpacing.xs),
              _buildForgotPasswordButton(context),
              const SizedBox(height: AppSpacing.lg),
              _buildLoginButton(context),
              const SizedBox(height: AppSpacing.md),
              Center(child: _buildRegisterRedirect(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        hintText: 'البريد الإلكتروني',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(Icons.email_outlined, color: AppColors.primary),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال البريد الإلكتروني';
        }
        if (!value.contains('@') || !value.contains('.')) {
          return 'البريد الإلكتروني غير صحيح';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      textDirection: TextDirection.ltr,
      obscureText: _isPasswordObscured,
      decoration: InputDecoration(
        hintText: 'كلمة المرور',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(Icons.lock_outline, color: AppColors.primary),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordObscured ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade500,
          ),
          onPressed: () {
            setState(() {
              _isPasswordObscured = !_isPasswordObscured;
            });
          },
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال كلمة المرور';
        }
        return null;
      },
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        await _handleLogin();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        shadowColor: AppColors.primary.withValues(alpha: 0.4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'تسجيل الدخول',
            style: AppTypography.button.copyWith(color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.lock, size: 20, color: Colors.white),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    final authResult = await tasksProvider.authenticateUser(
      email: email,
      password: password,
    );
    if (!mounted) return;

    if (authResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('البريد الإلكتروني أو كلمة المرور غير صحيحة'),
        ),
      );
      return;
    }

    final accountType = (authResult['accountType'] ?? '').toString();
    final nextRoute = (authResult['nextRoute'] ?? '').toString();
    final profile = Map<String, dynamic>.from(
      authResult['profile'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );

    if (accountType == 'إدارة') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('هذا الحساب إداري. استخدم تطبيق الإدارة المخصص.'),
        ),
      );
      return;
    }

    tasksProvider.setUserData(
      fullName: (profile['fullName'] ?? '').toString(),
      governorate: (profile['governorate'] ?? '').toString(),
      accountType: accountType,
      userId: (profile['id'] ?? '').toString(),
      email: (profile['email'] ?? '').toString(),
      bio: (profile['bio'] ?? '').toString(),
      profession: (profile['primaryProfession'] ?? '').toString(),
      age: profile['age'] as int?,
      yearsExp: profile['yearsOfExperience'] as int?,
      city: (profile['city'] ?? '').toString(),
      professions: List<String>.from(profile['professions'] as List? ?? []),
      serviceCategories: List<String>.from(
        profile['serviceCategories'] as List? ?? <dynamic>[],
      ),
      workAreas: List<String>.from(profile['workAreas'] as List? ?? []),
    );

    Navigator.pushReplacementNamed(
      context,
      nextRoute.isEmpty ? '/home' : nextRoute,
    );
  }

  Widget _buildForgotPasswordButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          _showForgotPasswordDialog(context);
        },
        child: Text(
          'نسيت كلمة السر؟',
          style: AppTypography.bodyText2.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('نسيت كلمة السر', style: AppTypography.headline3),
          content: Text(
            'سيتم إرسال تعليمات الاستعادة إلى بريدك الإلكتروني',
            style: AppTypography.bodyText1,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تمت اعاده الارسال')),
                );
              },
              child: Text(
                'اعاده ارسال',
                style: AppTypography.button.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRegisterRedirect(BuildContext context) {
    return TextButton(
      onPressed: () {
        Navigator.pushNamed(context, '/register');
      },
      child: Text(
        'لا تملك حساباً؟ أنشئ حساباً جديداً',
        style: AppTypography.bodyText2.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return TextButton(
      onPressed: () {
        Navigator.pushNamed(context, '/register');
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'مستخدم جديد؟',
            style: AppTypography.bodyText1.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'إنشاء حساب',
            style: AppTypography.bodyText1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
