import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/loading_widget.dart';
import '../../services/admin_service.dart';
import '../widgets/admin_header.dart';

class AdminCategoryServicesScreen extends StatefulWidget {
  final String category;
  final IconData? icon;
  final String? heroTag;

  const AdminCategoryServicesScreen({
    super.key,
    required this.category,
    this.icon,
    this.heroTag,
  });

  @override
  State<AdminCategoryServicesScreen> createState() =>
      _AdminCategoryServicesScreenState();
}

class _AdminCategoryServicesScreenState
    extends State<AdminCategoryServicesScreen> {
  final AdminService _adminService = AdminService();
  bool _isActionLoading = false;

  Future<void> _showServiceDialog({
    Map<String, dynamic>? service,
    String? docId,
  }) async {
    final data = service;
    final isEditing = docId != null;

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
                // Info Message
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AdminColors.primary.withOpacity(0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: AdminColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Service details will be updated instantly.',
                          style: AdminTextStyle.bodySecondary.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Service Name'),
                ),
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: const InputDecoration(labelText: 'Category'),
                  child: Text(widget.category, style: AdminTextStyle.bodyBold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(
                    labelText: 'Duration (e.g. 30 mins)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (₹)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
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
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please enter Service Name and Price',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setDialogState(() => _isActionLoading = true);

                      try {
                        final serviceData = {
                          'name': nameController.text.trim(),
                          'price': double.tryParse(priceController.text) ?? 0.0,
                          'category': widget.category,
                          'duration': durationController.text.trim(),
                          'description': descriptionController.text.trim(),
                          'image':
                              data?['image'] ??
                              '', // Preserve existing image if any
                          'isActive': data?['isActive'] ?? true,
                          'updatedAt': FieldValue.serverTimestamp(),
                        };

                        if (isEditing) {
                          await _adminService.updateService(docId, serviceData);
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
                        // Check if mounted before creating a new closure for setDialogState check
                        // setDialogState checks actual State<Widget> mounted property internally usually
                        // but here we just update if we are still active.
                        // Actually setDialogState is safe to call if the dialog is open.
                        // But if we popped, we shouldn't.
                        // The pop happens in try block.
                        if (_isActionLoading) {
                          // If we didn't pop (error case), stop loading
                          setDialogState(() => _isActionLoading = false);
                        }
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showServiceDialog(),
        backgroundColor: AdminColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Service',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            AdminHeader(
              title: widget.category,
              icon: widget.icon,
              heroTag: widget.heroTag,
            ),
            // Expanded List Section
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _adminService.getServicesByCategory(widget.category),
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

                  // Client-side sorting
                  docs.sort((a, b) {
                    final aTime =
                        (a.data() as Map<String, dynamic>)['createdAt']
                            as Timestamp?;
                    final bTime =
                        (b.data() as Map<String, dynamic>)['createdAt']
                            as Timestamp?;
                    if (aTime == null || bTime == null) return 0;
                    return bTime.compareTo(aTime); // Descending
                  });

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: docs.length,
                    cacheExtent: 500, // Preload items for smoothness
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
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
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AdminColors.primary.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showServiceDialog(service: data, docId: doc.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Content Section (No Image)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Title + Status
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            data['name'] ?? 'Unknown Service',
                            style: AdminTextStyle.headline.copyWith(
                              fontSize: 18,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(isActive),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Price
                    Text(
                      '₹${(data['price'] ?? 0).toStringAsFixed(0)}',
                      style: AdminTextStyle.headline.copyWith(
                        color: AdminColors.primary,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Description
                    if (data['description'] != null &&
                        data['description'].toString().isNotEmpty) ...[
                      Text(
                        data['description'],
                        style: AdminTextStyle.bodySecondary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Footer: Duration + Actions
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AdminColors.background,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AdminColors.secondary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time_filled_rounded,
                                size: 14,
                                color: AdminColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                data['duration'] ?? 'N/A',
                                style: AdminTextStyle.bodyBold.copyWith(
                                  color: AdminColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Action Buttons
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          color: AdminColors.textSecondary,
                          onPressed: () =>
                              _showServiceDialog(service: data, docId: doc.id),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(8),
                          style: IconButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: AdminColors.error,
                          onPressed: () => _deleteService(doc.id),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(8),
                          style: IconButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
