import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_background.dart';
import 'host_dashboard.dart';
import 'kelola_mahasiswa.dart';
import 'kelola_dosen.dart';
import 'kelola_mata_kuliah.dart';

class HostPanel extends StatefulWidget {
  const HostPanel({super.key});

  @override
  State<HostPanel> createState() => _HostPanelState();
}

class _HostPanelState extends State<HostPanel> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HostDashboard(),
    const KelolaMahasiswaScreen(),
    const KelolaDosenScreen(),
    const KelolaMataKuliahScreen(),
  ];

  final List<String> _titles = [
    'Dashboard Host',
    'Kelola Mahasiswa',
    'Kelola Dosen',
    'Kelola Mata Kuliah',
  ];

  // Fungsi Logout dengan Konfirmasi
  Future<void> _logout() async {
    final bool? confirm = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            const Text('Konfirmasi Logout'),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Host?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.mauve,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Batal', style: TextStyle(fontSize: 14)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Logout', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Tampilkan loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        await FirebaseAuth.instance.signOut();
        if (mounted) {
          Navigator.pop(context); // Tutup loading
          Navigator.pushReplacementNamed(context, '/');
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context); // Tutup loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal logout: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_titles[_selectedIndex]),
          backgroundColor: AppTheme.deepPurple.withOpacity(0.9),
          foregroundColor: AppTheme.cream,
          elevation: 0,
          centerTitle: true,
          actions: [
            // Tombol Logout dengan icon dan tooltip
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.logout, color: AppTheme.cream),
                onPressed: _logout,
                tooltip: 'Keluar',
                iconSize: 24,
              ),
            ),
          ],
        ),
        body: _screens[_selectedIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            selectedItemColor: AppTheme.mauve,
            unselectedItemColor: AppTheme.softPink,
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people),
                label: 'Mahasiswa',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school),
                label: 'Dosen',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.book),
                label: 'Mata Kuliah',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
