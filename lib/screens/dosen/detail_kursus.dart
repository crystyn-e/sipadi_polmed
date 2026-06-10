import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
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

class DosenDetailKursusScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String mataKuliahKode;
  final String kelas;
  final String semester;
  final String? initialTopikId;
  final String? initialTab;

  const DosenDetailKursusScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.mataKuliahKode,
    required this.kelas,
    required this.semester,
    this.initialTopikId,
    this.initialTab,
  });

  @override
  State<DosenDetailKursusScreen> createState() =>
      _DosenDetailKursusScreenState();
}

class _DosenDetailKursusScreenState extends State<DosenDetailKursusScreen> {
  List<Map<String, dynamic>> _topikList = [];
  bool _isLoading = true;

  final List<String> _defaultTopik =
      List.generate(16, (index) => 'Pertemuan ${index + 1}');

  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color premiumPurple = Color(0xFF4A0072);

  @override
  void initState() {
    super.initState();
    _loadTopik();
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

  Future<void> _saveTopikToFirestore() async {
    final topikJudulList = _topikList.map((t) => t['judul'] as String).toList();
    await FirebaseFirestore.instance
        .collection('mata_kuliah')
        .doc(widget.mataKuliahId)
        .set({
      'topik': topikJudulList,
    }, SetOptions(merge: true));
  }

  Future<void> _editTopik(int index, String judulLama) async {
    final controller = TextEditingController(text: judulLama);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Nama Topik',
            style: TextStyle(fontWeight: FontWeight.bold, color: textDark)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
              labelText: 'Nama Topik', hintText: 'Masukkan nama topik baru'),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal', style: TextStyle(color: textMuted))),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: premiumPurple),
              child:
                  const Text('Simpan', style: TextStyle(color: Colors.white))),
        ],
      ),
    );

    if (result == true && controller.text.isNotEmpty) {
      setState(() {
        _topikList[index]['judul'] = controller.text;
      });
      await _saveTopikToFirestore();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Topik berhasil diupdate'),
            backgroundColor: Colors.green),
      );
    }
  }

  void _openTopikDetail(Map<String, dynamic> topik, {String? initialTab}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TopikDetailScreen(
          mataKuliahId: widget.mataKuliahId,
          mataKuliahNama: widget.mataKuliahNama,
          topikId: topik['index'].toString(),
          topikJudul: topik['judul'],
          topikNomor: topik['nomor'],
          kelas: widget.kelas,
          initialTab: initialTab,
        ),
      ),
    ).then((_) => _loadTopik());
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
                '${widget.mataKuliahKode}  •  Kelas ${widget.kelas}  •  Sem ${widget.semester}',
                style: const TextStyle(
                  fontSize: 11,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: textDark),
              onPressed: _loadTopik,
              tooltip: 'Refresh',
            ),
          ],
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
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 18),
                            child: GestureDetector(
                              onTap: () => _openTopikDetail(topik),
                              onLongPress: () =>
                                  _editTopik(topik['index'], topik['judul']),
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
                                          const SizedBox(height: 12),
                                          _buildStatusIndicators(
                                              topik['index'].toString()),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 5),
                                          decoration: BoxDecoration(
                                            color:
                                                premiumPurple.withOpacity(0.08),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.edit_rounded,
                                                  size: 11,
                                                  color: premiumPurple),
                                              SizedBox(width: 4),
                                              Text('Edit',
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      color: premiumPurple,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 14,
                                            color: Color(0xFF94A3B8)),
                                      ],
                                    ),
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
              _buildStatusChip('Sesi Absen', Icons.fingerprint_rounded,
                  const Color(0xFF10B981)),
            if (hasTugas)
              _buildStatusChip(
                  'Tugas', Icons.task_rounded, const Color(0xFFF59E0B)),
            if (hasMateri)
              _buildStatusChip(
                  'Materi', Icons.folder_copy_rounded, const Color(0xFF3B82F6)),
            if (!hasAbsensi && !hasTugas && !hasMateri)
              Text(
                'Belum ada aktivitas tersemat',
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

// ============ HALAMAN DETAIL TOPIK (INTERIOR TABS) ============
class TopikDetailScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final int topikNomor;
  final String kelas;
  final String? initialTab;

  const TopikDetailScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.topikNomor,
    required this.kelas,
    this.initialTab,
  });

  @override
  State<TopikDetailScreen> createState() => _TopikDetailScreenState();
}

