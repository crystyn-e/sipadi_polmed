import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_background.dart';
import '../../../services/notification_service.dart';

Future<void> launchUrlString(String urlString, BuildContext context) async {
  final Uri url = Uri.parse(urlString);
  try {
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $urlString');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tidak dapat membuka file'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

class MahasiswaDetailKursusScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String mataKuliahKode;
  final String dosenNama;
  final String? initialTopikId;
  final String? initialTab;

  const MahasiswaDetailKursusScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.mataKuliahKode,
    required this.dosenNama,
    this.initialTopikId,
    this.initialTab,
  });

  @override
  State<MahasiswaDetailKursusScreen> createState() =>
      _MahasiswaDetailKursusScreenState();
}

class _MahasiswaDetailKursusScreenState
    extends State<MahasiswaDetailKursusScreen> {
  List<Map<String, dynamic>> _topikList = [];
  bool _isLoading = true;
  String? _nim;
  String? _namaMahasiswa;

  final List<String> _defaultTopik =
      List.generate(16, (index) => 'Pertemuan ${index + 1}');

  // --- PALETTE WARNA ELEGAN ---
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color bgWhitePure = Color(0xFFF8FAFC);
  static const Color premiumPurple = Color(0xFF4A0072);

  @override
  void initState() {
    super.initState();
    _loadMahasiswaData();
    _loadTopik();
  }

  Future<void> _loadMahasiswaData() async {
    final user = FirebaseAuth.instance.currentUser;
    final nim = user?.email?.split('@')[0] ?? '';

    final doc =
        await FirebaseFirestore.instance.collection('mahasiswa').doc(nim).get();

    if (doc.exists) {
      setState(() {
        _nim = nim;
        _namaMahasiswa = doc.data()?['nama'] ?? 'Mahasiswa';
      });
    }
  }

  Future<void> _loadTopik() async {
    setState(() => _isLoading = true);

    final doc = await FirebaseFirestore.instance
        .collection('mata_kuliah')
        .doc(widget.mataKuliahId)
        .get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final List<dynamic> topik = data['topik'] ?? _defaultTopik;
      _topikList = topik.asMap().entries.map((entry) {
        return {
          'index': entry.key,
          'judul': entry.value,
          'nomor': entry.key + 1,
        };
      }).toList();
    } else {
      _topikList = _defaultTopik.asMap().entries.map((entry) {
        return {
          'index': entry.key,
          'judul': entry.value,
          'nomor': entry.key + 1,
        };
      }).toList();
    }

    setState(() => _isLoading = false);

    if (widget.initialTopikId != null && mounted) {
      final int topikIndex = int.tryParse(widget.initialTopikId!) ?? -1;
      if (topikIndex >= 0 && topikIndex < _topikList.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openTopikDetail(_topikList[topikIndex],
              initialTab: widget.initialTab);
        });
      }
    }
  }

  void _openTopikDetail(Map<String, dynamic> topik, {String? initialTab}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MahasiswaTopikDetailScreen(
          mataKuliahId: widget.mataKuliahId,
          mataKuliahNama: widget.mataKuliahNama,
          topikId: topik['index'].toString(),
          topikJudul: topik['judul'],
          topikNomor: topik['nomor'],
          nim: _nim!,
          namaMahasiswa: _namaMahasiswa!,
          initialTab: initialTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 20, color: textDark),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.mataKuliahNama,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.mataKuliahKode}  •  ${widget.dosenNama}',
                style: const TextStyle(
                  fontSize: 11,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: premiumPurple))
            : ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                physics: const BouncingScrollPhysics(),
                itemCount: _topikList.length,
                itemBuilder: (context, index) {
                  final topik = _topikList[index];
                  final isLast = index == _topikList.length - 1;

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- SIDE TIMELINE LINE ---
                        Column(
                          children: [
                            Container(
                              height: 32,
                              width: 32,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: premiumPurple, width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: premiumPurple.withOpacity(0.15),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  )
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '${topik['nomor']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: premiumPurple,
                                  ),
                                ),
                              ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  color: premiumPurple.withOpacity(0.15),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),

                        // --- BENTO BUBBLE CONTENT CARD ---
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 18),
                            child: GestureDetector(
                              onTap: () => _openTopikDetail(topik),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0), width: 1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0F172A)
                                          .withOpacity(0.04),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // Ikon Emoticon Indikator Tipe Sesi
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: index % 2 == 0
                                            ? const Color(0xFFEEF2FF)
                                            : const Color(0xFFFFF7ED),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        index % 2 == 0
                                            ? Icons.menu_book_rounded
                                            : Icons.video_camera_front_rounded,
                                        size: 22,
                                        color: index % 2 == 0
                                            ? const Color(0xFF4F46E5)
                                            : const Color(0xFFEA580C),
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    // Konten Teks Deskripsi
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'PERTEMUAN ${topik['nomor']}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: premiumPurple,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            topik['judul'],
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: textDark,
                                              letterSpacing: -0.2,
                                              height: 1.3,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 10),
                                          _buildStatusIndicators(
                                              topik['index'].toString()),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.arrow_forward_ios_rounded,
                                        size: 14, color: Color(0xFF94A3B8)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildStatusIndicators(String topikId) {
    return FutureBuilder<List<QuerySnapshot>>(
      future: Future.wait([
        FirebaseFirestore.instance
            .collection('absensi_sesi')
            .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
            .where('topik_id', isEqualTo: topikId)
            .get(),
        FirebaseFirestore.instance
            .collection('tugas')
            .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
            .where('topik_id', isEqualTo: topikId)
            .get(),
        FirebaseFirestore.instance
            .collection('materi')
            .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
            .where('topik_id', isEqualTo: topikId)
            .get(),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 20);
        }

        final hasAbsensi = snapshot.data![0].docs.isNotEmpty;
        final hasTugas = snapshot.data![1].docs.isNotEmpty;
        final hasMateri = snapshot.data![2].docs.isNotEmpty;

        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (hasAbsensi)
              _buildStatusChip(
                  'Absen', Icons.fingerprint_rounded, const Color(0xFF10B981)),
            if (hasTugas)
              _buildStatusChip(
                  'Tugas', Icons.task_rounded, const Color(0xFFF59E0B)),
            if (hasMateri)
              _buildStatusChip(
                  'Materi', Icons.folder_copy_rounded, const Color(0xFF3B82F6)),
            if (!hasAbsensi && !hasTugas && !hasMateri)
              Text(
                'Belum ada konten aktif',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[400],
                    fontWeight: FontWeight.w500),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatusChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 10, color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// LAYER TAMPILAN INTERIOR HALAMAN TOPIK DETAIL SCREEN
// =============================================================================
class MahasiswaTopikDetailScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final int topikNomor;
  final String nim;
  final String namaMahasiswa;
  final String? initialTab;

  const MahasiswaTopikDetailScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.topikNomor,
    required this.nim,
    required this.namaMahasiswa,
    this.initialTab,
  });

  @override
  State<MahasiswaTopikDetailScreen> createState() =>
      _MahasiswaTopikDetailScreenState();
}

