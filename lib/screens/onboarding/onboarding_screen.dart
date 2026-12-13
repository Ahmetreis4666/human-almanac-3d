import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/widgets/custom_button.dart';
import '../auth/login_screen.dart';
import '../layout/main_layout_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> _items = const [
    {
      'badge': '10 UYUMLU 3D SİSTEM • 2.903 YAPI',
      'title': 'Human Almanac 3D',
      'desc':
          'Tek koordinatlı gerçekçi Z-Anatomy 3D katmanları, 673 tam vücut damarı ve 60 FPS akıcı diseksiyon motoru.',
    },
    {
      'badge': 'TERMİNOLOGİA ANATOMİCA (TA2)',
      'title': 'Latince İsme Tıkla, Görevini Gör',
      'desc':
          'Ekrandaki herhangi bir Latince terime dokunun; ne işe yaradığını, kelime köklerini, damar-sinir beslenmesini ve klinik ipuçlarını anında açın.',
    },
    {
      'badge': '3D SINAV, FLASHCARD & KLİNİK VAKALAR',
      'title': 'Anatomi Sınavlarına 3D Hazırlanın',
      'desc':
          '3D Modelde Bul sınavı, aralıklı tekrar kartları, 10 klinik vaka senaryosu ve kişisel ders notlarınızla tüm müfredata hakim olun.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F18),
      body: Stack(
        children: [
          // Tam ekran özel 3D anatomi kapak görseli
          Positioned.fill(
            child: Image.asset(
              AppAssets.appCover,
              fit: BoxFit.cover,
              alignment: const Alignment(0.35, -0.15),
            ),
          ),
          // Okunabilirlik için zarif koyu geçiş katmanı
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0A0F18).withValues(alpha: 0.35),
                    const Color(0xFF0A0F18).withValues(alpha: 0.55),
                    const Color(0xFF0A0F18).withValues(alpha: 0.94),
                    const Color(0xFF0A0F18),
                  ],
                  stops: const [0.0, 0.42, 0.72, 1.0],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  // Üst marka şeridi (Özel App İkonu + Atla)
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          AppAssets.appIcon,
                          width: 42,
                          height: 42,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HUMAN ALMANAC 3D',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            '3D İnsan Anatomisi Atlası',
                            style: TextStyle(
                              color: Color(0xFF2BF5A5),
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _openAtlasDirectly(context),
                        child: const Text(
                          'Atla',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Slayt İçerikleri (Alt yarıda kapak görselini kapatmadan)
                  SizedBox(
                    height: 190,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) =>
                          setState(() => _currentIndex = index),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2BF5A5)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF2BF5A5)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                item['badge']!,
                                style: const TextStyle(
                                  color: Color(0xFF2BF5A5),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item['title']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item['desc']!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Sayfa göstergesi
                  Row(
                    children: List.generate(
                      _items.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: _currentIndex == index ? 28 : 8,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? const Color(0xFF2BF5A5)
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: _currentIndex == _items.length - 1
                              ? '3D Atlası Keşfet'
                              : 'İleri',
                          onPressed: () {
                            if (_currentIndex == _items.length - 1) {
                              _openAtlasDirectly(context);
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => _navigateToLogin(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Giriş Yap'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openAtlasDirectly(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainLayoutScreen()),
    );
  }

  void _navigateToLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }
}