class _TopikDetailScreenState extends State<TopikDetailScreen>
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
            indicatorColor: const Color(0xFF4A0072),
            labelColor: const Color(0xFF4A0072),
            labelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelColor: const Color(0xFF94A3B8),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            TopikAbsensiScreen(
              mataKuliahId: widget.mataKuliahId,
              mataKuliahNama: widget.mataKuliahNama,
              topikId: widget.topikId,
              topikJudul: widget.topikJudul,
              kelas: widget.kelas,
            ),
            TopikTugasScreen(
              mataKuliahId: widget.mataKuliahId,
              mataKuliahNama: widget.mataKuliahNama,
              topikId: widget.topikId,
              topikJudul: widget.topikJudul,
              kelas: widget.kelas,
            ),
            TopikMateriScreen(
              mataKuliahId: widget.mataKuliahId,
              mataKuliahNama: widget.mataKuliahNama,
              topikId: widget.topikId,
              topikJudul: widget.topikJudul,
              kelas: widget.kelas,
            ),
          ],
        ),
      ),
    );
  }
}

// ============ ABSENSI PER TOPIK SCREEN ============
class TopikAbsensiScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final String kelas;

  const TopikAbsensiScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.kelas,
  });

  @override
  State<TopikAbsensiScreen> createState() => _TopikAbsensiScreenState();
}

class _TopikAbsensiScreenState extends State<TopikAbsensiScreen> {
  Map<String, dynamic>? _sesiAbsensi;
  List<Map<String, dynamic>> _rekapAbsensi = [];
  bool _isLoadingRekap = false;

  static const Color premiumPurple = Color(0xFF4A0072);

  @override
  void initState() {
    super.initState();
    _loadSesiAbsensi();
  }

