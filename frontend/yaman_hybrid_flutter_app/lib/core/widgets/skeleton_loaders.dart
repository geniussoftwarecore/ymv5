// ============================================================================
// Skeleton Loaders - Phase 19
// تحميل الهياكل العظمية مع الأنيميشن Shimmer
// ============================================================================

import 'package:flutter/material.dart';

/// Skeleton Widget بسيط
class SkeletonContainer extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  const SkeletonContainer({
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = 4,
    this.margin = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  @override
  State<SkeletonContainer> createState() => _SkeletonContainerState();
}

class _SkeletonContainerState extends State<SkeletonContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: widget.margin,
      padding: widget.padding,
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  isDark ? Colors.grey[800]! : Colors.grey[300]!,
                  isDark ? Colors.grey[700]! : Colors.grey[200]!,
                  isDark ? Colors.grey[800]! : Colors.grey[300]!,
                ],
                stops: [
                  _animationController.value - 0.3,
                  _animationController.value,
                  _animationController.value + 0.3,
                ],
              ).createShader(bounds);
            },
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[300],
                borderRadius: BorderRadius.circular(widget.borderRadius),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Card Skeleton - هيكل بطاقة
class CardSkeleton extends StatelessWidget {
  final double height;
  final int lines;

  const CardSkeleton({this.height = 120, this.lines = 2, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Row(
              children: [
                SkeletonContainer(width: 50, height: 50, borderRadius: 25),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonContainer(width: 150, height: 14),
                      SizedBox(height: 8),
                      SkeletonContainer(width: 100, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Content Lines
            ...List.generate(
              lines,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SkeletonContainer(
                  width: index == lines - 1 ? 200 : double.infinity,
                  height: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// List Skeleton - هيكل قائمة
class ListSkeleton extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const ListSkeleton({this.itemCount = 5, this.itemHeight = 80, super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) => const CardSkeleton(),
    );
  }
}

/// Grid Skeleton - هيكل شبكة
class GridSkeleton extends StatelessWidget {
  final int crossAxisCount;
  final int itemCount;

  const GridSkeleton({this.crossAxisCount = 2, this.itemCount = 6, super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const SkeletonContainer(borderRadius: 12),
    );
  }
}

/// Table Skeleton - هيكل جدول
class TableSkeleton extends StatelessWidget {
  final int rows;
  final int columns;

  const TableSkeleton({this.rows = 5, this.columns = 3, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        rows,
        (rowIndex) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(
              columns,
              (colIndex) => const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SkeletonContainer(height: 16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashboard Skeleton - هيكل لوحة التحكم
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Header
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonContainer(width: 200, height: 24),
                SizedBox(height: 8),
                SkeletonContainer(width: 300, height: 16),
              ],
            ),
          ),
        ),

        // Stats Cards
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: List.generate(
                4,
                (index) => const SkeletonContainer(height: 100, borderRadius: 12),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Section Title
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SkeletonContainer(width: 150, height: 20),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 12)),

        // List Items
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: CardSkeleton(),
            ),
            childCount: 3,
          ),
        ),
      ],
    );
  }
}

/// Profile Skeleton - هيكل الملف الشخصي
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header Image
          const SkeletonContainer(width: double.infinity, height: 200),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Avatar
                Align(
                  alignment: Alignment.topCenter,
                  child: Transform.translate(
                    offset: const Offset(0, -50),
                    child: const SkeletonContainer(
                      width: 100,
                      height: 100,
                      borderRadius: 50,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Name
                const SkeletonContainer(width: 150, height: 20),
                const SizedBox(height: 8),

                // Title
                const SkeletonContainer(width: 120, height: 14),
                const SizedBox(height: 24),

                // Info Cards
                ...List.generate(
                  3,
                  (index) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: CardSkeleton(lines: 1),
                  ),
                ),

                const SizedBox(height: 24),

                // Buttons
                const Row(
                  children: [
                    Expanded(child: SkeletonContainer(height: 48)),
                    SizedBox(width: 12),
                    Expanded(child: SkeletonContainer(height: 48)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chat Skeleton - هيكل الدردشة
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        // Chat bubble incoming
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: SkeletonContainer(width: 200, height: 50, borderRadius: 12),
          ),
        ),

        SizedBox(height: 8),

        // Chat bubble outgoing
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: SkeletonContainer(width: 200, height: 50, borderRadius: 12),
          ),
        ),

        SizedBox(height: 8),

        // Chat bubble incoming
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: SkeletonContainer(width: 250, height: 50, borderRadius: 12),
          ),
        ),

        SizedBox(height: 8),

        // Chat bubble outgoing
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: SkeletonContainer(width: 150, height: 50, borderRadius: 12),
          ),
        ),
      ],
    );
  }
}

/// Generic Loading Widget - مؤشر تحميل عام
class LoadingWidget extends StatelessWidget {
  final String? message;

  const LoadingWidget({this.message, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
