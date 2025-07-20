import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ການຕັ້ງຄ່າ'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE1F5FE), Color(0xFFB3E5FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 10),
            const Text(
              'ການຈັດການ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),

            _buildSettingItem(
              icon: Icons.language,
              title: 'ປ່ຽນພາສາ',
              onTap: () {
              
              },
            ),
            _buildSettingItem(
              icon: Icons.lock,
              title: 'ປ່ຽນລະຫັດຜ່ານ',
              onTap: () {
               
              },
            ),
            _buildSettingItem(
              icon: Icons.support_agent,
              title: 'ຕິດຕໍ່ພະນັກງານ',
              onTap: () {
              
              },
            ),
            _buildSettingItem(
              icon: Icons.logout,
              title: 'ອອກຈາກລະບົບ',
              onTap: () {
               
                Navigator.pushReplacementNamed(context, "/login");
              },
              color: Colors.redAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.black,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(fontSize: 16, color: color)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
