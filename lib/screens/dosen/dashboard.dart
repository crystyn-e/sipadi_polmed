import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DosenDashboard extends StatefulWidget {
  const DosenDashboard({super.key});

  @override
  State<DosenDashboard> createState() => _DosenDashboardState();
}

class _DosenDashboardState extends State<DosenDashboard> {
  String _nama = '';
  String _nip = '';
  int _jumlahMataKuliah = 0;
  int _jumlahTugas = 0;
  bool _isLoading = true;

  // --- PALET WARNA LUXURY BRANDING ARCHITECTURE ---
  final Color brandPurplePrimary =
      const Color(0xFF500078); // Ungu Identitas Utama
  final Color brandPurpleGradient =
      const Color(0xFF3B3DBF); // Indigo Gradasi Premium
  final Color textDark = const Color(0xFF0F172A); // Slate 900
  final Color textMuted = const Color(0xFF64748B); // Slate 500
  final Color bgSurface = const Color(0xFFF8FAFC); // Slate 50

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String email = user.email ?? '';
        String nip = email.split('@')[0];

        final doc =
            await FirebaseFirestore.instance.collection('dosen').doc(nip).get();
        if (doc.exists) {
          setState(() {
            _nama = doc.data()?['nama'] ?? 'Dosen';
            _nip = nip;
          });
        }

        final mataKuliah = await FirebaseFirestore.instance
            .collection('mata_kuliah')
            .where('dosen_nip', isEqualTo: nip)
            .get();
        setState(() => _jumlahMataKuliah = mataKuliah.docs.length);

        final tugas = await FirebaseFirestore.instance
            .collection('tugas')
            .where('dosen_nip', isEqualTo: nip)
            .get();
        setState(() => _jumlahTugas = tugas.docs.length);
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgSurface,
        body: Center(
          child: CircularProgressIndicator(
              color: brandPurplePrimary, strokeWidth: 2.5),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgSurface,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ===================================================================
            // 1. AREA UNGU (HERO SECTION PROFIL DOSEN)
            // ===================================================================
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(top: statusBarHeight + 20, bottom: 50),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [brandPurplePrimary, brandPurpleGradient],
                ),
              ),
              child: Stack(
                children: [
                  // Ornamen Lingkaran Kanan Atas
                  Positioned(
                    top: -40,
                    right: -40,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  // Ornamen Lingkaran Kiri Bawah
                  Positioned(
                    bottom: -30,
                    left: -10,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.04),
                      ),
                    ),
                  ),

                  // Info Data Dosen
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              _nama.isNotEmpty ? _nama[0].toUpperCase() : 'D',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: brandPurplePrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selamat Datang 👋',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.1),
                                      width: 1),
                                ),
                                child: Text(
                                  'NIP: $_nip',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ===================================================================
            // 2. LAYER KONTEN PUTIH DENGAN LENGKUNGAN (BENTO GRID STATISTIK)
            // ===================================================================
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bgSurface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32), // Lengkungan atas
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Statistik Pengajaran',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: brandPurplePrimary.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Dosen Aktif',
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: brandPurplePrimary),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Bento Card Row (Mata Kuliah)
                            _buildBentoRowCard(
                              title: 'Mata Kuliah Diampu',
                              value: '$_jumlahMataKuliah',
                              desc: 'Kelas yang aktif semester ini',
                              icon: Icons.class_rounded,
                              accentColor: const Color(0xFF4F46E5),
                              bgColor: const Color(0xFFEEF2FF),
                            ),
                            const SizedBox(height: 14),

                            // Bento Card Row (Tugas)
                            _buildBentoRowCard(
                              title: 'Tugas Telah Dibuat',
                              value: '$_jumlahTugas',
                              desc: 'Evaluasi tugas mahasiswa',
                              icon: Icons.assignment_rounded,
                              accentColor: const Color(0xFFEA580C),
                              bgColor: const Color(0xFFFFF7ED),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- BENTO GRID COMPONENT HELPER ---
  Widget _buildBentoRowCard({
    required String title,
    required String value,
    required String desc,
    required IconData icon,
    required Color accentColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 26, color: accentColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: textMuted),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: textDark,
                letterSpacing: -1),
          ),
        ],
      ),
    );
  }
}
