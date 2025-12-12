import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool weeklyTipsEnabled = true;
  bool darkMode = false;
  String selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(
        title: const Text('⚙️ Settings'),
        backgroundColor: const Color(0xFFFFC1CC),
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),
          _sectionTitle('👤 Account Settings'),
          _settingsTile(
            icon: Icons.person,
            title: 'Edit Profile',
            subtitle: 'Update your account and baby details',
            onTap: () {},
          ),
          _settingsTile(
            icon: Icons.lock,
            title: 'Change Password',
            subtitle: 'Update your login password',
            onTap: () {},
          ),

          const SizedBox(height: 20),
          _sectionTitle('🔔 Notifications'),
          SwitchListTile(
            value: notificationsEnabled,
            onChanged: (value) {
              setState(() => notificationsEnabled = value);
            },
            title: const Text('Milestone Reminders'),
            subtitle: const Text('Get alerts for baby’s upcoming milestones'),
            activeColor: Colors.pinkAccent,
          ),
          SwitchListTile(
            value: weeklyTipsEnabled,
            onChanged: (value) {
              setState(() => weeklyTipsEnabled = value);
            },
            title: const Text('Weekly Parenting Tips'),
            subtitle: const Text('Receive expert tips every week'),
            activeColor: Colors.pinkAccent,
          ),

          const SizedBox(height: 20),
          _sectionTitle('🎨 Appearance'),
          SwitchListTile(
            value: darkMode,
            onChanged: (value) {
              setState(() => darkMode = value);
            },
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch to dark theme'),
            activeColor: Colors.pinkAccent,
          ),

          const SizedBox(height: 20),
          _sectionTitle('🌐 Language & Region'),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.pinkAccent),
            title: const Text('App Language'),
            subtitle: Text(selectedLanguage),
            trailing: DropdownButton<String>(
              value: selectedLanguage,
              underline: const SizedBox(),
              onChanged: (value) {
                if (value != null) setState(() => selectedLanguage = value);
              },
              items: const [
                DropdownMenuItem(value: 'English', child: Text('English')),
                DropdownMenuItem(value: 'Bahasa Melayu', child: Text('Bahasa Melayu')),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _sectionTitle('📦 Data & Privacy'),
          _settingsTile(
            icon: Icons.cloud_upload,
            title: 'Backup Data',
            subtitle: 'Sync baby data to cloud (Firebase)',
            onTap: () {},
          ),
          _settingsTile(
            icon: Icons.delete_forever,
            title: 'Delete Account',
            subtitle: 'Permanently delete all data',
            onTap: () {
              _confirmDelete(context);
            },
          ),

          const SizedBox(height: 20),
          _sectionTitle('💬 Support & About'),
          _settingsTile(
            icon: Icons.email,
            title: 'Contact Support',
            subtitle: 'Send feedback or ask for help',
            onTap: () {},
          ),
          _settingsTile(
            icon: Icons.info,
            title: 'About MyBabyGrowth',
            subtitle: 'Version 1.0.0 | Made with ❤️ for parents',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF444444),
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: Colors.pinkAccent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure you want to delete your account and all data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deleted (mock)! 💔')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
