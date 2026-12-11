import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showLicenseAttributionDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.verified_user_outlined, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                '3D Model Lisansları & Atıflar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Z-Anatomy — Tek Koordinatlı 3D İnsan Anatomisi Atlası',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              SizedBox(height: 4),
              Text(
                'Lisans: Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)\n'
                'Kaynak: Z-Anatomy (https://www.z-anatomy.com, https://github.com/Z-Anatomy/Models-of-human-anatomy) ve '
                'WebGL optimize dışa aktarım (DrMuratAltun/anatomi-simulatoru, CC BY-SA 4.0).\n'
                '• Ticari kullanım izinlidir (Atıf + ShareAlike şartıyla).\n'
                '• Tüm ticari olmayan (CC BY-NC / CC BY-NC-SA) iç kulak ve böbrek modelleri otomatik olarak çıkarılmıştır.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
              SizedBox(height: 12),
              Text(
                '2. BodyParts3D (DBCLS)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              SizedBox(height: 4),
              Text(
                'Lisans: Creative Commons Attribution-ShareAlike 2.1 Japan (CC BY-SA 2.1 JP)\n'
                'Atıf: BodyParts3D, © The Database Center for Life Science (https://lifesciencedb.jp/bp3d/).\n'
                '• Deri kabuğu ve böbrek modelleri ile Z-Anatomy temel geometrisi için kullanılmıştır.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
              SizedBox(height: 12),
              Text(
                '3. 3D Görüntüleme Kütüphaneleri',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              SizedBox(height: 4),
              Text(
                '• three.js & meshoptimizer: MIT Lisansı\n'
                '• Google Draco: Apache-2.0 Lisansı\n\n'
                'Not: Bu uygulama eğitim amaçlıdır; tıbbi tanı veya tedavi yerine geçmez.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            const SizedBox(height: 12),
            Text(
              authProvider.user?.name ?? 'Kullanıcı',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(authProvider.user?.email ?? '', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Karanlık Mod'),
              value: themeProvider.isDarkMode,
              onChanged: (val) => themeProvider.toggleTheme(val),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('3D Model Lisansları & Atıflar'),
              subtitle: const Text(
                'Z-Anatomy (CC BY-SA 4.0) & BodyParts3D (CC BY-SA 2.1 JP)',
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLicenseAttributionDialog(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Çıkış Yap', style: TextStyle(color: Colors.red)),
              onTap: () {
                authProvider.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