class _MahasiswaTopikDetailScreenState extends State<MahasiswaTopikDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late int _initialIndex;

  @override
  void initState() {
    super.initState();
    _initialIndex = _getTabIndex(widget.initialTab);
    _tabController =
        TabController(length: 3, vsync: this, initialIndex: _initialIndex);
  }

  int _getTabIndex(String? tab) {
    switch (tab) {
      case 'absensi':
        return 0;
      case 'tugas':
        return 1;
      case 'materi':
        return 2;
      default:
        return 0;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomBackground(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 20, color: Color(0xFF0F172A)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.topikJudul,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A)),
              ),
              Text(
                widget.mataKuliahNama,
                style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(
                  icon: Icon(Icons.fingerprint_rounded, size: 20),
                  text: 'Absensi'),
              Tab(icon: Icon(Icons.task_rounded, size: 20), text: 'Tugas'),
              Tab(
                  icon: Icon(Icons.folder_copy_rounded, size: 20),
                  text: 'Materi'),
            ],
            indicatorColor: AppTheme.deepPurple,
            labelColor: AppTheme.deepPurple,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelColor: const Color(0xFF94A3B8),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            MahasiswaTopikAbsensiScreen(
              mataKuliahId: widget.mataKuliahId,
              mataKuliahNama: widget.mataKuliahNama,
              topikId: widget.topikId,
              topikJudul: widget.topikJudul,
              nim: widget.nim,
              namaMahasiswa: widget.namaMahasiswa,
            ),
            MahasiswaTopikTugasScreen(
              mataKuliahId: widget.mataKuliahId,
              mataKuliahNama: widget.mataKuliahNama,
              topikId: widget.topikId,
              topikJudul: widget.topikJudul,
              nim: widget.nim,
              namaMahasiswa: widget.namaMahasiswa,
            ),
            MahasiswaTopikMateriScreen(
              mataKuliahId: widget.mataKuliahId,
              mataKuliahNama: widget.mataKuliahNama,
              topikId: widget.topikId,
              topikJudul: widget.topikJudul,
            ),
          ],
        ),
      ),
    );
  }
}

