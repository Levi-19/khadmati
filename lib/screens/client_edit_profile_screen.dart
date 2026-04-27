import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/location_data.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../utils/image_utils.dart';

class ClientEditProfileScreen extends StatefulWidget {
  const ClientEditProfileScreen({super.key});

  @override
  State<ClientEditProfileScreen> createState() =>
      _ClientEditProfileScreenState();
}

class _ClientEditProfileScreenState extends State<ClientEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  String? _selectedGovernorate;
  String? _selectedCity;
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);

    final currentName = tasksProvider.userFullName;
    _fullNameController.text = currentName == 'زائر' ? '' : currentName;

    final currentGovernorate = tasksProvider.userGovernorate;
    if (yemenGovernorates.contains(currentGovernorate)) {
      _selectedGovernorate = currentGovernorate;
    }

    final currentCity = tasksProvider.userCity.trim();
    final cities = yemenCities[_selectedGovernorate] ?? const <String>[];
    if (currentCity.isNotEmpty && cities.contains(currentCity)) {
      _selectedCity = currentCity;
    }

    final profilePath = tasksProvider.profileImagePath;
    if (profilePath != null && profilePath.isNotEmpty) {
      _selectedImagePath = profilePath;
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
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
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    await tasksProvider.updateUserData(
      fullName: _fullNameController.text.trim(),
      governorate: _selectedGovernorate ?? '',
      city: _selectedCity ?? '',
    );

    if (_selectedImagePath != null && _selectedImagePath!.isNotEmpty) {
      await tasksProvider.setProfileImagePath(_selectedImagePath);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ التعديلات بنجاح')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cities = yemenCities[_selectedGovernorate] ?? const <String>[];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('تعديل الملف الشخصي'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: AppColors.secondary,
                        child: ClipOval(
                          child: buildImageByPath(
                            _selectedImagePath ?? '',
                            bucket: 'avatars',
                            width: 104,
                            height: 104,
                            accentColor: AppColors.primary,
                            placeholder: Icon(Icons.person, size: 52, color: AppColors.primary),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 18,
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
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _fullNameController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: 'الاسم',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: AppColors.primary,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال الاسم';
                    }
                    if (value.trim().length < 3) {
                      return 'الاسم يجب أن يكون 3 أحرف على الأقل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _selectedGovernorate,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'المحافظة',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  items:
                      yemenGovernorates.map((governorate) {
                        return DropdownMenuItem<String>(
                          value: governorate,
                          child: Text(governorate, textAlign: TextAlign.right),
                        );
                      }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGovernorate = value;
                      _selectedCity = null;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى اختيار المحافظة';
                    }
                    return null;
                  },
                ),
                if (_selectedGovernorate != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    value: _selectedCity,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'المدينة',
                      prefixIcon: Icon(
                        Icons.location_city_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    items:
                        cities.map((city) {
                          return DropdownMenuItem<String>(
                            value: city,
                            child: Text(city, textAlign: TextAlign.right),
                          );
                        }).toList(),
                    onChanged:
                        cities.isEmpty
                            ? null
                            : (value) {
                              setState(() {
                                _selectedCity = value;
                              });
                            },
                    validator: (value) {
                      if (_selectedGovernorate != null &&
                          (value == null || value.isEmpty)) {
                        return 'يرجى اختيار المدينة';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('حفظ التعديلات'),
                    style: AppButtons.primaryButton,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
  }
}
