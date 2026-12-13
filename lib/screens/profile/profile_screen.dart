import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/latin_glossary_sheet.dart';
import '../../providers/auth_provider.dart';
import '../../providers/study_progress_provider.dart';
import '../../providers/theme_provider.dart';
import '../auth/login_screen.dart';
import '../quiz/anatomy_quiz_screen.dart';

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
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final progress = context.watch<StudyProgressProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accuracyPct = (progress.quizAccuracy * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Çalışma İstatistikleri')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 36,
                  child: Icon(Icons.person, size: 36),
                ),
                const SizedBox(height: 10),
                Text(
                  authProvider.user?.name ?? 'Anatomi Öğrencisi',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if ((authProvider.user?.email ?? '').isNotEmpty)
                  Text(authProvider.user!.email,
                      style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ÇALIŞMA İSTATİSTİKLERİ KARTLARI
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.0,
            children: [
              _statCard(
                isDark,
                icon: Icons.visibility_outlined,
                color: const Color(0xFF2BF5A5),
                value: '${progress.studiedKeys.length}',
                label: 'İncelenen Yapı',
              ),
              _statCard(
                isDark,
                icon: Icons.quiz_outlined,
                color: const Color(0xFF38BDF8),
                value: '%$accuracyPct',
                label:
                    'Sınav (${progress.correctQuizAnswers}/${progress.totalQuizQuestions})',
              ),
              _statCard(
                isDark,
                icon: Icons.local_fire_department_outlined,
                color: const Color(0xFFEF6C00),
                value: '${progress.bestStreak}',
                label: 'En İyi Doğru Serisi',
              ),
              _statCard(
                isDark,
                icon: Icons.style_outlined,
                color: const Color(0xFFA855F7),
                value: '${progress.masteredFlashcards.length}',
                label: 'Öğrenilen Flashcard',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // HIZLI ARAÇLAR
          ListTile(
            leading: const Icon(Icons.quiz_outlined, color: Color(0xFF2BF5A5)),
            title: const Text('3D Anatomi Sınavı & Flashcard'),
            subtitle: const Text('3D Modelde Bul, TA2 Çoktan Seçmeli ve Kartlar'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AnatomyQuizScreen()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.translate, color: Color(0xFF38BDF8)),
            title: const Text('Latince Anatomi Sözlüğü'),
            subtitle: const Text('Kök, yön, hareket ve kısaltma rehberi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLatinGlossarySheet(context),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Karanlık Mod'),
            value: themeProvider.isDarkMode,
            onChanged: (val) => themeProvider.toggleTheme(val),
          ),
          const Divider(height: 1),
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
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.restart_alt, color: Colors.amber),
            title: const Text('Sınav & Flashcard İstatistiklerini Sıfırla'),
            onTap: () {
              progress.resetStats();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Çalışma istatistikleri sıfırlandı.')),
              );
            },
          ),
          const Divider(height: 1),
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
    );
  }

  Widget _statCard(
    bool isDark, {
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF151C28) : const Color(0xFFF4F7FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
