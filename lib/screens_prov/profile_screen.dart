import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../design_system.dart';
import '../data/location_data.dart';
import '../../tasks_provider.dart';

// New Imports
import '../widgets/profile/profile_image_section.dart';
import '../widgets/profile/profile_editable_fields.dart';
import '../widgets/profile/statistics_section.dart';
import '../widgets/profile/portfolio_section.dart';

class ProviderProfileScreen extends StatefulWidget {
  const ProviderProfileScreen({super.key});

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  Color get turquoiseColor => AppColors.primary;
  Color get turquoiseLight => AppColors.secondary.withValues(alpha: 0.35);

  bool _isEditing = false;

  late TextEditingController _nameController;
  late TextEditingController _professionController;
  late TextEditingController _governorateController;
  late TextEditingController _bioController;
  late TextEditingController _ageController;
  late TextEditingController _experienceController;

  List<String> _professions = [];
  List<String> _workAreas = [];

  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    final provider = context.read<TasksProvider>();
    _nameController = TextEditingController(text: provider.userFullName);
    _professionController = TextEditingController(text: provider.userProfession);
    _governorateController = TextEditingController(text: provider.userGovernorate);
    _bioController = TextEditingController(text: provider.userBio);
    _ageController = TextEditingController(
      text: provider.userAge != null ? provider.userAge.toString() : '',
    );
    _experienceController = TextEditingController(
      text: provider.yearsOfExperience != null ? provider.yearsOfExperience.toString() : '',
    );
    _selectedImagePath = provider.profileImagePath;
    _professions = List.from(provider.professions);
    _workAreas = List.from(provider.workAreas);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TasksProvider>().loadServiceCatalog();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _professionController.dispose();
    _governorateController.dispose();
    _bioController.dispose();
    _ageController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (!_isEditing) return;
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
          SnackBar(content: Text('حدث خطأ أثناء اختيار الصورة: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showWorkAreaDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('اختر نطاق العمل', style: TextStyle(color: turquoiseColor)),
          content: SizedBox(
            width: double.maxFinite,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: yemenGovernorates.length,
                  itemBuilder: (context, index) {
                    final governorate = yemenGovernorates[index];
                    final isSelected = _workAreas.contains(governorate);
                    return CheckboxListTile(
                      title: Text(governorate),
                      value: isSelected,
                      activeColor: turquoiseColor,
                      onChanged: (bool? value) {
                        setDialogState(() {
                          setState(() {
                            if (value == true) {
                              _workAreas.add(governorate);
                            } else {
                              _workAreas.remove(governorate);
                            }
                          });
                        });
                      },
                    );
                  },
                );
              }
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
            final filteredItems = items.where((item) => item.toLowerCase().contains(query.toLowerCase())).toList();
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
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (value) => setDialogState(() => query = value),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: filteredItems.isEmpty
                          ? const Center(child: Text('لا توجد نتائج'))
                          : ListView.builder(
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return ListTile(
                                  title: Text(item, textAlign: TextAlign.right),
                                  onTap: () => Navigator.pop(dialogContext, item),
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

  Future<void> _saveChanges() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final tasksProvider = context.read<TasksProvider>();
    final ageText = _ageController.text.trim();
    final expText = _experienceController.text.trim();
    
    try {
      await tasksProvider.updateUserData(
        fullName: _nameController.text.trim(),
        governorate: _governorateController.text.trim(),
        profession: _professionController.text.trim().isNotEmpty 
            ? _professionController.text.trim() 
            : (_professions.isNotEmpty ? _professions.first : ''),
        bio: _bioController.text.trim(),
        age: ageText.isNotEmpty ? int.tryParse(ageText) : null,
        yearsExp: expText.isNotEmpty ? int.tryParse(expText) : null,
        professions: List.from(_professions),
        serviceCategories: List.from(_professions),
        workAreas: _workAreas.isNotEmpty ? List.from(_workAreas) : [_governorateController.text.trim()],
      );

      if (_selectedImagePath != null) {
        await tasksProvider.setProfileImagePath(_selectedImagePath);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('تم حفظ التعديلات بنجاح'), backgroundColor: turquoiseColor),
      );

      setState(() => _isEditing = false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', '')), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: turquoiseColor,
        elevation: 0,
        title: const Text('حسابي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => setState(() => _isEditing = !_isEditing),
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.white),
                if (!_isEditing) const SizedBox(width: 4),
                if (!_isEditing) const Text('تعديل', style: TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final tasksProvider = context.watch<TasksProvider>();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ProfileImageSection(
                    tasksProvider: tasksProvider,
                    isEditing: _isEditing,
                    selectedImagePath: _selectedImagePath,
                    onPickImage: _pickImage,
                    turquoiseColor: turquoiseColor,
                    turquoiseLight: turquoiseLight,
                  ),
                  const SizedBox(height: 24),
                  ProfileEditableFields(
                    isEditing: _isEditing,
                    nameController: _nameController,
                    ageController: _ageController,
                    governorateController: _governorateController,
                    experienceController: _experienceController,
                    bioController: _bioController,
                    professionController: _professionController,
                    professions: _professions,
                    workAreas: _workAreas,
                    turquoiseColor: turquoiseColor,
                    turquoiseLight: turquoiseLight,
                    onShowWorkAreaDialog: _showWorkAreaDialog,
                    onOpenSearchableDialog: _openSearchableSelectionDialog,
                    setState: setState,
                  ),
                  const SizedBox(height: 24),
                  StatisticsSection(tasksProvider: tasksProvider, turquoiseColor: turquoiseColor),
                  const SizedBox(height: 24),
                  PortfolioSection(tasksProvider: tasksProvider, turquoiseColor: turquoiseColor),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _isEditing ? _buildSaveButton() : null,
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: turquoiseColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.save),
                SizedBox(width: 8),
                Text('حفظ التعديلات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
