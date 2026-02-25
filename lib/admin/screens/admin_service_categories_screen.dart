import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/service_data.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/admin_header.dart';
import '../../services/admin_service.dart';
import 'admin_category_services_screen.dart';

class AdminServiceCategoriesScreen extends StatefulWidget {
  const AdminServiceCategoriesScreen({super.key});

  @override
  State<AdminServiceCategoriesScreen> createState() =>
      _AdminServiceCategoriesScreenState();
}

class _AdminServiceCategoriesScreenState
    extends State<AdminServiceCategoriesScreen> {
  final AdminService _adminService = AdminService();
  bool _isSeeding = false;

  // Predefined icons for the picker
  final List<IconData> _availableIcons = [
    Icons.content_cut,
    Icons.face,
    Icons.spa,
    Icons.face_retouching_natural,
    Icons.brush,
    Icons.back_hand,
    Icons.local_florist,
    Icons.self_improvement,
    Icons.emoji_people,
    Icons.favorite,
    Icons.star,
    Icons.diamond,
    Icons.clean_hands,
    Icons.health_and_safety,
    Icons.bubble_chart,
    Icons.waves,
  ];

  Future<void> _seedDefaultCategories() async {
    setState(() => _isSeeding = true);
    try {
      final defaults = ServiceData.services.keys.toList();
      for (var category in defaults) {
        IconData icon;
        if (category.contains('Hair'))
          icon = Icons.content_cut;
        else if (category.contains('Facial'))
          icon = Icons.face;
        else if (category.contains('Spa'))
          icon = Icons.spa;
        else if (category.contains('Grooming'))
          icon = Icons.face_retouching_natural;
        else if (category.contains('Makeup'))
          icon = Icons.brush;
        else if (category.contains('Nail'))
          icon = Icons.back_hand;
        else
          icon = Icons.category;

        await _adminService.addCategory(
          name: category,
          iconCode: icon.codePoint,
        );
      }
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  Future<void> _showCategoryDialog({
    String? docId,
    String? currentName,
    int? currentIconCode,
  }) async {
    final nameController = TextEditingController(text: currentName ?? '');
    int selectedIconCode = currentIconCode ?? _availableIcons[0].codePoint;
    bool isLoading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            docId == null ? 'Add Category' : 'Edit Category',
            style: AdminTextStyle.headline,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select Icon',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 200, // Fixed height for icon grid
                  width: double.maxFinite,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemCount: _availableIcons.length,
                    itemBuilder: (context, index) {
                      final icon = _availableIcons[index];
                      final isSelected = icon.codePoint == selectedIconCode;
                      return InkWell(
                        onTap: () {
                          setDialogState(
                            () => selectedIconCode = icon.codePoint,
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AdminColors.primary.withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: isSelected
                                ? Border.all(
                                    color: AdminColors.primary,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Icon(
                            icon,
                            color: isSelected
                                ? AdminColors.primary
                                : AdminColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (nameController.text.trim().isEmpty) return;
                      setDialogState(() => isLoading = true);
                      try {
                        if (docId == null) {
                          await _adminService.addCategory(
                            name: nameController.text.trim(),
                            iconCode: selectedIconCode,
                          );
                        } else {
                          await _adminService.updateCategory(docId, {
                            'name': nameController.text.trim(),
                            'iconCode': selectedIconCode,
                          });
                        }
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('Error: $e')));
                      } finally {
                        if (mounted) setDialogState(() => isLoading = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      docId == null ? 'Add' : 'Update',
                      style: const TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteCategory(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category?'),
        content: const Text(
          'This will modify the category list, but will NOT delete the services inside it. You should delete the services manually if needed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _adminService.deleteCategory(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryDialog(),
        backgroundColor: AdminColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Category',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const AdminHeader(title: 'Service Categories'),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _adminService.getCategories(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.category_outlined,
                            size: 64,
                            color: AdminColors.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No categories found.',
                            style: AdminTextStyle.bodySecondary,
                          ),
                          const SizedBox(height: 24),
                          _isSeeding
                              ? const CircularProgressIndicator()
                              : ElevatedButton.icon(
                                  onPressed: _seedDefaultCategories,
                                  icon: const Icon(Icons.restore),
                                  label: const Text(
                                    'Restore Default Categories',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AdminColors.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.0,
                        ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      return _buildCategoryCard(doc.id, data);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String id, Map<String, dynamic> data) {
    final name = data['name'] ?? 'Unknown';
    // Reconstruct Icon from codePoint
    final iconCode = data['iconCode'] as int?;
    final icon = iconCode != null
        ? IconData(iconCode, fontFamily: 'MaterialIcons')
        : Icons.category;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                AdminCategoryServicesScreen(
                  category: name,
                  icon: icon,
                  heroTag: id,
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  const begin = Offset(0.05, 0.0);
                  const end = Offset.zero;
                  const curve = Curves.easeOutQuart;
                  var tween = Tween(
                    begin: begin,
                    end: end,
                  ).chain(CurveTween(curve: curve));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      },
      child: RepaintBoundary(
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Hero(
                      tag: id,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AdminColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: AdminColors.primary, size: 32),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: AdminTextStyle.bodyBold.copyWith(fontSize: 16),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Edit/Delete Menu
            Positioned(
              top: 8,
              right: 8,
              child: PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: AdminColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showCategoryDialog(
                      docId: id,
                      currentName: name,
                      currentIconCode: iconCode,
                    );
                  } else if (value == 'delete') {
                    _deleteCategory(id);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
