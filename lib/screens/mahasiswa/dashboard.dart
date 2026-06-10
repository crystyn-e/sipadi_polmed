import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'detail_kursus.dart';

class MahasiswaDashboard extends StatefulWidget {
  const MahasiswaDashboard({super.key});

  @override
  State<MahasiswaDashboard> createState() => _MahasiswaDashboardState();
}

class _MahasiswaDashboardState extends State<MahasiswaDashboard> {
  String? _nim;
  String? _namaMahasiswa;
  String? _kelas;
  List<Map<String, dynamic>> _recentCourses = [];
  bool _isLoading = true;
  String? _errorMessage;

  // --- PALET WARNA LUXURY BRANDING ARCHITECTURE ---
  final Color brandPurplePrimary =
      const Color(0xFF500078); // Ungu Identitas Utama
  final Color brandPurpleGradient =
      const Color(0xFF3B3DBF); // Indigo Gradasi Premium
  final Color textDark = const Color(0xFF0F172A); // Slate 900 (Kontras Tinggi)
  final Color textMuted =
      const Color(0xFF64748B); // Slate 500 (Sub-informasi Ringan)
  final Color bgSurface =
      const Color(0xFFF8FAFC); // Slate 50 (Sangat Bersih & Terang)

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _errorMessage = 'User tidak ditemukan';
          _isLoading = false;
        });
        return;
      }

      final nim = user.email?.split('@')[0] ?? '';

      final doc = await FirebaseFirestore.instance
          .collection('mahasiswa')
          .doc(nim)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          _nim = nim;
          _namaMahasiswa = data['nama'] ?? 'Mahasiswa';
          _kelas = data['kelas'] ?? '';
        });
        await _loadRecentCourses();
      } else {
        setState(() {
          _errorMessage = 'Data mahasiswa tidak ditemukan';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadRecentCourses() async {
    if (_kelas == null || _kelas!.isEmpty) {
      setState(() {
        _isLoading = false;
        _recentCourses = [];
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final riwayatSnapshot = await FirebaseFirestore.instance
          .collection('riwayat_kursus')
          .where('nim', isEqualTo: _nim)
          .orderBy('last_accessed', descending: true)
          .limit(5)
          .get();

      if (riwayatSnapshot.docs.isNotEmpty) {
        final List<Map<String, dynamic>> courses = [];
        for (var riwayat in riwayatSnapshot.docs) {
          final courseId = riwayat['mata_kuliah_id'];
          final courseDoc = await FirebaseFirestore.instance
              .collection('mata_kuliah')
              .doc(courseId)
              .get();

          if (courseDoc.exists) {
            final data = courseDoc.data() as Map<String, dynamic>;
            courses.add({
              'id': courseId,
              'nama': data['nama'] ?? 'Mata Kuliah',
              'kode': data['kode'] ?? '-',
              'dosen_nama': data['dosen_nama'] ?? 'Dosen',
              'last_accessed': riwayat['last_accessed'],
            });
          }
        }

        setState(() {
          _recentCourses = courses;
          _isLoading = false;
        });
        return;
      }

      final defaultCourses = await FirebaseFirestore.instance
          .collection('mata_kuliah')
          .where('kelas', isEqualTo: _kelas)
          .limit(5)
          .get();

      setState(() {
        _recentCourses = defaultCourses.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'nama': data['nama'] ?? 'Mata Kuliah',
            'kode': data['kode'] ?? '-',
            'dosen_nama': data['dosen_nama'] ?? 'Dosen',
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat kursus: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _recordCourseAccess(String courseId) async {
    if (_nim == null) return;
    try {
      final existing = await FirebaseFirestore.instance
          .collection('riwayat_kursus')
          .where('nim', isEqualTo: _nim)
          .where('mata_kuliah_id', isEqualTo: courseId)
          .get();

      if (existing.docs.isNotEmpty) {
        await existing.docs.first.reference.update({
          'last_accessed': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance.collection('riwayat_kursus').add({
          'nim': _nim,
          'mata_kuliah_id': courseId,
          'last_accessed': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Error recording course access: $e');
    }
  }

  void _openCourseDetail(Map<String, dynamic> course) {
    _recordCourseAccess(course['id']);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MahasiswaDetailKursusScreen(
          mataKuliahId: course['id'],
          mataKuliahNama: course['nama'],
          mataKuliahKode: course['kode'],
          dosenNama: course['dosen_nama'],
        ),
      ),
    ).then((_) => _loadRecentCourses());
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
            // 1. AREA UNGU (HERO SECTION PROFIL)
            // ===================================================================
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                  top: statusBarHeight + 20,
                  bottom: 50), // Diberi ruang padding bawah agak longgar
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

                  // Info Data Mahasiswa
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
                              _namaMahasiswa?.isNotEmpty == true
                                  ? _namaMahasiswa![0].toUpperCase()
                                  : 'M',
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
                                _namaMahasiswa ?? 'Mahasiswa',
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
                                  'Kelas: ${_kelas ?? '-'}  •  NIM: ${_nim ?? '-'}',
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
            // 2. LAYER KONTEN PUTIH DENGAN LENGKUNGAN (MENAIK MENUTUPI UNGU)
            // ===================================================================
            Transform.translate(
              offset: const Offset(0,
                  -30), // Menarik area putih ke atas 30px agar menutup ungu secara presisi
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bgSurface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(
                        32), // LENGKUNGAN SETENGAH LINGKARAN DI SINI
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                      top: 24,
                      bottom:
                          100), // Padding bawah agar tidak menabrak bottom menu
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ------------------------------------------
                      // SECTION: IKHTISAR AKADEMIK (BENTO GRID)
                      // ------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Ikhtisar Akademik',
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
                                    'Smt Ganjil',
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: brandPurplePrimary),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 16),
                            FutureBuilder<List<QuerySnapshot>>(
                              future: Future.wait([
                                FirebaseFirestore.instance
                                    .collection('mata_kuliah')
                                    .where('kelas',
                                        isEqualTo: _kelas ?? 'TI-1A')
                                    .get(),
                                FirebaseFirestore.instance
                                    .collection('tugas')
                                    .get(),
                                FirebaseFirestore.instance
                                    .collection('absensi_mahasiswa')
                                    .where('nim', isEqualTo: _nim ?? '')
                                    .get(),
                              ]),
                              builder: (context, snapshot) {
                                int totalMK = snapshot.hasData
                                    ? snapshot.data![0].docs.length
                                    : 0;
                                int totalTugas = snapshot.hasData
                                    ? snapshot.data![1].docs.length
                                    : 0;
                                int totalAbsen = snapshot.hasData
                                    ? snapshot.data![2].docs.length
                                    : 0;

                                return Column(
                                  children: [
                                    _buildBentoRowCard(
                                      title: 'Total Mata Kuliah Aktif',
                                      value: '$totalMK',
                                      desc:
                                          'Mata kuliah terdaftar semester ini',
                                      icon: Icons.auto_stories_rounded,
                                      accentColor: const Color(0xFF4F46E5),
                                      bgColor: const Color(0xFFEEF2FF),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildBentoGridCard(
                                            title: 'Tugas Kuliah',
                                            value: '$totalTugas',
                                            desc: 'Perlu dicek',
                                            icon: Icons.assignment_rounded,
                                            accentColor:
                                                const Color(0xFFEA580C),
                                            bgColor: const Color(0xFFFFF7ED),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: _buildBentoGridCard(
                                            title: 'Kehadiran',
                                            value: '$totalAbsen',
                                            desc: 'Sesi tercatat',
                                            icon: Icons.verified_user_rounded,
                                            accentColor:
                                                const Color(0xFF059669),
                                            bgColor: const Color(0xFFECFDF5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      // ------------------------------------------
                      // SECTION: KURSUS TERBARU (LIST DATA)
                      // ------------------------------------------
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kursus Terbaru',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: textDark,
                                  letterSpacing: -0.3),
                            ),
                            const SizedBox(height: 14),
                            if (_errorMessage != null)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: Colors.red.withOpacity(0.15)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline_rounded,
                                        color: Colors.red, size: 22),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (_recentCourses.isEmpty && _errorMessage == null)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                      color: const Color(0xFFF1F5F9),
                                      width: 1.5),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.book_outlined,
                                        size: 44, color: Colors.grey[300]),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Belum ada kursus aktif',
                                      style: TextStyle(
                                          color: textDark,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Klik menu Kursus untuk mulai belajar',
                                      style: TextStyle(
                                          color: textMuted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              )
                            else if (_recentCourses.isNotEmpty)
                              ListView.builder(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _recentCourses.length,
                                itemBuilder: (context, index) {
                                  final course = _recentCourses[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: const Color(0xFFF1F5F9),
                                          width: 1.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF0F172A)
                                              .withOpacity(0.03),
                                          blurRadius: 14,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () =>
                                              _openCourseDetail(course),
                                          child: Stack(
                                            children: [
                                              Positioned(
                                                left: 0,
                                                top: 0,
                                                bottom: 0,
                                                child: Container(
                                                  width: 4,
                                                  color: brandPurplePrimary,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(18),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 46,
                                                      height: 46,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            brandPurplePrimary
                                                                .withOpacity(
                                                                    0.07),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(14),
                                                      ),
                                                      child: Icon(
                                                        Icons
                                                            .assignment_outlined,
                                                        color:
                                                            brandPurplePrimary,
                                                        size: 22,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 16),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            course['nama'],
                                                            style: TextStyle(
                                                              fontSize: 15,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: textDark,
                                                              letterSpacing:
                                                                  -0.1,
                                                            ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          const SizedBox(
                                                              height: 4),
                                                          Text(
                                                            '${course['kode']}  •  ${course['dosen_nama']}',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: textMuted,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons
                                                          .chevron_right_rounded,
                                                      color: Colors.grey[400],
                                                      size: 20,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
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

  // --- BENTO GRID COMPONENT HELPER 1: HORIZONTAL CARD ---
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

  // --- BENTO GRID COMPONENT HELPER 2: VERTICAL CARD ---
  Widget _buildBentoGridCard({
    required String title,
    required String value,
    required String desc,
    required IconData icon,
    required Color accentColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accentColor),
              ),
              Text(
                value,
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                    letterSpacing: -0.5),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w800, color: textDark),
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w500, color: textMuted),
          ),
        ],
      ),
    );
  }
}
