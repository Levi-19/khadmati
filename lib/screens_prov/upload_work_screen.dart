import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase/supabase_client_provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../utils/image_utils.dart';

class UploadWorkScreen extends StatefulWidget {
  const UploadWorkScreen({super.key});

  @override
  State<UploadWorkScreen> createState() => _UploadWorkScreenState();
}

class _UploadWorkScreenState extends State<UploadWorkScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();
  final List<String> _selectedImagePaths = <String>[];

  bool _isSaving = false;
  String? _editingWorkId;

  bool get _isEditing => (_editingWorkId ?? '').isNotEmpty;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة معرض الأعمال'),
        backgroundColor: AppColors.primary,
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            final userId = context.read<TasksProvider>().currentUserId;
            // SPRINT-5: Granular select for worker portfolio
            final works = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.getWorkerPortfolio(userId));

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isEditing ? 'تعديل العمل' : 'إضافة عمل جديد',
                    style: AppTypography.headline3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'عنوان العمل',
                      labelStyle: TextStyle(color: AppColors.primary),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _descriptionController,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: 'وصف مختصر',
                      labelStyle: TextStyle(color: AppColors.primary),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'صور العمل',
                          style: AppTypography.bodyText1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'يمكنك اختيار حتى 5 صور لكل عمل.',
                          style: AppTypography.bodyText2,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('اختر صور'),
                        ),
                        if (_selectedImagePaths.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            height: 94,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _selectedImagePaths.length,
                              separatorBuilder:
                                  (_, __) => const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final imagePath = _selectedImagePaths[index];
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: _buildImage(
                                        imagePath: imagePath,
                                        width: 94,
                                        height: 94,
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _selectedImagePaths.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          padding: const EdgeInsets.all(2),
                                          child: const Icon(
                                            Icons.close,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveOrUpdateWork,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            _isSaving
                                ? 'جاري الحفظ...'
                                : (_isEditing ? 'تحديث العمل' : 'حفظ العمل'),
                            style: AppTypography.button.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (_isEditing) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSaving ? null : _cancelEditing,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('إلغاء التعديل'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('أعمالي المرفوعة', style: AppTypography.headline3),
                  const SizedBox(height: AppSpacing.sm),
                  if (works.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: AppCards.cardDecoration,
                      child: Text(
                        'لا توجد أعمال بعد. ابدأ بإضافة أول عمل.',
                        style: AppTypography.bodyText2,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Column(
                      children:
                          works.map((work) {
                            final images = List<String>.from(
                              work['imagePaths'] as List? ?? const <dynamic>[],
                            );
                            return Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: AppCards.cardDecoration,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          (work['title'] ?? '').toString(),
                                          style: AppTypography.headline3,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed:
                                            () => _startEditingFromWork(work),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        onPressed:
                                            () => _confirmDeleteWork(work),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if ((work['description'] ?? '')
                                      .toString()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      (work['description'] ?? '').toString(),
                                      style: AppTypography.bodyText2,
                                    ),
                                  ],
                                  if (images.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    SizedBox(
                                      height: 100,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: images.length,
                                        separatorBuilder:
                                            (_, __) => const SizedBox(width: 8),
                                        itemBuilder: (context, index) {
                                          final imagePath = images[index];
                                          return ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: _buildImage(
                                              imagePath: imagePath,
                                              width: 100,
                                              height: 100,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
                    ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildImage({
    required String imagePath,
    required double width,
    required double height,
  }) {
    return buildImageByPath(
      imagePath,
      bucket: 'worker-portfolio',
      width: width,
      height: height,
      accentColor: AppColors.primary,
      errorWidget: Container(
        width: width,
        height: height,
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined),
      ),
    );
  }

  Future<void> _pickImages() async {
    final picked = await _imagePicker.pickMultiImage(
      maxWidth: 1800,
      maxHeight: 1800,
      imageQuality: 88,
    );
    if (picked.isEmpty) return;

    final incoming = picked.map((e) => e.path).toList(growable: false);
    final countBefore = _selectedImagePaths.length;
    final merged = <String>[..._selectedImagePaths];
    for (final path in incoming) {
      if (merged.length >= 5) break;
      if (!merged.contains(path)) merged.add(path);
    }
    final hasOverflow = countBefore + incoming.length > 5;

    if (!mounted) return;
    setState(() {
      _selectedImagePaths
        ..clear()
        ..addAll(merged);
    });

    if (hasOverflow) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ أول 5 صور فقط')));
    }
  }

  Future<void> _saveOrUpdateWork() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('أدخل عنوان العمل')));
      return;
    }
    if (_selectedImagePaths.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('أضف صورة واحدة على الأقل')));
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    final wasEditing = _isEditing;
    try {
      final uploadedImagePaths = await _preparePortfolioImagePaths(
        workerUserId: tasksProvider.currentUserId,
        workId: _editingWorkId,
      );

      if (uploadedImagePaths.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر رفع الصور، حاول مرة أخرى')),
        );
        return;
      }

      if (_isEditing) {
        await tasksProvider.updatePortfolioWork(
          workId: _editingWorkId!,
          title: title,
          description: description,
          imagePaths: uploadedImagePaths,
        );
      } else {
        await tasksProvider.savePortfolioWork(
          title: title,
          description: description,
          imagePaths: uploadedImagePaths,
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _clearFormState();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasEditing ? 'تم تحديث العمل بنجاح' : 'تم حفظ العمل بنجاح',
        ),
      ),
    );
  }

  void _startEditingFromWork(Map<String, dynamic> work) {
    final images = List<String>.from(
      work['imagePaths'] as List? ?? const <dynamic>[],
    );
    setState(() {
      _editingWorkId = (work['id'] ?? '').toString();
      _titleController.text = (work['title'] ?? '').toString();
      _descriptionController.text = (work['description'] ?? '').toString();
      _selectedImagePaths
        ..clear()
        ..addAll(images.take(5));
    });
  }

  Future<void> _confirmDeleteWork(Map<String, dynamic> work) async {
    final workId = (work['id'] ?? '').toString();
    if (workId.isEmpty) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('حذف العمل'),
          content: const Text('هل أنت متأكد من حذف هذا العمل؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;
    if (!mounted) return;
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    await tasksProvider.deletePortfolioWork(workId);
    if (!mounted) return;

    if (_editingWorkId == workId) {
      setState(() {
        _clearFormState();
      });
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم حذف العمل')));
  }

  void _cancelEditing() {
    setState(() {
      _clearFormState();
    });
  }

  void _clearFormState() {
    _editingWorkId = null;
    _titleController.clear();
    _descriptionController.clear();
    _selectedImagePaths.clear();
  }

  Future<List<String>> _preparePortfolioImagePaths({
    required String workerUserId,
    required String? workId,
  }) async {
    final result = <String>[];
    final segment =
        (workId ?? '').trim().isEmpty
            ? 'new_${DateTime.now().millisecondsSinceEpoch}'
            : workId!.trim();
    for (var index = 0; index < _selectedImagePaths.length; index++) {
      final sourcePath = _selectedImagePaths[index].trim();
      if (sourcePath.isEmpty) continue;
      if (isStorageObjectPath(sourcePath) ||
          sourcePath.startsWith('http://') ||
          sourcePath.startsWith('https://') ||
          sourcePath.startsWith('assets/')) {
        result.add(sourcePath);
        continue;
      }

      final ext = fileExtensionFromPath(sourcePath);
      final objectPath =
          '$workerUserId/$segment/${DateTime.now().microsecondsSinceEpoch}_$index$ext';
      await SupabaseClientProvider.client.storage.from('worker-portfolio').upload(
            objectPath,
            File(sourcePath),
            fileOptions: const FileOptions(upsert: false),
          );
      result.add(objectPath);
    }
    return result;
  }
}