  Future<void> _loadSesiAbsensi() async {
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
    } else {
      setState(() {
        _sesiAbsensi = null;
      });
    }
    await _loadRekapAbsensi();
  }

  Future<void> _loadRekapAbsensi() async {
    setState(() => _isLoadingRekap = true);
    try {
      final mahasiswaSnapshot = await FirebaseFirestore.instance
          .collection('mahasiswa')
          .where('kelas', isEqualTo: widget.kelas)
          .get();

      final absensiSnapshot = await FirebaseFirestore.instance
          .collection('absensi_mahasiswa')
          .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
          .where('topik_id', isEqualTo: widget.topikId)
          .get();

      final Map<String, Map<String, dynamic>> absensiMap = {};
      for (var doc in absensiSnapshot.docs) {
        final data = doc.data();
        absensiMap[data['nim']] = {
          'id': doc.id,
          'status': data['status'],
          'waktu_absen': data['waktu_absen'],
        };
      }

      final List<Map<String, dynamic>> rekap = [];
      for (var doc in mahasiswaSnapshot.docs) {
        final mahasiswa = doc.data();
        final nim = mahasiswa['nim'];
        final absensi = absensiMap[nim];

        rekap.add({
          'nim': nim,
          'nama_mahasiswa': mahasiswa['nama'],
          'status': absensi?['status'] ?? 'Belum Absen',
          'waktu_absen': absensi?['waktu_absen'],
          'absensi_id': absensi?['id'],
        });
      }

      rekap.sort((a, b) => a['nama_mahasiswa'].compareTo(b['nama_mahasiswa']));
      setState(() {
        _rekapAbsensi = rekap;
        _isLoadingRekap = false;
      });
    } catch (e) {
      setState(() => _isLoadingRekap = false);
    }
  }

  Future<void> _sendNotifikasiKeMahasiswa(
      String judul, String pesan, String type) async {
    if (widget.kelas.isNotEmpty) {
      await NotificationService.sendToAllMahasiswaInClass(
        kelas: widget.kelas,
        judul: judul,
        pesan: pesan,
        type: type,
        mataKuliahId: widget.mataKuliahId,
        mataKuliahNama: widget.mataKuliahNama,
        topikId: widget.topikId,
        topikJudul: widget.topikJudul,
      );
    }
  }

  Future<void> _buatAtauEditSesi() async {
    final judulController = TextEditingController(
        text: _sesiAbsensi?['judul'] ?? 'Absensi ${widget.topikJudul}');

    DateTime selectedDate = DateTime.now();
    if (_sesiAbsensi != null && _sesiAbsensi!['tanggal'] != null) {
      try {
        selectedDate = DateTime.parse(_sesiAbsensi!['tanggal'].toString());
      } catch (_) {
        try {
          selectedDate = DateTime.parse(
              _sesiAbsensi!['tanggal'].toString().replaceAll('/', '-'));
        } catch (_) {}
      }
    }

    TimeOfDay startTime = _sesiAbsensi != null
        ? TimeOfDay(
            hour: int.parse(_sesiAbsensi!['jam_mulai'].split(':')[0]),
            minute: int.parse(_sesiAbsensi!['jam_mulai'].split(':')[1]),
          )
        : TimeOfDay.now();

    TimeOfDay endTime = _sesiAbsensi != null
        ? TimeOfDay(
            hour: int.parse(_sesiAbsensi!['jam_selesai'].split(':')[0]),
            minute: int.parse(_sesiAbsensi!['jam_selesai'].split(':')[1]),
          )
        : TimeOfDay.now().replacing(hour: (TimeOfDay.now().hour + 2) % 24);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Konfigurasi Sesi Absensi',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A))),
                  const SizedBox(height: 16),
                  TextField(
                    controller: judulController,
                    decoration: const InputDecoration(
                        labelText: 'Judul Sesi', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tanggal Sesi',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}'),
                    trailing: const Icon(Icons.calendar_today_rounded,
                        color: premiumPurple),
                    onTap: () async {
                      final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030));
                      if (date != null) {
                        setModalState(() => selectedDate = date);
                      }
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Jam Mulai',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold)),
                          subtitle: Text(startTime.format(context)),
                          trailing: const Icon(Icons.access_time_filled,
                              size: 18, color: Colors.green),
                          onTap: () async {
                            final time = await showTimePicker(
                                context: context, initialTime: startTime);
                            if (time != null) {
                              setModalState(() => startTime = time);
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Jam Selesai',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold)),
                          subtitle: Text(endTime.format(context)),
                          trailing: const Icon(Icons.access_time_filled,
                              size: 18, color: Colors.red),
                          onTap: () async {
                            final time = await showTimePicker(
                                context: context, initialTime: endTime);
                            if (time != null) {
                              setModalState(() => endTime = time);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    text: 'Simpan & Publikasikan Sesi',
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;
                      String nip = user?.email?.split('@')[0] ?? '';
                      String nama = user?.displayName ?? 'Dosen';

                      final data = {
                        'judul': judulController.text.trim(),
                        'mata_kuliah_id': widget.mataKuliahId,
                        'mata_kuliah_nama': widget.mataKuliahNama,
                        'topik_id': widget.topikId,
                        'topik_judul': widget.topikJudul,
                        'dosen_nip': nip,
                        'dosen_nama': nama,
                        'tanggal':
                            '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                        'jam_mulai':
                            '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
                        'jam_selesai':
                            '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
                        'waktu_dibuat': Timestamp.now(),
                      };

                      if (_sesiAbsensi != null) {
                        await FirebaseFirestore.instance
                            .collection('absensi_sesi')
                            .doc(_sesiAbsensi!['id'])
                            .update(data);
                      } else {
                        await FirebaseFirestore.instance
                            .collection('absensi_sesi')
                            .add(data);
                      }

                      await _sendNotifikasiKeMahasiswa(
                          '📢 Absensi Dibuka',
                          'Sesi absensi untuk ${widget.topikJudul} aktif.',
                          'absensi');
                      Navigator.pop(context);
                      _loadSesiAbsensi();
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteSesi() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Hapus Sesi'),
        content:
            const Text('Apakah Anda yakin ingin menghapus sesi absensi ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus')),
        ],
      ),
    );

    if (confirm == true && _sesiAbsensi != null) {
      await FirebaseFirestore.instance
          .collection('absensi_sesi')
          .doc(_sesiAbsensi!['id'])
          .delete();
      setState(() => _sesiAbsensi = null);
      await _loadRekapAbsensi();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: _sesiAbsensi == null
                      ? '+ Aktifkan Sesi Absensi'
                      : '✏️ Edit Batas Sesi',
                  onPressed: _buatAtauEditSesi,
                ),
              ),
              if (_sesiAbsensi != null) ...[
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.red),
                  onPressed: _deleteSesi,
                )
              ]
            ],
          ),
          const SizedBox(height: 16),
          if (_sesiAbsensi == null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0))),
              child: const Column(
                children: [
                  Icon(Icons.fingerprint_rounded,
                      size: 52, color: Color(0xFF94A3B8)),
                  SizedBox(height: 12),
                  Text('Sesi Absensi Belum Dibuat',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A))),
                ],
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded,
                      size: 36, color: Color(0xFF10B981)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_sesiAbsensi!['judul'] ?? 'Sesi Aktif',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF065F46))),
                        Text(
                            '⏰ Jam: ${_sesiAbsensi!['jam_mulai']} - ${_sesiAbsensi!['jam_selesai']} WIB',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF047857),
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Tabel Rekap Pendaftar Kehadiran',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: Color(0xFF0F172A))),
            const SizedBox(height: 12),
            if (_isLoadingRekap)
              const Center(
                  child: CircularProgressIndicator(color: premiumPurple))
            else
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0))),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: premiumPurple,
                      child: const Row(
                        children: [
                          Expanded(
                              flex: 2,
                              child: Text('NIM',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                          Expanded(
                              flex: 3,
                              child: Text('Nama Mahasiswa',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                          Expanded(
                              flex: 2,
                              child: Text('Status',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                  textAlign: TextAlign.center)),
                        ],
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _rekapAbsensi.length,
                      itemBuilder: (context, index) {
                        final item = _rekapAbsensi[index];
                        Color statusColor = item['status'] == 'Hadir'
                            ? Colors.green
                            : Colors.orange;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 14),
                          decoration: const BoxDecoration(
                              border: Border(
                                  bottom:
                                      BorderSide(color: Color(0xFFF1F5F9)))),
                          child: Row(
                            children: [
                              Expanded(
                                  flex: 2,
                                  child: Text(item['nim'],
                                      style: const TextStyle(fontSize: 12))),
                              Expanded(
                                  flex: 3,
                                  child: Text(item['nama_mahasiswa'],
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600))),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Text(item['status'],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: statusColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    )
                  ],
                ),
              )
          ]
        ],
      ),
    );
  }
}

