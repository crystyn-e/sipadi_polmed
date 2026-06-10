import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../widgets/custom_background.dart';
import '../../../widgets/custom_bottom_nav.dart';
import 'dashboard.dart';
import 'kursus.dart';
import 'notifikasi.dart';
import 'akun.dart';
import '../../../services/notification_service.dart';

class MahasiswaMainScreen extends StatefulWidget {
  const MahasiswaMainScreen({super.key});

  @override
  State<MahasiswaMainScreen> createState() => _MahasiswaMainScreenState();
}

class _MahasiswaMainScreenState extends State<MahasiswaMainScreen> {
  int _selectedIndex = 0;
  int _unreadCount = 0;

  final List<Widget> _screens = [
    const MahasiswaDashboard(),
    const MahasiswaKursusScreen(),
    const MahasiswaNotifikasiScreen(),
    const MahasiswaAkunScreen(),
  ];

  final List<IconData> _icons = [
    Icons.dashboard_rounded,
    Icons.auto_stories_rounded,
    Icons.notifications_rounded,
    Icons.person_rounded,
  ];

  final List<String> _labels = [
    'Dashboard',
    'Kursus',
    'Notifikasi',
    'Akun',
  ];

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  void _loadUnreadCount() {
    final user = FirebaseAuth.instance.currentUser;
    final nim = user?.email?.split('@')[0] ?? '';

    NotificationService.getUnreadCountMahasiswa(nim).listen((count) {
      if (mounted) {
        setState(() {
          _unreadCount = count;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        // extendBody diaktifkan agar CustomBottomNav yang melengkung
        // terlihat menyatu dan mengapung sempurna di atas konten halaman
        extendBody: true,

        // ==========================================
        // APPBAR DIHAPUS TOTAL (CLEAN ENTERPRISE LOOK)
        // ==========================================
        appBar: null,

        body: _screens[_selectedIndex],

        bottomNavigationBar: CustomBottomNav(
          selectedIndex: _selectedIndex,
          icons: _icons,
          labels: _labels,
          badgeCount: _unreadCount,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });

            // Jika masuk ke halaman notifikasi, tandai semua sebagai sudah dibaca
            if (index == 2) {
              final user = FirebaseAuth.instance.currentUser;
              final nim = user?.email?.split('@')[0] ?? '';
              NotificationService.markAllAsReadMahasiswa(nim);
              setState(() {
                _unreadCount = 0;
              });
            }
          },
        ),
      ),
    );
  }
}
