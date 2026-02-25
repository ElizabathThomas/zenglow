import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../services/cloudinary_service.dart';
import '../../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/loading_widget.dart';
import '../widgets/admin_header.dart';
import '../../models/service_data.dart';

class AdminStaffScreen extends StatefulWidget {
  const AdminStaffScreen({super.key});

  @override
  State<AdminStaffScreen> createState() => _AdminStaffScreenState();
}

class _AdminStaffScreenState extends State<AdminStaffScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<String> _specialties = [
    ...ServiceData.services.keys,
    'All Services',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AdminHeader(title: 'Staff Management'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showAddStaffDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text(
                      'Add Staff',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .where('role', isEqualTo: 'staff')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const LoadingWidget();
                  if (snapshot.hasError)
                    return Center(child: Text('Error: ${snapshot.error}'));

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) return _buildEmptyState();

                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'Staff Directory',
                            style: AdminTextStyle.subheadline,
                          ),
                        ),
                        const Divider(height: 1),
                        // Header row
                        Container(
                          color: AdminColors.background.withOpacity(0.5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 10,
                                child: Text(
                                  'STAFF MEMBER',
                                  style: AdminTextStyle.tableHeader,
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: Text(
                                  'SPECIALTY',
                                  style: AdminTextStyle.tableHeader,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 6,
                                child: Text(
                                  'ACTIONS',
                                  style: AdminTextStyle.tableHeader,
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            itemCount: docs.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final data =
                                  docs[index].data() as Map<String, dynamic>;
                              return InkWell(
                                onTap: () => _showEditStaffDialog(docs[index]),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      // Member Column
                                      Expanded(
                                        flex: 10,
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 20,
                                              backgroundImage:
                                                  data['profileImage'] != null
                                                  ? NetworkImage(
                                                      data['profileImage'],
                                                    )
                                                  : null,
                                              backgroundColor: AdminColors
                                                  .primary
                                                  .withOpacity(0.1),
                                              child:
                                                  data['profileImage'] == null
                                                  ? const Icon(
                                                      Icons.person,
                                                      size: 20,
                                                      color:
                                                          AdminColors.primary,
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    data['name'] ?? 'Unknown',
                                                    style:
                                                        AdminTextStyle.bodyBold,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'ID: ${data['staffId'] ?? 'N/A'}',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: AdminColors
                                                              .primary
                                                              .withOpacity(0.7),
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      Text(
                                                        '${data['experience'] ?? '0'} Yrs Exp',
                                                        style: AdminTextStyle
                                                            .bodySecondary
                                                            .copyWith(
                                                              fontSize: 10,
                                                            ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Specialty Column
                                      Expanded(
                                        flex: 5,
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AdminColors.background,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              data['specialty'] ?? 'General',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: AdminColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Actions Column
                                      Expanded(
                                        flex: 6,
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.edit_outlined,
                                                    size: 20,
                                                  ),
                                                  onPressed: () =>
                                                      _showEditStaffDialog(
                                                        docs[index],
                                                      ),
                                                  splashRadius: 20,
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                ),
                                                const SizedBox(width: 8),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons
                                                        .person_remove_outlined,
                                                    size: 20,
                                                    color: AdminColors.error,
                                                  ),
                                                  onPressed: () => _deleteStaff(
                                                    docs[index].id,
                                                  ),
                                                  splashRadius: 20,
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context) {
    final nameController = TextEditingController();
    final staffIdController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final specialtyController = TextEditingController();
    final experienceController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    XFile? _selectedImage;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Staff Member'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final ImagePicker _picker = ImagePicker();
                      final XFile? image = await _picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (image != null) {
                        setDialogState(() {
                          _selectedImage = image;
                        });
                      }
                    },
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _selectedImage != null
                          ? FileImage(File(_selectedImage!.path))
                          : null,
                      child: _selectedImage == null
                          ? const Icon(
                              Icons.camera_alt,
                              size: 40,
                              color: Colors.grey,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedImage == null
                        ? "Tap to upload photo"
                        : "Tap to change photo",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: staffIdController,
                    decoration: const InputDecoration(
                      labelText: 'Staff ID (e.g., 001)',
                      hintText: 'Unique ID for this staff member',
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passwordController,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    validator: (v) => v!.length < 6 ? 'Min 6 chars' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: specialtyController.text.isEmpty
                        ? _specialties[0]
                        : specialtyController.text,
                    decoration: const InputDecoration(labelText: 'Specialty'),
                    items: _specialties
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => specialtyController.text = v ?? '',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: experienceController,
                    decoration: const InputDecoration(
                      labelText: 'Years of Experience',
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        setDialogState(() => isLoading = true);
                        try {
                          String? imageUrl;
                          if (_selectedImage != null) {
                            imageUrl = await CloudinaryService.uploadImage(
                              _selectedImage!,
                              folder: 'staff',
                            );
                          }

                          await AuthService().createStaffAccount(
                            email: emailController.text.trim(),
                            password: passwordController.text.trim(),
                            name: nameController.text.trim(),
                            staffId: staffIdController.text.trim(),
                            specialty: specialtyController.text.trim(),
                            experience: experienceController.text.trim(),
                            profileImageUrl: imageUrl,
                          );
                          if (context.mounted) Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Error: $e')));
                        } finally {
                          if (context.mounted)
                            setDialogState(() => isLoading = false);
                        }
                      }
                    },
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditStaffDialog(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    final nameController = TextEditingController(text: data['name'] ?? '');
    final staffIdController = TextEditingController(
      text: data['staffId'] ?? '',
    );
    final specialtyController = TextEditingController(
      text: data['specialty'] ?? _specialties[0],
    );
    final experienceController = TextEditingController(
      text: data['experience'] ?? '',
    );
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    XFile? _selectedImage;
    String? _currentImageUrl = data['profileImage'];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Staff Member'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final ImagePicker _picker = ImagePicker();
                      final XFile? image = await _picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (image != null) {
                        setDialogState(() {
                          _selectedImage = image;
                        });
                      }
                    },
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _selectedImage != null
                          ? FileImage(File(_selectedImage!.path))
                          : (_currentImageUrl != null
                                    ? NetworkImage(_currentImageUrl!)
                                    : null)
                                as ImageProvider?,
                      child:
                          (_selectedImage == null && _currentImageUrl == null)
                          ? const Icon(
                              Icons.camera_alt,
                              size: 40,
                              color: Colors.grey,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (_selectedImage == null && _currentImageUrl == null)
                        ? "Tap to upload photo"
                        : "Tap to change photo",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: staffIdController,
                    decoration: const InputDecoration(
                      labelText: 'Staff ID (e.g., 001)',
                      hintText: 'Unique ID for this staff member',
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _specialties.contains(specialtyController.text)
                        ? specialtyController.text
                        : _specialties[0],
                    decoration: const InputDecoration(labelText: 'Specialty'),
                    items: _specialties
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => specialtyController.text = v ?? '',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: experienceController,
                    decoration: const InputDecoration(
                      labelText: 'Experience (Years)',
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        setDialogState(() => isLoading = true);
                        try {
                          String? imageUrl = _currentImageUrl;
                          if (_selectedImage != null) {
                            imageUrl = await CloudinaryService.uploadImage(
                              _selectedImage!,
                              folder: 'staff',
                            );
                          }

                          await _firestore
                              .collection('users')
                              .doc(doc.id)
                              .update({
                                'name': nameController.text.trim(),
                                'staffId': staffIdController.text.trim(),
                                'specialty': specialtyController.text.trim(),
                                'experience': experienceController.text.trim(),
                                'profileImage': imageUrl,
                                'updatedAt': FieldValue.serverTimestamp(),
                              });
                          if (context.mounted) Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Error: $e')));
                        } finally {
                          if (context.mounted)
                            setDialogState(() => isLoading = false);
                        }
                      }
                    },
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteStaff(String uid) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Staff?'),
        content: const Text(
          'Are you sure you want to remove this staff member?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm == true) await _firestore.collection('users').doc(uid).delete();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: AdminColors.textSecondary.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No staff members yet',
            style: AdminTextStyle.bodyBold.copyWith(
              color: AdminColors.textSecondary.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}
