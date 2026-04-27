import 'package:flutter/material.dart';

/// Skeleton Loader للتحميل التدريجي
/// يظهر أثناء انتظار البيانات من الخادم
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
    final highlightColor = isDark ? Colors.grey.shade700 : Colors.grey.shade100;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(
            colors: [baseColor, highlightColor, baseColor],
            stops: const [0.0, 0.5, 1.0],
            begin: const Alignment(-1.0, -0.3),
            end: const Alignment(1.0, 0.3),
            tileMode: TileMode.clamp,
          ).createShader(bounds);
        },
        blendMode: BlendMode.srcATop,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }
}

/// بطاقة عامل Skeleton
class WorkerCardSkeleton extends StatelessWidget {
  const WorkerCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // صورة Skeleton
              const SkeletonLoader(width: 60, height: 60, borderRadius: 30),
              const SizedBox(width: 12),
              // معلومات Skeleton
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonLoader(width: 120, height: 16),
                    const SizedBox(height: 8),
                    const SkeletonLoader(width: 80, height: 14),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const SkeletonLoader(width: 60, height: 12),
                        const SizedBox(width: 16),
                        SkeletonLoader(width: 80, height: 12, borderRadius: 4),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const SkeletonLoader(width: 100, height: 12),
              const Spacer(),
              SkeletonLoader(width: 80, height: 32, borderRadius: 8),
            ],
          ),
        ],
      ),
    );
  }
}

/// قائمة Skeleton للعمال
class WorkersListSkeleton extends StatelessWidget {
  final int count;

  const WorkersListSkeleton({super.key, this.count = 5});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (index) {
        return const WorkerCardSkeleton();
      }),
    );
  }
}

