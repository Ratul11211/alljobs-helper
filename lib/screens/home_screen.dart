import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/local_storage_service.dart';
import '../models/user_profile.dart';
import 'webview_screen.dart';
import 'profile_screen.dart';
import 'sms_helper_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await LocalStorageService().loadProfile();
    setState(() => _profile = profile);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _JobLibraryPage(profile: _profile),
      const NotificationsScreen(),
      ProfileScreen(onSaved: _loadProfile),
      const SmsHelperScreen(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF1B6B3A).withOpacity(0.15),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.library_books_outlined),
            selectedIcon: const Icon(Icons.library_books,
                color: Color(0xFF1B6B3A)),
            label: 'জব লাইব্রেরি',
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications_outlined),
            selectedIcon: const Icon(Icons.notifications,
                color: Color(0xFF1B6B3A)),
            label: 'নোটিফিকেশন',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon:
                const Icon(Icons.person, color: Color(0xFF1B6B3A)),
            label: 'প্রোফাইল',
          ),
          NavigationDestination(
            icon: const Icon(Icons.sms_outlined),
            selectedIcon:
                const Icon(Icons.sms, color: Color(0xFF1B6B3A)),
            label: 'SMS হেল্পার',
          ),
        ],
      ),
    );
  }
}

class _JobLibraryPage extends StatelessWidget {
  final UserProfile? profile;
  const _JobLibraryPage({this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F3D22), Color(0xFF1B6B3A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('স্বাগতম 👋',
                              style: GoogleFonts.notoSansBengali(
                                  color: Colors.white70, fontSize: 13)),
                          Text(
                            profile?.name.isNotEmpty == true
                                ? profile!.name
                                : 'Alljobs Helper',
                            style: GoogleFonts.notoSansBengali(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.work_rounded,
                            color: Colors.white, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            color: Colors.white70, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'সরকারি চাকরির আবেদন এখন আরো সহজ',
                            style: GoogleFonts.notoSansBengali(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Job Library Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text('📚 জব লাইব্রেরি',
                      style: GoogleFonts.notoSansBengali(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F3D22))),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3 Job Cards
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _JobCard(
                      icon: Icons.account_balance_rounded,
                      title: 'সরকারি চাকরি',
                      subtitle: 'বর্তমান সকল সরকারি চাকরির বিজ্ঞপ্তি',
                      color: const Color(0xFF1B6B3A),
                      bgColor: const Color(0xFFE8F5EE),
                      url: 'https://alljobs.teletalk.com.bd/jobs/government',
                      badge: 'Live',
                    ),
                    const SizedBox(height: 14),
                    _JobCard(
                      icon: Icons.assignment_turned_in_rounded,
                      title: 'ফলাফল',
                      subtitle: 'পরীক্ষার ফলাফল দেখুন',
                      color: const Color(0xFF1565C0),
                      bgColor: const Color(0xFFE3F2FD),
                      url: 'https://alljobs.teletalk.com.bd/results',
                    ),
                    const SizedBox(height: 14),
                    _JobCard(
                      icon: Icons.notifications_active_rounded,
                      title: 'সাধারণ বিজ্ঞপ্তি',
                      subtitle: 'সকল নোটিশ ও বিজ্ঞপ্তি',
                      color: const Color(0xFFE65100),
                      bgColor: const Color(0xFFFFF3E0),
                      url: 'https://alljobs.teletalk.com.bd/general-notices',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final String url;
  final String? badge;

  const _JobCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    required this.url,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WebViewScreen(url: url, title: title),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: GoogleFonts.notoSansBengali(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F3D22))),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(badge!,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: GoogleFonts.notoSansBengali(
                          fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
