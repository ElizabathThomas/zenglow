import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/custom_table.dart';
import '../widgets/loading_widget.dart';
import '../../services/admin_service.dart';
import '../../services/bulk_service_importer.dart';
import '../../services/cloudinary_service.dart';
import '../widgets/admin_header.dart';
import 'dart:io' as io show File;

class AdminServicesScreen extends StatefulWidget {
  const AdminServicesScreen({super.key});

  @override
  State<AdminServicesScreen> createState() => _AdminServicesScreenState();
}

class _AdminServicesScreenState extends State<AdminServicesScreen> {
  final AdminService _adminService = AdminService();
  final ImagePicker _picker = ImagePicker();
  bool _isActionLoading = false;

  final List<String> _categories = [
    'Hair Services',
    'Facial & Skin Care Services',
    'Spa & Relaxation Services',
    'Grooming Services',
    'Makeup & Styling Services',
    'Nail & Hand Care Services',
    'Special & Premium Services',
  ];

  Future<void> _showServiceDialog([DocumentSnapshot? doc]) async {
    final data = doc?.data() as Map<String, dynamic>?;
    final isEditing = doc != null;

    final nameController = TextEditingController(text: data?['name'] ?? '');
    final priceController = TextEditingController(
      text: data?['price']?.toString() ?? '',
    );
    final durationController = TextEditingController(
      text: data?['duration'] ?? '',
    );
    final descriptionController = TextEditingController(
      text: data?['description'] ?? '',
    );
    String selectedCategory = data?['category'] ?? _categories.first;
    XFile? selectedImage;
    String? currentImageUrl = data?['image'];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isEditing ? 'Edit Service' : 'Add New Service',
            style: AdminTextStyle.headline,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final pickedFile = await _picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (pickedFile != null) {
                        setDialogState(() {
                          selectedImage = pickedFile;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: kIsWeb
                                  ? Image.network(
                                      selectedImage!.path,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      io.File(selectedImage!.path),
                                      fit: BoxFit.cover,
                                    ),
                            )
                          : (currentImageUrl != null &&
                                    currentImageUrl.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      currentImageUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_a_photo_outlined,
                                        color: AdminColors.textSecondary,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Pick Image',
                                        style: AdminTextStyle.bodySecondary,
                                      ),
                                    ],
                                  )),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Service Name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => selectedCategory = val!,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(
                    labelText: 'Duration (e.g. 30 mins)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (₹)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AdminColors.primary),
              ),
            ),
            ElevatedButton(
              onPressed: _isActionLoading
                  ? null
                  : () async {
                      if (nameController.text.isEmpty ||
                          priceController.text.isEmpty) {
                        return;
                      }

                      setDialogState(() => _isActionLoading = true);

                      try {
                        String imageUrl = currentImageUrl ?? '';
                        if (selectedImage != null) {
                          final uploadedUrl =
                              await CloudinaryService.uploadImage(
                                selectedImage!,
                              );
                          imageUrl = uploadedUrl!;
                        }

                        final serviceData = {
                          'name': nameController.text.trim(),
                          'price': double.tryParse(priceController.text) ?? 0.0,
                          'category': selectedCategory,
                          'duration': durationController.text.trim(),
                          'description': descriptionController.text.trim(),
                          'image': imageUrl,
                          'isActive': data?['isActive'] ?? true,
                          'updatedAt': FieldValue.serverTimestamp(),
                        };

                        if (isEditing) {
                          await _adminService.updateService(
                            doc.id,
                            serviceData,
                          );
                        } else {
                          serviceData['createdAt'] =
                              FieldValue.serverTimestamp();
                          await FirebaseFirestore.instance
                              .collection('services')
                              .add(serviceData);
                        }

                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        setDialogState(() => _isActionLoading = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
              ),
              child: _isActionLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isEditing ? 'Update' : 'Add',
                      style: const TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteService(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service?'),
        content: const Text('This action cannot be undone.'),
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
      await _adminService.deleteService(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AdminHeader(title: 'Services Management'),
            // Fixed Header Section (Buttons)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showServiceDialog(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text(
                        'Add New Service',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Expanded List Section
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _adminService.getServices(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingWidget();
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: AdminColors.error),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildServiceCard(docs[index]);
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

  Widget _buildServiceCard(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final imageUrl = data['image'] as String?;
    final isActive = data['isActive'] ?? true;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    cacheWidth: 160, // Optimize memory usage
                    cacheHeight: 160,
                  )
                : Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[100],
                    child: Icon(
                      Icons.spa_outlined,
                      color: AdminColors.primary.withOpacity(0.3),
                      size: 32,
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data['name'] ?? 'Unknown Service',
                        style: AdminTextStyle.bodyBold.copyWith(fontSize: 16),
                      ),
                    ),
                    _buildStatusBadge(isActive),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  data['category'] ?? 'Uncategorized',
                  style: AdminTextStyle.bodySecondary.copyWith(
                    color: AdminColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: AdminColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data['duration'] ?? 'N/A',
                      style: AdminTextStyle.bodySecondary,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '₹${(data['price'] ?? 0).toStringAsFixed(0)}',
                      style: AdminTextStyle.bodyBold.copyWith(
                        color: AdminColors.accent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Actions
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                color: AdminColors.textSecondary,
                onPressed: () => _showServiceDialog(doc),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: AdminColors.error,
                onPressed: () => _deleteService(doc.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isActive ? AdminColors.success : AdminColors.textSecondary)
            .withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isActive ? 'ACTIVE' : 'INACTIVE',
        style: TextStyle(
          color: isActive ? AdminColors.success : AdminColors.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.spa_outlined,
            size: 64,
            color: AdminColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text('No services found.', style: AdminTextStyle.bodySecondary),
        ],
      ),
    );
  }
}
