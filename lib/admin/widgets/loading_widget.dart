import 'package:flutter/material.dart';
import '../theme/admin_colors.dart';

class LoadingWidget extends StatelessWidget {
  final bool isSkeleton;
  final double? height;
  final double? width;

  const LoadingWidget({
    super.key,
    this.isSkeleton = true,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    if (!isSkeleton) {
      return const Center(
        child: CircularProgressIndicator(
          color: AdminColors.primary,
          strokeWidth: 3,
        ),
      );
    }

    return Container(
      height: height ?? 100,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: AdminColors.textSecondary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkeletonBox(height: 40, width: 200),
          const SizedBox(height: 32),
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            shrinkWrap: true,
            childAspectRatio: 1.5,
            children: List.generate(4, (index) => _buildSkeletonBox()),
          ),
          const SizedBox(height: 32),
          _buildSkeletonBox(height: 400),
        ],
      ),
    );
  }

  Widget _buildSkeletonBox({double? height, double? width}) {
    return Container(
      height: height ?? double.infinity,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