// ============ MAHASISWA TOPIK ABSENSI SCREEN ============
class MahasiswaTopikAbsensiScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final String nim;
  final String namaMahasiswa;

  const MahasiswaTopikAbsensiScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.nim,
    required this.namaMahasiswa,
  });

  @override
  State<MahasiswaTopikAbsensiScreen> createState() =>
      _MahasiswaTopikAbsensiScreenState();
}

class _MahasiswaTopikAbsensiScreenState
    extends State<MahasiswaTopikAbsensiScreen> {
  String _selectedStatus = 'Hadir';
  final List<String> _statusOptions = ['Hadir', 'Izin', 'Sakit', 'Terlambat'];
  bool _isLoading = false;
  Map<String, dynamic>? _sesiAbsensi;
  bool _sudahAbsen = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('absensi_sesi')
        .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
        .where('topik_id', isEqualTo: widget.topikId)
        .get();

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        _sesiAbsensi = snapshot.docs.first.data();
        _sesiAbsensi!['id'] = snapshot.docs.first.id;
      });

      final absenSnapshot = await FirebaseFirestore.instance
          .collection('absensi_mahasiswa')
          .where('nim', isEqualTo: widget.nim)
          .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
          .where('topik_id', isEqualTo: widget.topikId)
          .get();

      setState(() {
        _sudahAbsen = absenSnapshot.docs.isNotEmpty;
      });
    }
  }

  Future<void> _submitAbsensi() async {
    if (_sesiAbsensi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Belum ada sesi absensi yang dibuka dosen'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('absensi_mahasiswa').add({
        'nim': widget.nim,
        'nama_mahasiswa': widget.namaMahasiswa,
        'mata_kuliah_id': widget.mataKuliahId,
        'mata_kuliah_nama': widget.mataKuliahNama,
        'topik_id': widget.topikId,
        'topik_judul': widget.topikJudul,
        'sesi_id': _sesiAbsensi!['id'],
        'status': _selectedStatus,
        'waktu_absen': Timestamp.now(),
      });

      final mataKuliahDoc = await FirebaseFirestore.instance
          .collection('mata_kuliah')
          .doc(widget.mataKuliahId)
          .get();

      if (mataKuliahDoc.exists) {
        final dosenNip = mataKuliahDoc.data()?['dosen_nip'] as String?;

        if (dosenNip != null && dosenNip.isNotEmpty) {
          await NotificationService.sendToDosen(
            dosenNip: dosenNip,
            judul: '✅ Mahasiswa Mengisi Absensi',
            pesan:
                '${widget.namaMahasiswa} (${widget.nim}) telah mengisi absensi untuk mata kuliah "${widget.mataKuliahNama}" topik "${widget.topikJudul}" dengan status $_selectedStatus.',
            type: 'absensi',
            mataKuliahId: widget.mataKuliahId,
            mataKuliahNama: widget.mataKuliahNama,
            topikId: widget.topikId,
            topikJudul: widget.topikJudul,
            nim: widget.nim,
            namaMahasiswa: widget.namaMahasiswa,
          );
        }
      }

      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Column(
              children: [
                Icon(Icons.check_circle_rounded,
                    color: Color(0xFF10B981), size: 56),
                SizedBox(height: 14),
                Text(
                  'Absensi Berhasil!',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      fontSize: 20),
                ),
              ],
            ),
            content: Text(
              'Anda berhasil terekam dengan status "$_selectedStatus" pada ${widget.topikJudul}.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B), height: 1.4),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Selesai',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      }

      setState(() => _sudahAbsen = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Gagal: $e'), backgroundColor: Colors.red),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (_sesiAbsensi == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.gpp_maybe_rounded,
                        size: 52, color: Color(0xFFF59E0B)),
                    SizedBox(height: 14),
                    Text(
                      'Sesi Belum Tersedia',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF0F172A)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Dosen belum mengaktifkan absensi kelas.',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    ),
                  ],
                ),
              )
            else if (_sudahAbsen)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.verified_rounded,
                        size: 56, color: Color(0xFF10B981)),
                    const SizedBox(height: 14),
                    const Text(
                      'Absensi Selesai dilakukan',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF065F46)),
                    ),
                    const SizedBox(height: 6),
                    const Text('Kehadiran Anda sudah tersimpan dengan aman.',
                        style:
                            TextStyle(color: Color(0xFF047857), fontSize: 12)),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Kembali ke Daftar'),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 14,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.lock_open_rounded,
                              color: AppTheme.deepPurple, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_sesiAbsensi!['judul'] ?? widget.topikJudul,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: Color(0xFF0F172A))),
                              const SizedBox(height: 2),
                              Text(
                                  '📅 ${_sesiAbsensi!['tanggal']}  |  ⏰ ${_sesiAbsensi!['jam_mulai']} - ${_sesiAbsensi!['jam_selesai']}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: Color(0xFFF1F5F9)),
                    ),
                    const Text('Pilih Status Kehadiran Anda:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                            fontSize: 13)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _statusOptions.map((status) {
                          final isSelected = _selectedStatus == status;
                          return ChoiceChip(
                            label: Text(status),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedStatus = status);
                              }
                            },
                            selectedColor: AppTheme.deepPurple,
                            backgroundColor: const Color(0xFFF1F5F9),
                            disabledColor: Colors.transparent,
                            side: BorderSide.none,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF475569),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Konfirmasi Kehadiran',
                      onPressed: _submitAbsensi,
                      isLoading: _isLoading,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============ MAHASISWA TOPIK TUGAS SCREEN ============
class MahasiswaTopikTugasScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final String nim;
  final String namaMahasiswa;

  const MahasiswaTopikTugasScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.nim,
    required this.namaMahasiswa,
  });

  @override
  State<MahasiswaTopikTugasScreen> createState() =>
      _MahasiswaTopikTugasScreenState();
}

class _MahasiswaTopikTugasScreenState extends State<MahasiswaTopikTugasScreen> {
  List<Map<String, dynamic>> _tugasList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTugas();
  }

  Future<void> _loadTugas() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tugas')
        .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
        .where('topik_id', isEqualTo: widget.topikId)
        .get();

    setState(() {
      _tugasList = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'judul': data['judul'],
          'deskripsi': data['deskripsi'],
          'deadline': data['deadline'],
          'file_url': data['file_url'],
          'file_name': data['file_name'],
        };
      }).toList();
      _isLoading = false;
    });
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch $urlString');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka file'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.deepPurple));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (_tugasList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.assignment_turned_in_rounded,
                      size: 48, color: Color(0xFF94A3B8)),
                  SizedBox(height: 12),
                  Text('Tidak Ada Tugas',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A))),
                  Text('Santai! Belum ada tugas terunggah di pertemuan ini.',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _tugasList.length,
              itemBuilder: (context, index) {
                final tugas = _tugasList[index];
                final deadline = (tugas['deadline'] as Timestamp).toDate();
                final isOverdue = deadline.isBefore(DateTime.now());

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 3))
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        backgroundColor: Colors.white,
                        collapsedBackgroundColor: Colors.white,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isOverdue
                                ? const Color(0xFFFEF2F2)
                                : const Color(0xFFFFF7ED),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.assignment_rounded,
                              color: isOverdue
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFFF59E0B),
                              size: 22),
                        ),
                        title: Text(
                          tugas['judul'],
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: isOverdue
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        subtitle: Text(
                          'Batas: ${deadline.day}/${deadline.month}/${deadline.year}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500),
                        ),
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(color: Color(0xFFF1F5F9)),
                                const SizedBox(height: 8),
                                if (tugas['deskripsi'] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(
                                      tugas['deskripsi'],
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF475569),
                                          height: 1.4),
                                    ),
                                  ),
                                Row(
                                  children: [
                                    if (tugas['file_url'] != null &&
                                        tugas['file_url'] != '') ...[
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            _launchUrl(tugas['file_url']),
                                        icon: const Icon(
                                            Icons.file_download_rounded,
                                            size: 16),
                                        label: const Text('Unduh Soal',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFEFF6FF),
                                          foregroundColor:
                                              const Color(0xFF2563EB),
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 10),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content: Text(
                                                    'Fitur upload jawaban akan segera hadir')),
                                          );
                                        },
                                        icon: const Icon(
                                            Icons.cloud_upload_rounded,
                                            size: 16),
                                        label: const Text('Kumpulkan',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF10B981),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ============ MAHASISWA TOPIK MATERI SCREEN ============
class MahasiswaTopikMateriScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;

  const MahasiswaTopikMateriScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
  });

  @override
  State<MahasiswaTopikMateriScreen> createState() =>
      _MahasiswaTopikMateriScreenState();
}

class _MahasiswaTopikMateriScreenState
    extends State<MahasiswaTopikMateriScreen> {
  List<Map<String, dynamic>> _materiList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMateri();
  }

  Future<void> _loadMateri() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('materi')
        .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
        .where('topik_id', isEqualTo: widget.topikId)
        .get();

    setState(() {
      _materiList = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'judul': data['judul'],
          'deskripsi': data['deskripsi'],
          'file_url': data['file_url'],
          'file_name': data['file_name'],
        };
      }).toList();
      _isLoading = false;
    });
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch $urlString');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka file'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.deepPurple));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (_materiList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.folder_off_rounded,
                      size: 48, color: Color(0xFF94A3B8)),
                  SizedBox(height: 12),
                  Text('Materi Kosong',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A))),
                  Text('Dosen belum mengunggah berkas bacaan.',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _materiList.length,
              itemBuilder: (context, index) {
                final materi = _materiList[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0xFF0F172A).withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: CustomCard(
                    onTap: () {
                      if (materi['file_url'] != null &&
                          materi['file_url'] != '') {
                        _launchUrl(materi['file_url']);
                      }
                    },
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.picture_as_pdf_rounded,
                            color: Color(0xFF0284C7), size: 22),
                      ),
                      title: Text(
                        materi['judul'],
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF0F172A)),
                      ),
                      subtitle: Text(
                        materi['deskripsi'] ??
                            'Unduh lampiran materi perkuliahan.',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      trailing:  Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                        child: Icon(Icons.file_download_rounded,
                            color: Color(0xFF475569), size: 18),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
