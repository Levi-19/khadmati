import 'package:flutter/material.dart';
import '../../utils/image_utils.dart';
import '../../tasks_provider.dart';
import '../../design_system.dart';

class ProvWelcomeHeader extends StatelessWidget {
  final TasksProvider tasksProvider;

  const ProvWelcomeHeader({super.key, required this.tasksProvider});

  @override
  Widget build(BuildContext context) {
    final profileImagePath = tasksProvider.profileImagePath;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.admin,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppGradients.adminStart.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: ClipOval(
                  child: buildImageByPath(
                    profileImagePath ?? '',
                    bucket: 'avatars',
                    width: 60,
                    height: 60,
                    accentColor: Colors.white,
                    placeholder: Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أهلاً بك،',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tasksProvider.userFullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: Colors.white.withValues(alpha: 0.9),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                '${tasksProvider.userGovernorate}، اليمن',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