// ============ TUGAS PER TOPIK SCREEN (PEMILIHAN FILE DIKEMBALIKAN AKTIF) ============
class TopikTugasScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final String kelas;

  const TopikTugasScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.kelas,
  });

  @override
  State<TopikTugasScreen> createState() => _TopikTugasScreenState();
}

class _TopikTugasScreenState extends State<TopikTugasScreen> {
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

  Future<void> _buatTugas() async {
    final judulController = TextEditingController();
    final deskripsiController = TextEditingController();
    DateTime deadline = DateTime.now().add(const Duration(days: 7));
    File? pickedFile;
    String fileName = '';
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rilis Tugas Baru',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                      controller: judulController,
                      decoration:
                          const InputDecoration(labelText: 'Judul Tugas')),
                  TextField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(
                          labelText: 'Deskripsi Instruksi')),
                  const SizedBox(height: 16),

                  // --- OPSI PEMILIHAN BERKAS TUGAS ---
                  const Text('Lampiran File Tugas (Opsional):',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B))),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final result = await FilePicker.platform
                          .pickFiles(type: FileType.any);
                      if (result != null && result.files.single.path != null) {
                        setModalState(() {
                          pickedFile = File(result.files.single.path!);
                          fileName = result.files.single.name;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.attach_file_rounded,
                              size: 18, color: Color(0xFF4A0072)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              fileName.isEmpty
                                  ? 'Pilih Berkas Tugas...'
                                  : fileName,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: fileName.isEmpty
                                      ? Colors.grey
                                      : Colors.black,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  isUploading
                      ? const Center(
                          child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                  color: Color(0xFF4A0072))))
                      : CustomButton(
                          text: 'Publish Tugas',
                          onPressed: () async {
                            if (judulController.text.isNotEmpty) {
                              setModalState(() => isUploading = true);
                              String fileUrl = '';

                              // PROSES UPLOAD BERKAS TUGAS KE FIREBASE STORAGE
                              if (pickedFile != null) {
                                try {
                                  final storageRef = FirebaseStorage.instance
                                      .ref()
                                      .child(
                                          'tugas/${DateTime.now().millisecondsSinceEpoch}_$fileName');
                                  final uploadTask =
                                      await storageRef.putFile(pickedFile!);
                                  fileUrl =
                                      await uploadTask.ref.getDownloadURL();
                                } catch (_) {}
                              }

                              await FirebaseFirestore.instance
                                  .collection('tugas')
                                  .add({
                                'judul': judulController.text.trim(),
                                'deskripsi': deskripsiController.text.trim(),
                                'mata_kuliah_id': widget.mataKuliahId,
                                'topik_id': widget.topikId,
                                'deadline': Timestamp.fromDate(deadline),
                                'file_url': fileUrl,
                                'file_name': fileName,
                              });

                              Navigator.pop(context);
                              _loadTugas();
                            }
                          },
                        ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CustomButton(text: '+ Unggah Tugas Baru', onPressed: _buatTugas),
          const SizedBox(height: 18),
          if (_tugasList.isEmpty)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('Belum ada penugasan terdaftar.')))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _tugasList.length,
              itemBuilder: (context, index) {
                final tugas = _tugasList[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0))),
                  child: ListTile(
                    leading: const Icon(Icons.assignment_rounded,
                        color: Colors.orange),
                    title: Text(tugas['judul'],
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(tugas['deskripsi'] ?? '', maxLines: 1),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_sweep_rounded,
                          color: Colors.redAccent),
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('tugas')
                            .doc(tugas['id'])
                            .delete();
                        _loadTugas();
                      },
                    ),
                  ),
                );
              },
            )
        ],
      ),
    );
  }
}

