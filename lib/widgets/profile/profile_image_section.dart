import 'package:flutter/material.dart';
import '../../utils/image_utils.dart';
import '../../tasks_provider.dart';

class ProfileImageSection extends StatelessWidget {
  final TasksProvider tasksProvider;
  final bool isEditing;
  final String? selectedImagePath;
  final VoidCallback onPickImage;
  final Color turquoiseColor;
  final Color turquoiseLight;

  const ProfileImageSection({
    super.key,
    required this.tasksProvider,
    required this.isEditing,
    this.selectedImagePath,
    required this.onPickImage,
    required this.turquoiseColor,
    required this.turquoiseLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: isEditing ? onPickImage : null,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: turquoiseLight,
                  child: ClipOval(
                    child: buildImageByPath(
                      (selectedImagePath ?? tasksProvider.profileImagePath ?? ''),
                      bucket: 'avatars',
                      width: 100,
                      height: 100,
                      accentColor: turquoiseColor,
                      placeholder: Icon(Icons.person, size: 50, color: turquoiseColor),
                    ),
                  ),
                ),
                if (isEditing)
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
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tasksProvider.userFullName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          if (tasksProvider.userProfession.isNotEmpty)
            Text(
              tasksProvider.userProfession,
              style: TextStyle(fontSize: 14, color: turquoiseColor, fontWeight: FontWeight.w500),
            ),
        ],
      ),
    );
  }
}
