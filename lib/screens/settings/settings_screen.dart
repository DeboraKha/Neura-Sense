import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final doctor = authService.currentDoctor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: AppTheme.lightGray,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.primaryBlue,
                  child: Text(
                    doctor?.firstName[0].toUpperCase() ?? 'D',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                Text(doctor?.fullName ?? 'Doctor', style: Theme.of(context).textTheme.titleLarge),
                Text(doctor?.specialty ?? '', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.neutralGray)),
                const SizedBox(height: 8),
                Text(doctor?.email ?? '', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, 'Account'),
          _buildSettingsTile(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.fingerprint,
            title: 'Biometric Authentication',
            trailing: Switch(value: false, onChanged: (value) {}),
          ),

          const Divider(height: 32),

          _buildSectionHeader(context, 'Privacy & Security'),
          _buildSettingsTile(
            icon: Icons.shield_outlined,
            title: 'Privacy Policy',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.security,
            title: 'Data Encryption',
            subtitle: 'All data encrypted at rest',
            trailing: const Icon(Icons.check_circle, color: AppTheme.successGreen),
          ),
          _buildSettingsTile(
            icon: Icons.lock_clock,
            title: 'Auto-Lock',
            subtitle: '5 minutes',
            onTap: () {},
          ),

          const Divider(height: 32),

          _buildSectionHeader(context, 'Recording'),
          _buildSettingsTile(
            icon: Icons.mic_none,
            title: 'Voice Commands',
            trailing: Switch(value: true, onChanged: (value) {}),
          ),
          _buildSettingsTile(
            icon: Icons.headset_mic,
            title: 'Smart Glasses Integration',
            subtitle: 'Not connected',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.save_outlined,
            title: 'Auto-Save Transcripts',
            trailing: Switch(value: true, onChanged: (value) {}),
          ),

          const Divider(height: 32),

          _buildSectionHeader(context, 'About'),
          _buildSettingsTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: '1.0.0',
          ),
          _buildSettingsTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {},
          ),

          const SizedBox(height: 24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warningRed),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await authService.logout();
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.warningRed,
                side: const BorderSide(color: AppTheme.warningRed),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(title.toUpperCase(), style: AppTheme.labelStyle),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryBlue),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
    );
  }
}