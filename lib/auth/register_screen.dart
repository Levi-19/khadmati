import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _verificationCodeController = TextEditingController();
  bool _isSubmitting = false;

  // المتغيرات المطلوبة للتحكم بالواجهة
  bool isPasswordObscured = true;
  bool isConfirmPasswordObscured = true;
  String accountType = 'عامل'; // الخيارات: عامل، صاحب عمل
  bool isTermsAccepted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary, // خلفية باللون الأساسي
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ========== الجزء العلوي: الترويسة ==========
              _buildHeader(),

              const SizedBox(height: AppSpacing.lg),

              // ========== الجزء الأوسط: الحاوية البيضاء ==========
              _buildWhiteCard(),

              const SizedBox(height: AppSpacing.lg),

              // ========== الجزء السفلي: تذييل الشاشة ==========
              _buildFooter(),

              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  // بناء الترويسة العلوية
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          // النص الرئيسي الكبير
          Text(
            'أنشئ حسابك الآن',
            style: AppTypography.headline1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          // النص الفرعي الأصغر
          Text(
            'اختر النوع المناسب بعناية',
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

  // بناء الحاوية البيضاء الرئيسية
  Widget _buildWhiteCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32), // حواف دائرية كبيرة
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // حقل رقم الهاتف
              _buildEmailField(),

              const SizedBox(height: AppSpacing.md),

              // حقل كلمة المرور
              _buildPasswordField(),

              const SizedBox(height: AppSpacing.md),

              // حقل تأكيد كلمة المرور
              _buildConfirmPasswordField(),

              const SizedBox(height: AppSpacing.lg),

              // عنوان نوع الحساب
              _buildAccountTypeTitle(),

              const SizedBox(height: AppSpacing.md),

              // بطاقات نوع الحساب
              _buildAccountTypeSelector(),

              const SizedBox(height: AppSpacing.lg),

              // الموافقة على الشروط
              _buildTermsCheckbox(),

              const SizedBox(height: AppSpacing.lg),

              // زر التسجيل
              _buildRegisterButton(),

              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  // حقل رقم الهاتف
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      textDirection: TextDirection.rtl,
      keyboardType: TextInputType.emailAddress,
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

  // حقل كلمة المرور
  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      textDirection: TextDirection.rtl,
      obscureText: isPasswordObscured,
      decoration: InputDecoration(
        hintText: 'كلمة المرور',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(Icons.lock_outline, color: AppColors.primary),
        suffixIcon: IconButton(
          icon: Icon(
            isPasswordObscured ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade500,
          ),
          onPressed: () {
            setState(() {
              isPasswordObscured = !isPasswordObscured;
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
        if (value.length < 6) {
          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
        }
        return null;
      },
    );
  }

  // حقل تأكيد كلمة المرور
  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      textDirection: TextDirection.rtl,
      obscureText: isConfirmPasswordObscured,
      decoration: InputDecoration(
        hintText: 'تأكيد كلمة المرور',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(Icons.lock_outline, color: AppColors.primary),
        suffixIcon: IconButton(
          icon: Icon(
            isConfirmPasswordObscured ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade500,
          ),
          onPressed: () {
            setState(() {
              isConfirmPasswordObscured = !isConfirmPasswordObscured;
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
          return 'يرجى تأكيد كلمة المرور';
        }
        if (value != _passwordController.text) {
          return 'كلمتا المرور غير متطابقتين';
        }
        return null;
      },
    );
  }

  // عنوان نوع الحساب
  Widget _buildAccountTypeTitle() {
    return Row(
      children: [
        Text(
          'اختر نوع الحساب',
          style: AppTypography.bodyText1.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Icon(Icons.info_outline, size: 18, color: Colors.grey.shade500),
      ],
    );
  }

  // بطاقات نوع الحساب
  Widget _buildAccountTypeSelector() {
    return Row(
      children: [
        // بطاقة العامل (يمين)
        Expanded(
          child: _buildAccountTypeCard(
            title: 'عامل',
            icon: Icons.build_outlined,
            description:
                'تصفح الوظائف المتاحة لك وقدّم عروضك وتابع الدعوات المباشرة.',
            isSelected: accountType == 'عامل',
            onTap: () {
              setState(() {
                accountType = 'عامل';
              });
            },
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        // بطاقة صاحب العمل (يسار)
        Expanded(
          child: _buildAccountTypeCard(
            title: 'صاحب عمل',
            icon: Icons.business_center_outlined,
            description:
                'أنشئ الإعلانات وادعُ العمال المناسبين لك مباشرة وتابع طلباتهم.',
            isSelected: accountType == 'صاحب عمل',
            onTap: () {
              setState(() {
                accountType = 'صاحب عمل';
              });
            },
          ),
        ),
      ],
    );
  }

  // بطاقة نوع حساب واحدة
  Widget _buildAccountTypeCard({
    required String title,
    required IconData icon,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // الأيقونة
            Icon(
              icon,
              size: 32,
              color: isSelected ? AppColors.primary : Colors.grey.shade600,
            ),
            const SizedBox(height: AppSpacing.sm),
            // العنوان
            Text(
              title,
              style: AppTypography.bodyText1.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primary : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            // الوصف
            Text(
              description,
              style: AppTypography.caption.copyWith(
                color: Colors.grey.shade600,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            // أيقونة الصح عند التحديد
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, size: 16, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  // الموافقة على الشروط
  Widget _buildTermsCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: isTermsAccepted,
          onChanged: (value) {
            setState(() {
              isTermsAccepted = value ?? false;
            });
          },
          activeColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        Expanded(
          child: Row(
            children: [
              Text(
                'أوافق على',
                style: AppTypography.bodyText2.copyWith(color: Colors.black87),
              ),
              TextButton(
                onPressed: () {
                  // فتح شاشة الشروط والأحكام
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'الشروط والأحكام',
                      style: AppTypography.bodyText2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.open_in_new, size: 14, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // زر التسجيل
  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed:
            isTermsAccepted
                ? () async {
                  if (_formKey.currentState!.validate() && !_isSubmitting) {
                    await _requestOtpAndShowSheet();
                  }
                }
                : null, // تعطيل الزر إذا لم يتم الموافقة على الشروط
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: AppColors.primary.withValues(alpha: 0.4),
          disabledBackgroundColor: Colors.grey.shade300,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'إنشاء حساب',
              style: AppTypography.button.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.arrow_forward, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Future<void> _requestOtpAndShowSheet() async {
    setState(() {
      _isSubmitting = true;
    });
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    try {
      await tasksProvider.requestSignupOtp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });
    await _showVerificationBottomSheet();
  }

  Future<void> _showVerificationBottomSheet() async {
    _verificationCodeController.clear();

    final verifiedUserId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom:
                MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.md,
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اخل كود التحقق',
                  style: AppTypography.headline3.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _verificationCodeController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: InputDecoration(
                    hintText: '000000',
                    counterText: '',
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
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed: () async {
                        final code = _verificationCodeController.text.trim();
                        if (code.length != 6) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('يرجى إدخال كود مكون من 6 أرقام'),
                            ),
                          );
                          return;
                        }
                        final tasksProvider = Provider.of<TasksProvider>(
                          context,
                          listen: false,
                        );
                        final navigator = Navigator.of(sheetContext);
                        try {
                          final userId = await tasksProvider
                              .verifySignupOtpAndCreateProfile(
                                email: _emailController.text.trim(),
                                code: code,
                                accountType: accountType,
                              );
                          if (!mounted) return;
                          navigator.pop(userId);
                      } catch (error) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              error.toString().replaceFirst('Exception: ', ''),
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'التحقق',
                      style: AppTypography.button.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (verifiedUserId != null && mounted) {
      _navigateToCompleteSetup(verifiedUserId);
    }
  }

  Future<void> _navigateToCompleteSetup(String userId) async {
    if (userId.trim().isEmpty) return;

    if (accountType == 'عامل') {
      Navigator.pushNamed(
        context,
        '/prov_complete_profile',
        arguments: {
          'email': _emailController.text,
          'accountType': accountType,
          'userId': userId,
        },
      );
    } else {
      Navigator.pushNamed(
        context,
        '/worker_complete_data',
        arguments: {
          'email': _emailController.text,
          'accountType': accountType,
          'userId': userId,
        },
      );
    }
  }

  // تذييل الشاشة
  Widget _buildFooter() {
    return TextButton(
      onPressed: () {
        Navigator.pushReplacementNamed(context, '/login');
      },
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'لديك حساب؟',
            style: AppTypography.bodyText1.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'تسجيل الدخول',
            style: AppTypography.bodyText1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.arrow_forward, color: Colors.white, size: 20),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _verificationCodeController.dispose();
    super.dispose();
  }
}