// ============ MATERI PER TOPIK SCREEN (PEMILIHAN FILE DIKEMBALIKAN AKTIF) ============
class TopikMateriScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String topikId;
  final String topikJudul;
  final String kelas;

  const TopikMateriScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.topikId,
    required this.topikJudul,
    required this.kelas,
  });

  @override
  State<TopikMateriScreen> createState() => _TopikMateriScreenState();
}

class _TopikMateriScreenState extends State<TopikMateriScreen> {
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
        };
      }).toList();
      _isLoading = false;
    });
  }

  Future<void> _uploadMateri() async {
    final judulController = TextEditingController();
    final deskripsiController = TextEditingController();
    File? pickedFile;
    String fileName = '';
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Unggah Berkas Referensi Materi',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                      controller: judulController,
                      decoration:
                          const InputDecoration(labelText: 'Judul Bahan Ajar')),
                  TextField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(
                          labelText: 'Keterangan Tambahan')),
                  const SizedBox(height: 16),

                  // --- OPSI PEMILIHAN BERKAS MATERI ---
                  const Text('Berkas Materi (Opsional):',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B))),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final result = await FilePicker.platform
                          .pickFiles(type: FileType.any);
                      if (result != null && result.files.single.path != null) {
                        setModalState(() {
                          pickedFile = File(result.files.single.path!);
                          fileName = result.files.single.name;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_rounded,
                              size: 18, color: Color(0xFF4A0072)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              fileName.isEmpty
                                  ? 'Pilih Berkas Pembelajaran...'
                                  : fileName,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: fileName.isEmpty
                                      ? Colors.grey
                                      : Colors.black,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  isUploading
                      ? const Center(
                          child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                  color: Color(0xFF4A0072))))
                      : CustomButton(
                          text: 'Simpan Materi',
                          onPressed: () async {
                            if (judulController.text.isNotEmpty) {
                              setModalState(() => isUploading = true);
                              String fileUrl = '';

                              // PROSES UPLOAD BERKAS MATERI KE FIREBASE STORAGE
                              if (pickedFile != null) {
                                try {
                                  final storageRef = FirebaseStorage.instance
                                      .ref()
                                      .child(
                                          'materi/${DateTime.now().millisecondsSinceEpoch}_$fileName');
                                  final uploadTask =
                                      await storageRef.putFile(pickedFile!);
                                  fileUrl =
                                      await uploadTask.ref.getDownloadURL();
                                } catch (_) {}
                              }

                              await FirebaseFirestore.instance
                                  .collection('materi')
                                  .add({
                                'judul': judulController.text.trim(),
                                'deskripsi': deskripsiController.text.trim(),
                                'mata_kuliah_id': widget.mataKuliahId,
                                'topik_id': widget.topikId,
                                'file_url': fileUrl,
                              });

                              Navigator.pop(context);
                              _loadMateri();
                            }
                          },
                        ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CustomButton(
              text: '+ Tambah File Pembelajaran', onPressed: _uploadMateri),
          const SizedBox(height: 18),
          if (_materiList.isEmpty)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('Belum ada materi pembelajaran terbit.')))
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
                      border: Border.all(color: const Color(0xFFE2E8F0))),
                  child: CustomCard(
                    onTap: () {
                      if (materi['file_url'] != null &&
                          materi['file_url'] != '') {
                        launchUrlString(materi['file_url'], context);
                      }
                    },
                    child: ListTile(
                      leading: const Icon(Icons.picture_as_pdf_rounded,
                          color: Colors.blue),
                      title: Text(materi['judul'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text(materi['deskripsi'] ?? '', maxLines: 1),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_forever_rounded,
                            color: Colors.red),
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('materi')
                              .doc(materi['id'])
                              .delete();
                          _loadMateri();
                        },
                      ),
                    ),
                  ),
                );
              },
            )
        ],
      ),
    );
  }
}
