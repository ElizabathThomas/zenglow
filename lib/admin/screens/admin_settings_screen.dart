import 'package:flutter/material.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/admin_header.dart'; // Add import

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // Remove top padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdminHeader(title: 'Settings'),
            const SizedBox(height: 8),
            _buildProfileCard(),
            const SizedBox(height: 32),
            _buildSettingsSection('Security', [
              _buildSettingTile(
                Icons.lock_outline,
                'Change Password',
                'Update your login credentials',
              ),
              _buildSettingTile(
                Icons.security_outlined,
                'Two-Factor Authentication',
                'Add an extra layer of security',
              ),
            ]),
            const SizedBox(height: 32),
            _buildSettingsSection('Notifications', [
              _buildSwitchTile(
                Icons.notifications_active_outlined,
                'Push Notifications',
                'Receive real-time alerts',
                notificationsEnabled,
                (val) {
                  setState(() => notificationsEnabled = val);
                },
              ),
            ]),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _showLogoutDialog(),
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.error.withOpacity(0.1),
                  foregroundColor: AdminColors.error,
                  minimumSize: const Size(200, 50),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final isMobile = MediaQuery.of(context).size.width < 400;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: isMobile
          ? Column(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AdminColors.primary,
                  child: Icon(Icons.person, size: 30, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text('Admin User', style: AdminTextStyle.subheadline),
                const Text(
                  'admin@zenglow.com',
                  style: AdminTextStyle.bodySecondary,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('Edit Profile'),
                ),
              ],
            )
          : Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AdminColors.primary,
                  child: Icon(Icons.person, size: 30, color: Colors.white),
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Admin User', style: AdminTextStyle.subheadline),
                    Text(
                      'admin@zenglow.com',
                      style: AdminTextStyle.bodySecondary,
                    ),
                  ],
                ),
                const Spacer(),
                OutlinedButton(onPressed: () {}, child: const Text('Edit')),
              ],
            ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AdminTextStyle.bodyBold.copyWith(
            color: AdminColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.background),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AdminColors.textSecondary),
      title: Text(title, style: AdminTextStyle.bodyBold),
      subtitle: Text(subtitle, style: AdminTextStyle.bodySecondary),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () {},
    );
  }

  Widget _buildSwitchTile(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: AdminColors.textSecondary),
      title: Text(title, style: AdminTextStyle.bodyBold),
      subtitle: Text(subtitle, style: AdminTextStyle.bodySecondary),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AdminColors.primary,
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
