import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/location_data.dart';
import '../design_system.dart';
import '../tasks_provider.dart';

class CategoryProfessionsScreen extends StatefulWidget {
  const CategoryProfessionsScreen({super.key});

  @override
  State<CategoryProfessionsScreen> createState() =>
      _CategoryProfessionsScreenState();
}

class _CategoryProfessionsScreenState extends State<CategoryProfessionsScreen> {
  String _searchQuery = '';

  Color get _primaryColor => AppColors.primary;
  Color get _secondaryColor => AppColors.accent;
  final Color _cardBg = Colors.white;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TasksProvider>().loadServiceCatalog();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    final categories = provider.servicesByCategory;
    final categoryName =
        ModalRoute.of(context)?.settings.arguments as String? ??
        (categories.keys.isNotEmpty
            ? categories.keys.first
            : professionCategories.keys.first);
    final IconData categoryIcon =
        professionCategoryIcons[categoryName] ?? Icons.category;

    final allProfessions = List<String>.from(
      categories[categoryName] ?? const <String>[],
    );
    final filteredProfessions =
        allProfessions
            .where(
              (item) =>
                  item.toLowerCase().contains(_searchQuery.toLowerCase()),
            )
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6F6),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(categoryName),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختر مهنة',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F1F22),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child:
                          filteredProfessions.isEmpty
                              ? const Center(
                                child: Text(
                                  'لا توجد مهن مطابقة',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                              )
                              : GridView.builder(
                                itemCount: filteredProfessions.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 0.62,
                                    ),
                                itemBuilder: (context, index) {
                                  final profession = filteredProfessions[index];
                                  return _buildProfessionCard(
                                    profession: profession,
                                    categoryIcon: categoryIcon,
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String categoryName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryColor, _secondaryColor],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              Expanded(
                child: Text(
                  categoryName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              textDirection: TextDirection.rtl,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: InputDecoration(
                hintText: 'ابحث عن مهنة...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.white.withValues(alpha: 0.86),
                  size: 26,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionCard({
    required String profession,
    required IconData categoryIcon,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _primaryColor.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 94,
              height: 94,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _primaryColor.withValues(alpha: 0.05),
                border: Border.all(
                  color: _primaryColor.withValues(alpha: 0.24),
                  width: 2,
                ),
              ),
              child: Icon(
                categoryIcon,
                size: 50,
                color: _primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 54,
            child: Center(
              child: Text(
                profession,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF17171A),
                  height: 1.25,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: _primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _primaryColor.withValues(alpha: 0.18)),
              ),
              child: Text(
                _buildProfessionDescription(profession),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF3C3250),
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/taskers_list',
                arguments: profession,
              );
            },
            icon: const Icon(Icons.search, size: 19),
            label: const Text(
              'عرض العمال',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _primaryColor.withValues(alpha: 0.36)),
              foregroundColor: _primaryColor,
              backgroundColor: _primaryColor.withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  String _buildProfessionDescription(String profession) {
    return 'تنفيذ أعمال $profession باحترافية وجودة عالية حسب احتياجك.';
  }
}
