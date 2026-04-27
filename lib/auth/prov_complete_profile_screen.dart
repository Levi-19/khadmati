import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../design_system.dart';
import '../data/location_data.dart';
import '../tasks_provider.dart';

class ProvCompleteProfileScreen extends StatefulWidget {
  const ProvCompleteProfileScreen({super.key});

  @override
  State<ProvCompleteProfileScreen> createState() =>
      _ProvCompleteProfileScreenState();
}

class _ProvCompleteProfileScreenState extends State<ProvCompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _yearsOfExperienceController = TextEditingController();
  final _bioController = TextEditingController();
  final _professionController = TextEditingController();

  Color get turquoiseColor => AppColors.primary;
  Color get turquoiseLight => AppColors.secondary.withValues(alpha: 0.35);

  // Image picker instance
  final ImagePicker _imagePicker = ImagePicker();

  // Selected image path
  String? _selectedImagePath;

  // Location data
  String? selectedGovernorate;
  String? selectedCity;
  List<String> selectedWorkAreas = [];

  // Professions
  List<String> professions = [];

  // Function to pick image from gallery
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء اختيار الصورة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Receive passed data
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final email = args?['email'] ?? '';
    final accountType = (args?['accountType'] ?? 'عامل').toString();
    final userId = (args?['userId'] ?? '').toString();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: turquoiseColor,
        elevation: 0,
        title: const Text(
          'إكمال الملف الشخصي',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Personal Information Section
                _buildSectionTitle('المعلومات الشخصية'),
                const SizedBox(height: 16),
                _buildProfileImageSection(),
                const SizedBox(height: 16),
                _buildFullNameField(),
                const SizedBox(height: 12),
                _buildEmailField(email),
                const SizedBox(height: 12),
                _buildAgeField(),
                const SizedBox(height: 24),

                // Location Section
                _buildSectionTitle('الموقع والمنطقة'),
                const SizedBox(height: 16),
                _buildGovernorateDropdown(),
                const SizedBox(height: 12),
                if (selectedGovernorate != null) _buildCityDropdown(),
                if (selectedGovernorate != null) const SizedBox(height: 16),
                _buildWorkAreaSection(),
                const SizedBox(height: 24),

                // Experience and Profession Section
                _buildSectionTitle('الخبرة والمهنة'),
                const SizedBox(height: 16),
                _buildProfessionSection(),
                const SizedBox(height: 16),
                _buildServicesSection(),
                const SizedBox(height: 12),
                _buildYearsOfExperienceField(),
                const SizedBox(height: 12),
                _buildBioField(),
                const SizedBox(height: 32),

                // Save Button
                _buildSaveButton(accountType: accountType, userId: userId),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Section Title
  Widget _buildSectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: turquoiseLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: turquoiseColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: turquoiseColor,
        ),
      ),
    );
  }

  // Profile Image Section
  Widget _buildProfileImageSection() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                // Profile Image or Default Icon
                CircleAvatar(
                  radius: 50,
                  backgroundColor: turquoiseLight,
                  backgroundImage:
                      _selectedImagePath != null
                          ? FileImage(File(_selectedImagePath!))
                          : null,
                  child:
                      _selectedImagePath == null
                          ? Icon(Icons.person, size: 50, color: turquoiseColor)
                          : null,
                ),
                // Camera Icon Overlay
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: turquoiseColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _pickImage,
            child: Text(
              _selectedImagePath != null ? 'تغيير الصورة' : 'إضافة صورة',
              style: TextStyle(
                color: turquoiseColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Full Name Field
  Widget _buildFullNameField() {
    return TextFormField(
      controller: _fullNameController,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: 'الاسم الكامل',
        labelStyle: TextStyle(color: turquoiseColor),
        prefixIcon: Icon(Icons.person_outline, color: turquoiseColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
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

  // Phone Field (Read Only)
  Widget _buildEmailField(String email) {
    return TextFormField(
      initialValue: email,
      readOnly: true,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: 'البريد الإلكتروني',
        labelStyle: TextStyle(color: Colors.grey.shade600),
        prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        suffixIcon: Icon(
          Icons.lock_outline,
          color: Colors.grey.shade400,
          size: 18,
        ),
      ),
    );
  }

  // Age Field
  Widget _buildAgeField() {
    return TextFormField(
      controller: _ageController,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: 'العمر',
        labelStyle: TextStyle(color: turquoiseColor),
        prefixIcon: Icon(Icons.calendar_today_outlined, color: turquoiseColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال العمر';
        }
        final age = int.tryParse(value);
        if (age == null || age < 18 || age > 70) {
          return 'العمر يجب أن يكون بين 18 و 70 سنة';
        }
        return null;
      },
    );
  }

  Future<String?> _openSearchableSelectionDialog({
    required String title,
    required List<String> items,
  }) async {
    String query = '';

    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filteredItems =
                items
                    .where(
                      (item) =>
                          item.toLowerCase().contains(query.toLowerCase()),
                    )
                    .toList();

            return AlertDialog(
              title: Text(title, style: TextStyle(color: turquoiseColor)),
              content: SizedBox(
                width: double.maxFinite,
                height: 360,
                child: Column(
                  children: [
                    TextField(
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: 'اكتب للبحث...',
                        prefixIcon: Icon(Icons.search, color: turquoiseColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          query = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child:
                          filteredItems.isEmpty
                              ? const Center(child: Text('لا توجد نتائج'))
                              : ListView.builder(
                                itemCount: filteredItems.length,
                                itemBuilder: (context, index) {
                                  final item = filteredItems[index];
                                  return ListTile(
                                    title: Text(
                                      item,
                                      textAlign: TextAlign.right,
                                    ),
                                    onTap: () {
                                      Navigator.pop(dialogContext, item);
                                    },
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('إغلاق', style: TextStyle(color: turquoiseColor)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Governorate Dropdown
  Widget _buildGovernorateDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedGovernorate,
      isExpanded: true,
      icon: Icon(Icons.arrow_drop_down, color: turquoiseColor),
      decoration: InputDecoration(
        labelText: 'المحافظة',
        labelStyle: TextStyle(color: turquoiseColor),
        prefixIcon: Icon(Icons.location_city_outlined, color: turquoiseColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        suffixIcon: IconButton(
          icon: Icon(Icons.search, color: turquoiseColor),
          tooltip: 'بحث',
          onPressed: () async {
            final selected = await _openSearchableSelectionDialog(
              title: 'ابحث عن المحافظة',
              items: yemenGovernorates,
            );
            if (selected != null) {
              setState(() {
                selectedGovernorate = selected;
                selectedCity = null;
              });
            }
          },
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items:
          yemenGovernorates.map((String governorate) {
            return DropdownMenuItem<String>(
              value: governorate,
              child: Text(governorate, textAlign: TextAlign.right),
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

  // City Dropdown (shown only after selecting governorate)
  Widget _buildCityDropdown() {
    final cities = yemenCities[selectedGovernorate] ?? [];

    return DropdownButtonFormField<String>(
      value: selectedCity,
      isExpanded: true,
      icon: Icon(Icons.arrow_drop_down, color: turquoiseColor),
      decoration: InputDecoration(
        labelText: 'المدينة',
        labelStyle: TextStyle(color: turquoiseColor),
        prefixIcon: Icon(Icons.location_on_outlined, color: turquoiseColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        suffixIcon: IconButton(
          icon: Icon(Icons.search, color: turquoiseColor),
          tooltip: 'بحث',
          onPressed:
              cities.isEmpty
                  ? null
                  : () async {
                    final selected = await _openSearchableSelectionDialog(
                      title: 'ابحث عن المدينة',
                      items: cities,
                    );
                    if (selected != null) {
                      setState(() {
                        selectedCity = selected;
                      });
                    }
                  },
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items:
          cities.map((String city) {
            return DropdownMenuItem<String>(
              value: city,
              child: Text(city, textAlign: TextAlign.right),
            );
          }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          selectedCity = newValue;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار المدينة';
        }
        return null;
      },
    );
  }

  // Work Area Section
  Widget _buildWorkAreaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'نطاق العمل',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () {
            _showWorkAreaDialog();
          },
          icon: Icon(Icons.add_location_alt_outlined, color: Colors.white),
          label: const Text('اختيار مناطق العمل'),
          style: ElevatedButton.styleFrom(
            backgroundColor: turquoiseColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        const SizedBox(height: 12),
        if (selectedWorkAreas.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: turquoiseLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: turquoiseColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المناطق المختارة: ${selectedWorkAreas.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: turquoiseColor,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      selectedWorkAreas.map((area) {
                        return Chip(
                          label: Text(area),
                          backgroundColor: Colors.white,
                          side: BorderSide(color: turquoiseColor),
                          deleteIcon: Icon(
                            Icons.close,
                            color: turquoiseColor,
                            size: 18,
                          ),
                          onDeleted: () {
                            setState(() {
                              selectedWorkAreas.remove(area);
                            });
                          },
                        );
                      }).toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Work Area Selection Dialog
  void _showWorkAreaDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'اختر نطاق العمل',
            style: TextStyle(color: turquoiseColor),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: yemenGovernorates.length,
              itemBuilder: (context, index) {
                final governorate = yemenGovernorates[index];
                final isSelected = selectedWorkAreas.contains(governorate);
                return CheckboxListTile(
                  title: Text(governorate),
                  value: isSelected,
                  activeColor: turquoiseColor,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        selectedWorkAreas.add(governorate);
                      } else {
                        selectedWorkAreas.remove(governorate);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('تم', style: TextStyle(color: turquoiseColor)),
            ),
          ],
        );
      },
    );
  }

  // Profession Section
  Widget _buildProfessionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value:
                    _professionController.text.isNotEmpty &&
                            professionOptions.contains(
                              _professionController.text,
                            )
                        ? _professionController.text
                        : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'المهنة',
                  labelStyle: TextStyle(color: turquoiseColor),
                  prefixIcon: Icon(Icons.work_outline, color: turquoiseColor),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search, color: turquoiseColor),
                    tooltip: 'بحث',
                    onPressed: () async {
                      final selected = await _openSearchableSelectionDialog(
                        title: 'ابحث عن المهنة',
                        items: professionOptions,
                      );
                      if (selected != null) {
                        setState(() {
                          _professionController.text = selected;
                        });
                      }
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: turquoiseColor, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                items:
                    professionOptions.map((profession) {
                      return DropdownMenuItem<String>(
                        value: profession,
                        child: Text(profession, textAlign: TextAlign.right),
                      );
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _professionController.text = value ?? '';
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                final selected = _professionController.text.trim();
                if (selected.isNotEmpty && !professions.contains(selected)) {
                  setState(() {
                    professions.add(selected);
                    _professionController.clear();
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: turquoiseColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
              ),
              child: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (professions.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                professions.map((profession) {
                  return Chip(
                    label: Text(
                      profession,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: turquoiseColor,
                    deleteIcon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                    onDeleted: () {
                      setState(() {
                        professions.remove(profession);
                      });
                    },
                  );
                }).toList(),
          ),
      ],
    );
  }

  // Services Section
  Widget _buildServicesSection() {
    final inferredCategories = _inferServiceCategories(professions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_outlined, color: turquoiseColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'يتم تحديد قسم الخدمة تلقائياً حسب المهن التي اخترتها.',
                  style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (inferredCategories.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                inferredCategories.map((service) {
                  return Chip(
                    label: Text(service),
                    backgroundColor: turquoiseLight,
                    side: BorderSide(color: turquoiseColor),
                  );
                }).toList(),
          )
        else
          Text(
            'اختر مهنة واحدة على الأقل ليظهر قسم الخدمة هنا.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
      ],
    );
  }

  List<String> _inferServiceCategories(List<String> selectedProfessions) {
    final categories = <String>{};
    for (final profession in selectedProfessions) {
      for (final entry in professionCategories.entries) {
        if (entry.value.contains(profession)) {
          categories.add(entry.key);
        }
      }
    }
    return categories.toList(growable: false);
  }

  // Years of Experience Field
  Widget _buildYearsOfExperienceField() {
    return TextFormField(
      controller: _yearsOfExperienceController,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: 'سنوات الخبرة',
        labelStyle: TextStyle(color: turquoiseColor),
        prefixIcon: Icon(Icons.timer_outlined, color: turquoiseColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال سنوات الخبرة';
        }
        final years = int.tryParse(value);
        if (years == null || years < 0 || years > 50) {
          return 'سنوات الخبرة يجب أن تكون بين 0 و 50';
        }
        return null;
      },
    );
  }

  // Bio Field (Multi-line)
  Widget _buildBioField() {
    return TextFormField(
      controller: _bioController,
      maxLines: 4,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: 'نبذة عنك',
        labelStyle: TextStyle(color: turquoiseColor),
        alignLabelWithHint: true,
        prefixIcon: Icon(Icons.description_outlined, color: turquoiseColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى كتابة نبذة عنك';
        }
        if (value.length < 20) {
          return 'النبذة يجب أن تكون 20 حرف على الأقل';
        }
        return null;
      },
    );
  }

  // Save Button
  Widget _buildSaveButton({
    required String accountType,
    required String userId,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            // Check if at least one profession is added
            if (professions.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('يرجى إضافة مهنة واحدة على الأقل'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }

            // Save data to Provider
            await _saveProviderData(accountType: accountType, userId: userId);
            if (!mounted) return;

            // Navigate to provider home screen
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/pending_approval',
              (route) => false,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: turquoiseColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'حفظ الملف وبدء استقبال الطلبات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.save),
          ],
        ),
      ),
    );
  }

  // Save worker data to Provider
  Future<void> _saveProviderData({
    required String accountType,
    required String userId,
  }) async {
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);

    final int? age = int.tryParse(_ageController.text);
    final int? yearsExp = int.tryParse(_yearsOfExperienceController.text);
    final String fullName = _fullNameController.text.trim();
    final String bioText = _bioController.text.trim();

    tasksProvider.setUserData(
      fullName: fullName,
      governorate: selectedGovernorate ?? '',
      accountType: accountType,
      userId: userId.isEmpty ? null : userId,
      profession: professions.isNotEmpty ? professions.first : '',
      age: age,
      yearsExp: yearsExp,
      city: selectedCity,
      professions: List.from(professions),
      serviceCategories: _inferServiceCategories(professions),
      workAreas: List.from(selectedWorkAreas),
      bio: bioText.isEmpty ? null : bioText,
    );

    // Save profile image path if selected
    if (_selectedImagePath != null) {
      await tasksProvider.setProfileImagePath(_selectedImagePath);
    }

    // Debug print
    debugPrint('Provider Data Saved:');
    debugPrint('Name: ${_fullNameController.text}');
    debugPrint('Age: ${_ageController.text}');
    debugPrint('Governorate: $selectedGovernorate');
    debugPrint('City: $selectedCity');
    debugPrint('Work Areas: $selectedWorkAreas');
    debugPrint('Professions: $professions');
    debugPrint('Service Categories: ${_inferServiceCategories(professions)}');
    debugPrint('Experience: ${_yearsOfExperienceController.text}');
    debugPrint('Bio: ${_bioController.text}');
    debugPrint('Profile Image: $_selectedImagePath');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _yearsOfExperienceController.dispose();
    _bioController.dispose();
    _professionController.dispose();
    super.dispose();
  }
}
