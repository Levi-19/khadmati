import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../widgets/capsule_nav_bar.dart';

// New Imports
import '../widgets/home_prov/welcome_header.dart';
import '../widgets/home_prov/work_status_card.dart';
import '../widgets/home_prov/current_requests_section.dart';
import '../widgets/home_prov/quick_stats_section.dart';
import '../widgets/home_prov/work_actions_section.dart';
import '../widgets/home_prov/recent_reviews_section.dart';

class ProvHomeScreen extends StatefulWidget {
  const ProvHomeScreen({super.key});

  @override
  State<ProvHomeScreen> createState() => _ProvHomeScreenState();
}

class _ProvHomeScreenState extends State<ProvHomeScreen> {
  final Color turquoiseColor = AppGradients.adminStart;
  final Color turquoiseLight = const Color(0xFFE6F1F3);

  int _currentNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppGradients.admin)),
        elevation: 0,
        title: const Text('لوحة تحكم العامل', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          _buildNotificationIcon(),
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined)),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SPRINT-5: Granular rebuilding widgets
              ProvWelcomeHeader(tasksProvider: context.watch<TasksProvider>()),
              const SizedBox(height: 24),
              ProvWorkStatusCard(tasksProvider: context.watch<TasksProvider>(), turquoiseColor: turquoiseColor, turquoiseLight: turquoiseLight),
              const SizedBox(height: 24),
              ProvCurrentRequestsSection(tasksProvider: context.watch<TasksProvider>(), turquoiseColor: turquoiseColor, turquoiseLight: turquoiseLight),
              const SizedBox(height: 24),
              ProvQuickStatsSection(tasksProvider: context.watch<TasksProvider>(), turquoiseColor: turquoiseColor),
              const SizedBox(height: 16),
              ProvWorkActionsSection(turquoiseColor: turquoiseColor),
              const SizedBox(height: 24),
              ProvRecentReviewsSection(tasksProvider: context.watch<TasksProvider>(), turquoiseColor: turquoiseColor, turquoiseLight: turquoiseLight),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildNotificationIcon() {
    return Builder(
      builder: (context) {
        final hasUnread = context.select<TasksProvider, bool>((p) => p.hasUnreadNotifications);
        return Stack(
          children: [
            IconButton(
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            ),
            if (hasUnread)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: turquoiseColor, width: 1.5),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavigationBar() {
    return CapsuleNavBar(
      currentIndex: _currentNavIndex,
      onTap: _onNavTapped,
      icons: const [Icons.home_outlined, Icons.assignment_outlined, Icons.chat_bubble_outline, Icons.person_outline],
      activeColor: turquoiseColor,
    );
  }

  Future<void> _onNavTapped(int index) async {
    if (index == 0) {
      setState(() => _currentNavIndex = 0);
      return;
    }
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 1: await Navigator.pushNamed(context, '/my_tasks'); break;
      case 2: await Navigator.pushNamed(context, '/chat'); break;
      case 3: await Navigator.pushNamed(context, '/prov_profile'); break;
    }
    if (!mounted) return;
    setState(() => _currentNavIndex = 0);
  }
}
