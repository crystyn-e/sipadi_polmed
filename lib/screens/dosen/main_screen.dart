import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../widgets/custom_background.dart';
import '../../../widgets/custom_bottom_nav.dart';
import 'dashboard.dart';
import 'kursus.dart';
import 'notifikasi.dart';
import 'akun.dart';
import '../../../services/notification_service.dart';

class DosenMainScreen extends StatefulWidget {
  const DosenMainScreen({super.key});

  @override
  State<DosenMainScreen> createState() => _DosenMainScreenState();
}

class _DosenMainScreenState extends State<DosenMainScreen> {
  int _selectedIndex = 0;
  int _unreadCount = 0;

  final List<Widget> _screens = [
    const DosenDashboard(),
    const DosenKursusScreen(),
    const DosenNotifikasiScreen(),
    const DosenAkunScreen(),
  ];

  final List<IconData> _icons = [
    Icons.dashboard,
    Icons.book,
    Icons.notifications,
    Icons.person,
  ];

  final List<String> _labels = [
    'Dashboard',
    'Kursusku',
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
    final nip = user?.email?.split('@')[0] ?? '';

    NotificationService.getUnreadCountDosen(nip).listen((count) {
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
        extendBody: true,
        // AppBar bawaan telah dihapus dari sini agar setiap sub-screen
        // dapat mengatur dan mengkustomisasi headernya masing-masing.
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
            if (index == 2) {
              final user = FirebaseAuth.instance.currentUser;
              final nip = user?.email?.split('@')[0] ?? '';
              NotificationService.markAllAsReadDosen(nip);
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
