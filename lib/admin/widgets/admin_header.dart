import 'package:flutter/material.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';

class AdminHeader extends StatefulWidget {
  final String title;
  final VoidCallback? onBack;
  final IconData? icon;
  final String? heroTag;

  const AdminHeader({
    super.key,
    required this.title,
    this.onBack,
    this.icon,
    this.heroTag,
  });

  @override
  State<AdminHeader> createState() => _AdminHeaderState();
}

class _AdminHeaderState extends State<AdminHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only show back button if we can pop or if a callback is provided
    final showBack = widget.onBack != null || Navigator.canPop(context);

    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Row(
          children: [
            if (showBack) ...[
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AdminColors.primary),
                onPressed: widget.onBack ?? () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
            ],
            if (widget.icon != null) ...[
              Hero(
                tag: widget.heroTag ?? 'header_icon',
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AdminColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icon,
                    color: AdminColors.primary,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AdminTextStyle.headline.copyWith(
                      fontSize: 28, // Slightly reduced for safety
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      color: AdminColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
