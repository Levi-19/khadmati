import 'package:flutter/material.dart';
import '../../data/location_data.dart';
import '../../tasks_provider.dart';
import 'package:provider/provider.dart';

class ProfileEditableFields extends StatelessWidget {
  final bool isEditing;
  final TextEditingController nameController;
  final TextEditingController ageController;
  final TextEditingController governorateController;
  final TextEditingController experienceController;
  final TextEditingController bioController;
  final TextEditingController professionController;
  final List<String> professions;
  final List<String> workAreas;
  final Color turquoiseColor;
  final Color turquoiseLight;
  final VoidCallback onShowWorkAreaDialog;
  final Future<String?> Function({required String title, required List<String> items}) onOpenSearchableDialog;
  final Function(VoidCallback) setState;

  const ProfileEditableFields({
    super.key,
    required this.isEditing,
    required this.nameController,
    required this.ageController,
    required this.governorateController,
    required this.experienceController,
    required this.bioController,
    required this.professionController,
    required this.professions,
    required this.workAreas,
    required this.turquoiseColor,
    required this.turquoiseLight,
    required this.onShowWorkAreaDialog,
    required this.onOpenSearchableDialog,
    required this.setState,
  });

  @override
  Widget build(BuildContext context) {
    final tasksProvider = context.watch<TasksProvider>();
    final serviceOptions = tasksProvider.availableServiceNames;
    final inferredCategories = tasksProvider.categoriesForServiceNames(professions);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isEditing ? Border.all(color: turquoiseColor.withValues(alpha: 0.3), width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المعلومات الشخصية',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: nameController,
            label: 'الاسم الكامل',
            icon: Icons.person_outline,
            enabled: isEditing,
            validator: (value) {
              if (!isEditing) return null;
              if (value == null || value.trim().isEmpty) return 'يرجى إدخال الاسم الكامل';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildReadOnlyField(
            label: 'البريد الإلكتروني',
            value: tasksProvider.userEmail.isNotEmpty ? tasksProvider.userEmail : 'worker@example.com',
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: ageController,
            label: 'العمر',
            icon: Icons.calendar_today_outlined,
            enabled: isEditing,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (!isEditing) return null;
              if (value == null || value.trim().isEmpty) return 'يرجى إدخال العمر';
              final parsed = int.tryParse(value);
              if (parsed == null || parsed < 18 || parsed > 70) return 'العمر يجب أن يكون بين 18 و 70 سنة';
              return null;
            },
          ),
          const SizedBox(height: 16),
          if (isEditing)
            _buildDropdownField(
              context: context,
              value: governorateController.text.isNotEmpty ? governorateController.text : null,
              label: 'المحافظة',
              icon: Icons.location_city_outlined,
              items: yemenGovernorates,
              onChanged: (value) {
                setState(() {
                  governorateController.text = value ?? '';
                });
              },
              searchTitle: 'ابحث عن المحافظة',
              validator: (value) {
                if (!isEditing) return null;
                if (value == null || value.isEmpty) return 'يرجى اختيار المحافظة';
                return null;
              },
            )
          else
            _buildTextField(
              controller: governorateController,
              label: 'المحافظة',
              icon: Icons.location_city_outlined,
              enabled: isEditing,
            ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: experienceController,
            label: 'سنوات الخبرة',
            icon: Icons.timer_outlined,
            enabled: isEditing,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (!isEditing) return null;
              if (value == null || value.trim().isEmpty) return 'يرجى إدخال سنوات الخبرة';
              final parsed = int.tryParse(value);
              if (parsed == null || parsed < 0 || parsed > 50) return 'سنوات الخبرة يجب أن تكون بين 0 و 50';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildWorkAreasSection(),
          const SizedBox(height: 16),
          _buildProfessionsSection(serviceOptions),
          const SizedBox(height: 16),
          _buildServicesSection(inferredCategories),
          const SizedBox(height: 16),
          _buildTextField(
            controller: bioController,
            label: 'النبذة الشخصية',
            icon: Icons.description_outlined,
            enabled: isEditing,
            maxLines: 3,
            validator: (value) {
              if (!isEditing) return null;
              if (value == null || value.trim().isEmpty) return 'يرجى كتابة نبذة عنك';
              if (value.trim().length < 15) return 'النبذة يجب أن تكون 15 حرفاً على الأقل';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      enabled: enabled,
      keyboardType: keyboardType,
      validator: validator,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: enabled ? turquoiseColor : Colors.grey.shade600),
        prefixIcon: Icon(icon, color: turquoiseColor),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey.shade100,
      ),
    );
  }

  Widget _buildReadOnlyField({required String label, required String value, required IconData icon}) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600),
        prefixIcon: Icon(icon, color: Colors.grey.shade600),
        enabled: false,
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        suffixIcon: Icon(Icons.lock_outline, color: Colors.grey.shade400, size: 18),
      ),
    );
  }

  Widget _buildDropdownField({
    required BuildContext context,
    String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
    FormFieldValidator<String>? validator,
    String? searchTitle,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      icon: Icon(Icons.arrow_drop_down, color: turquoiseColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: turquoiseColor),
        prefixIcon: Icon(icon, color: turquoiseColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: turquoiseColor, width: 2),
        ),
        suffixIcon: IconButton(
          icon: Icon(Icons.search, color: turquoiseColor),
          onPressed: () async {
            final selected = await onOpenSearchableDialog(
              title: searchTitle ?? 'ابحث عن $label',
              items: items,
            );
            if (selected != null) onChanged(selected);
          },
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, textAlign: TextAlign.right))).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildWorkAreasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('نطاق العمل', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
        const SizedBox(height: 8),
        if (isEditing) ...[
          ElevatedButton.icon(
            onPressed: onShowWorkAreaDialog,
            icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
            label: const Text('اختيار مناطق العمل'),
            style: ElevatedButton.styleFrom(
              backgroundColor: turquoiseColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (workAreas.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: turquoiseLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: turquoiseColor.withValues(alpha: 0.3)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: workAreas.map((area) => Chip(
                label: Text(area),
                backgroundColor: Colors.white,
                side: BorderSide(color: turquoiseColor),
                onDeleted: isEditing ? () => setState(() => workAreas.remove(area)) : null,
              )).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildProfessionsSection(List<String> serviceOptions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المهن', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
        const SizedBox(height: 8),
        if (isEditing) ...[
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: professionController.text.isNotEmpty && serviceOptions.contains(professionController.text) ? professionController.text : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'أضف مهنة',
                    prefixIcon: Icon(Icons.work_outline, color: turquoiseColor),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.search, color: turquoiseColor),
                      onPressed: () async {
                        final selected = await onOpenSearchableDialog(title: 'ابحث عن المهنة', items: serviceOptions);
                        if (selected != null) setState(() => professionController.text = selected);
                      },
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: serviceOptions.map((p) => DropdownMenuItem(value: p, child: Text(p, textAlign: TextAlign.right))).toList(),
                  onChanged: (value) => setState(() => professionController.text = value ?? ''),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final s = professionController.text.trim();
                  if (s.isNotEmpty && !professions.contains(s)) {
                    setState(() {
                      professions.add(s);
                      professionController.clear();
                    });
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: turquoiseColor, foregroundColor: Colors.white, padding: const EdgeInsets.all(14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: professions.map((p) => Chip(
            label: Text(p, style: const TextStyle(color: Colors.white)),
            backgroundColor: turquoiseColor,
            onDeleted: isEditing ? () => setState(() => professions.remove(p)) : null,
            deleteIconColor: Colors.white,
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildServicesSection(List<String> inferredCategories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الخدمات المقدمة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
          child: Row(children: [
            Icon(Icons.auto_awesome_outlined, color: turquoiseColor),
            const SizedBox(width: 10),
            Expanded(child: Text('يتم تحديد قسم الخدمة تلقائياً حسب المهن المختارة.', style: TextStyle(color: Colors.grey.shade700, height: 1.4))),
          ]),
        ),
        const SizedBox(height: 12),
        if (inferredCategories.isNotEmpty)
          Wrap(spacing: 8, runSpacing: 8, children: inferredCategories.map((s) => Chip(label: Text(s), backgroundColor: turquoiseLight, side: BorderSide(color: turquoiseColor))).toList())
        else
          Text('اختر مهنة واحدة على الأقل ليظهر قسم الخدمة.', style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}
