import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../data/location_data.dart';
import '../tasks_provider.dart';

class WorkerCompleteDataScreen extends StatefulWidget {
  const WorkerCompleteDataScreen({super.key});

  @override
  State<WorkerCompleteDataScreen> createState() =>
      _WorkerCompleteDataScreenState();
}

class _WorkerCompleteDataScreenState extends State<WorkerCompleteDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  String? selectedGovernorate;
  String? selectedCity;
  String? _selectedImagePath;

  @override
  Widget build(BuildContext context) {
    // استقبال البيانات الممررة من شاشة التسجيل
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final email = args?['email'] ?? '';
    final accountType = (args?['accountType'] ?? 'صاحب عمل').toString();
    final userId = (args?['userId'] ?? '').toString();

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
              _buildWhiteCard(
                email: email,
                accountType: accountType,
                userId: userId,
              ),

              const SizedBox(height: AppSpacing.lg),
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
            'إكمال بياناتك',
            style: AppTypography.headline1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          // النص الفرعي الأصغر
          Text(
            'أكمل بياناتك الشخصية للبدء',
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
  Widget _buildWhiteCard({
    required String email,
    required String accountType,
    required String userId,
  }) {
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
              _buildEmailDisplay(email),

              const SizedBox(height: AppSpacing.md),

              // إدخال صورة الملف الشخصي
              _buildProfileImageSection(),

              const SizedBox(height: AppSpacing.md),

              // حقل الاسم الكامل
              _buildFullNameField(),

              const SizedBox(height: AppSpacing.md),

              // قائمة المحافظات
              _buildGovernorateDropdown(),

              if (selectedGovernorate != null)
                const SizedBox(height: AppSpacing.md),

              // قائمة المدن (تظهر بعد اختيار المحافظة)
              if (selectedGovernorate != null) _buildCityDropdown(),

              const SizedBox(height: AppSpacing.lg),

              // زر إتمام التسجيل
              _buildCompleteButton(accountType: accountType, userId: userId),

              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailDisplay(String email) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.email_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'البريد الإلكتروني',
                  style: AppTypography.caption.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  email.isEmpty ? 'غير متوفر' : email,
                  style: AppTypography.bodyText1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImagePath = pickedFile.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء اختيار الصورة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // إدخال صورة الملف الشخصي
  Widget _buildProfileImageSection() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                  backgroundImage:
                      _selectedImagePath != null
                          ? FileImage(File(_selectedImagePath!))
                          : null,
                  child:
                      _selectedImagePath == null
                          ? Icon(
                            Icons.person,
                            size: 44,
                            color: AppColors.primary,
                          )
                          : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: _pickImage,
            child: Text(
              _selectedImagePath == null ? 'إضافة صورة' : 'تغيير الصورة',
              style: AppTypography.bodyText2.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // حقل الاسم الكامل
  Widget _buildFullNameField() {
    return TextFormField(
      controller: _fullNameController,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        hintText: 'الاسم الكامل',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(Icons.person_outline, color: AppColors.primary),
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
          return 'يرجى إدخال الاسم الكامل';
        }
        if (value.length < 3) {
          return 'الاسم يجب أن يكون 3 أحرف على الأقل';
        }
        return null;
      },
    );
  }

  // قائمة المحافظات المنسدلة
  Widget _buildGovernorateDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedGovernorate,
      isExpanded: true,
      icon: Icon(Icons.arrow_drop_down, color: AppColors.primary),
      decoration: InputDecoration(
        hintText: 'اختر المحافظة',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.primary),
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
      items:
          yemenGovernorates.map((String governorate) {
            return DropdownMenuItem<String>(
              value: governorate,
              child: Text(
                governorate,
                style: AppTypography.bodyText1,
                textAlign: TextAlign.right,
              ),
            );
          }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          selectedGovernorate = newValue;
          selectedCity = null;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار المحافظة';
        }
        return null;
      },
    );
  }

  // قائمة المدن المنسدلة
  Widget _buildCityDropdown() {
    final cities = yemenCities[selectedGovernorate] ?? const <String>[];

    return DropdownButtonFormField<String>(
      value: selectedCity,
      isExpanded: true,
      icon: Icon(Icons.arrow_drop_down, color: AppColors.primary),
      decoration: InputDecoration(
        hintText: cities.isEmpty ? 'لا توجد مدن متاحة' : 'اختر المدينة',
        hintStyle: AppTypography.bodyText2.copyWith(
          color: Colors.grey.shade400,
        ),
        prefixIcon: Icon(
          Icons.location_city_outlined,
          color: AppColors.primary,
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
      items:
          cities.map((String city) {
            return DropdownMenuItem<String>(
              value: city,
              child: Text(
                city,
                style: AppTypography.bodyText1,
                textAlign: TextAlign.right,
              ),
            );
          }).toList(),
      onChanged:
          cities.isEmpty
              ? null
              : (String? newValue) {
                setState(() {
                  selectedCity = newValue;
                });
              },
      validator: (value) {
        if (selectedGovernorate != null && (value == null || value.isEmpty)) {
          return 'يرجى اختيار المدينة';
        }
        return null;
      },
    );
  }

  // زر إتمام التسجيل
  Widget _buildCompleteButton({
    required String accountType,
    required String userId,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            // حفظ البيانات في Provider
            await _saveWorkerData(accountType: accountType, userId: userId);
            if (!mounted) return;
            // الانتقال للشاشة الرئيسية مع تفريغ ذاكرة المسارات السابقة
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: AppColors.primary.withValues(alpha: 0.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'إتمام التسجيل',
              style: AppTypography.button.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.check_circle_outline, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }

  // حفظ بيانات العامل في Provider
  Future<void> _saveWorkerData({
    required String accountType,
    required String userId,
  }) async {
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    tasksProvider.setUserData(
      fullName: _fullNameController.text,
      governorate: selectedGovernorate ?? '',
      city: selectedCity,
      accountType: accountType,
      userId: userId.isEmpty ? null : userId,
    );

    if (_selectedImagePath != null) {
      await tasksProvider.setProfileImagePath(_selectedImagePath);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
  }
}
