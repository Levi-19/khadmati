import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/location_data.dart';
import '../tasks_provider.dart';
import '../design_system.dart';
import '../utils/image_utils.dart';
import '../widgets/capsule_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // ألوان تطبيق الإدارة لتوحيد الهوية البصرية
  final Color turquoiseColor = AppGradients.adminStart;
  final Color turquoiseLight = const Color(0xFFE6F1F3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TasksProvider>().loadServiceCatalog();
    });
  }

  Future<void> _onItemTapped(int index) async {
    if (index == 0) {
      setState(() {
        _selectedIndex = 0;
      });
      return;
    }

    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 1:
        await Navigator.pushNamed(context, '/my_tasks');
        break;
      case 2:
        await Navigator.pushNamed(context, '/chat');
        break;
      case 3:
        await Navigator.pushNamed(context, '/profile');
        break;
    }

    if (!mounted) return;
    setState(() {
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الترويسة مع الترحيب والموقع
              _buildLocationBar(),
              const SizedBox(height: 24),

              // شريط البحث
              _buildSearchBar(),
              const SizedBox(height: 24),

              // شبكة التصنيفات
              _buildCategoriesGrid(),
              const SizedBox(height: 32),

              // قسم أفضل المزودين
              _buildTopProvidersSection(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // الترويسة مع الترحيب والموقع
  Widget _buildLocationBar() {
    return Builder(
      builder: (context) {
        final profileImagePath = context.select<TasksProvider, String?>((p) => p.profileImagePath);
        final userFullName = context.select<TasksProvider, String>((p) => p.userFullName);
        final userGovernorate = context.select<TasksProvider, String>((p) => p.userGovernorate);
        final hasUnread = context.select<TasksProvider, bool>((p) => p.hasUnreadNotifications);

        return Container(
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
          child: Row(
            children: [
              // صورة المستخدم أو أيقونة افتراضية
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: ClipOval(
                  child: buildImageByPath(
                    profileImagePath ?? '',
                    bucket: 'avatars',
                    width: 56,
                    height: 56,
                    accentColor: Colors.white,
                    placeholder: Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // نص الترحيب والموقع
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً، $userFullName',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.white70,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$userGovernorate، اليمن',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // أيقونة الإشعارات
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/notifications');
                    },
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  // نقطة الإشعارات غير المقروءة
                  if (hasUnread)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // شريط البحث
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: 'ابحث عن خدمة...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: turquoiseColor),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        onTap: () {
          // فتح شاشة البحث المتقدم
        },
      ),
    );
  }

  // شبكة التصنيفات
  Widget _buildCategoriesGrid() {
    return Builder(
      builder: (context) {
        // SPRINT-5: Granular select for service catalog
        final servicesByCategory = context.select<TasksProvider, Map<String, List<String>>>((p) => p.servicesByCategory);

        final categories =
            servicesByCategory.entries
                .map(
                  (entry) => <String, dynamic>{
                    'name': entry.key,
                    'count': entry.value.length,
                    'icon':
                        professionCategoryIcons[entry.key] ??
                        Icons.category,
                  },
                )
                .toList(growable: false);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'التصنيفات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            if (categories.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('لا توجد تصنيفات حالياً')),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.70,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/category_professions',
                        arguments: category['name'],
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: turquoiseColor.withValues(alpha: 0.20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: turquoiseColor.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: turquoiseColor.withValues(alpha: 0.05),
                              border: Border.all(
                                color: turquoiseColor.withValues(alpha: 0.24),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              category['icon'] as IconData,
                              size: 40,
                              color: turquoiseColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Center(
                              child: Text(
                                category['name'] as String,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.grey.shade900,
                                  height: 1.25,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: turquoiseColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: turquoiseColor.withValues(alpha: 0.26),
                              ),
                            ),
                            child: Text(
                              '${category['count']} مهنة',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: turquoiseColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      }
    );
  }

  // قسم أفضل المزودين
  Widget _buildTopProvidersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'أفضل المزودين',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/taskers_list');
              },
              child: Text(
                'عرض الكل',
                style: TextStyle(
                  color: turquoiseColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (context) {
            // الحصول على أول 3 عمال
            // SPRINT-5: Granular select for workers list
            final workers = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.getFilteredWorkers().take(3).toList());

            if (workers.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_off_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'لا يوجد مزودين متاحين',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children:
                  workers.map((worker) {
                    return _buildWorkerCard(worker);
                  }).toList(),
            );
          },
        ),
      ],
    );
  }

  // بطاقة العامل
  Widget _buildWorkerCard(Map<String, dynamic> worker) {
    final List<String> professions =
        (worker['professions'] as List? ?? const <dynamic>[])
            .map((item) => item.toString())
            .toList();
    final String name = (worker['fullName'] ?? 'عامل').toString();
    final String profession =
        (worker['primaryProfession'] ??
                (professions.isNotEmpty ? professions.first : 'عامل عام'))
            .toString();
    final double rating = worker['rating'] ?? 0.0;
    final int completedTasks = worker['completedTasks'] ?? 0;
    final String profileImage = (worker['profileImage'] ?? '').toString();
    final bool isAvailable = worker['isAvailable'] == true;
    final String availabilityText = isAvailable ? 'متاح للعمل' : 'غير متاح';
    final Color availabilityColor = isAvailable ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // صورة العامل
          CircleAvatar(
            radius: 30,
            backgroundColor: turquoiseLight,
            child: ClipOval(
              child: buildImageByPath(
                profileImage,
                bucket: 'avatars',
                width: 60,
                height: 60,
                accentColor: turquoiseColor,
                placeholder: Icon(Icons.person, color: turquoiseColor, size: 34),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // معلومات العامل
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: availabilityColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: availabilityColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    availabilityText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: availabilityColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profession,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // النجوم الفيروزية
                    Icon(Icons.star, color: turquoiseColor, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: turquoiseColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // المهام المنجزة
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.grey.shade500,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$completedTasks مهمة',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // سهم الانتقال
          Icon(Icons.arrow_forward_ios, color: turquoiseColor, size: 20),
        ],
      ),
    );
  }

  // شريط التنقل السفلي
  Widget _buildBottomNavigationBar() {
    return CapsuleNavBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        _onItemTapped(index);
      },
      icons: const [
        Icons.home_outlined,
        Icons.assignment_outlined,
        Icons.chat_bubble_outline,
        Icons.person_outline,
      ],
      activeColor: turquoiseColor,
    );
  }
}
