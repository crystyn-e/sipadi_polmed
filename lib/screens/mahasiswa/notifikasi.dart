import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_background.dart';
import 'detail_kursus.dart';

class MahasiswaNotifikasiScreen extends StatefulWidget {
  const MahasiswaNotifikasiScreen({super.key});

  @override
  State<MahasiswaNotifikasiScreen> createState() =>
      _MahasiswaNotifikasiScreenState();
}

class _MahasiswaNotifikasiScreenState extends State<MahasiswaNotifikasiScreen> {
  // --- PREMIUM MINIMALIST COLOR PALETTE ---
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);
  static const Color bgWhitePure = Color(0xFFFFFFFF);

  Future<void> _markAsRead(String notifId) async {
    await FirebaseFirestore.instance
        .collection('notifikasi')
        .doc(notifId)
        .update({'dibaca': true});
    if (mounted) setState(() {});
  }

  Future<void> _deleteNotifikasi(String notifId) async {
    await FirebaseFirestore.instance
        .collection('notifikasi')
        .doc(notifId)
        .delete();
    if (mounted) setState(() {});
  }

  Future<void> _deleteAllNotifikasi() async {
    final user = FirebaseAuth.instance.currentUser;
    String nim = user?.email?.split('@')[0] ?? '';

    final snapshot = await FirebaseFirestore.instance
        .collection('notifikasi')
        .where('nim', isEqualTo: nim)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua notifikasi berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {});
    }
  }

  Future<void> _openNotifikasi(Map<String, dynamic> data) async {
    final String mataKuliahId = data['mata_kuliah_id'];
    final String mataKuliahNama = data['mata_kuliah_nama'];
    final String topikId = data['topik_id'] ?? '0';
    final String type = data['type'];

    await _markAsRead(data['id']);

    final mataKuliahDoc = await FirebaseFirestore.instance
        .collection('mata_kuliah')
        .doc(mataKuliahId)
        .get();

    final mataKuliahKode = mataKuliahDoc.data()?['kode'] ?? '';
    final dosenNama = mataKuliahDoc.data()?['dosen_nama'] ?? 'Dosen';

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MahasiswaDetailKursusScreen(
            mataKuliahId: mataKuliahId,
            mataKuliahNama: mataKuliahNama,
            mataKuliahKode: mataKuliahKode,
            dosenNama: dosenNama,
            initialTopikId: topikId,
            initialTab: type,
          ),
        ),
      );
    }
  }

  void _showActionBottomSheet(String id, bool sudahDibaca) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                if (!sudahDibaca)
                  ListTile(
                    leading: const Icon(Icons.mark_email_read_outlined,
                        color: AppTheme.deepPurple),
                    title: const Text('Tandai Sudah Dibaca',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    onTap: () {
                      Navigator.pop(context);
                      _markAsRead(id);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent),
                  title: const Text('Hapus Notifikasi',
                      style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteNotifikasi(id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    String nim = user?.email?.split('@')[0] ?? '';
    final Color brandPurple = AppTheme.deepPurple;

    return CustomBackground(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifikasi')
            .where('nim', isEqualTo: nim)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          int unreadCount = 0;
          if (snapshot.hasData) {
            unreadCount = snapshot.data!.docs
                .where((d) => !(d.data() as Map<String, dynamic>)['dibaca'])
                .length;
          }

          return Scaffold(
            backgroundColor: Colors
                .transparent, // Agar background kustom Anda tetap terlihat

            // =======================================================
            // 1. APP BAR RAPI - DIJAMIN TENGAH & ICON DI KANAN
            // =======================================================
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true, // Memaksa judul berada di tengah-tengah layar

              // Wadah judul + sub-judul informasi
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Notifikasi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    unreadCount > 0
                        ? '$unreadCount pemberitahuan baru'
                        : 'Semua kabar sudah dibaca',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textMuted,
                    ),
                  ),
                ],
              ),

              // Menempatkan tombol hapus semua di sisi kanan dengan rapi
              actions: [
                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: IconButton(
                      icon: const Icon(Icons.delete_sweep_outlined,
                          color: textMuted, size: 24),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            title: const Text('Hapus Semua',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            content: const Text(
                                'Apakah Anda yakin ingin menghapus seluruh riwayat notifikasi Anda?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Batal',
                                    style: TextStyle(color: textMuted)),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  _deleteAllNotifikasi();
                                  Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Ya, Hapus',
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                      },
                      tooltip: 'Hapus Semua Notifikasi',
                    ),
                  ),
              ],
            ),

            // =======================================================
            // 2. DAFTAR NOTIFIKASI
            // =======================================================
            body: Builder(
              builder: (context) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(
                          color: brandPurple, strokeWidth: 2));
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Terjadi kesalahan: ${snapshot.error}',
                          style: const TextStyle(color: textMuted)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                var notifikasi = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: notifikasi.length,
                  itemBuilder: (context, index) {
                    var doc = notifikasi[index];
                    var data = doc.data() as Map<String, dynamic>;
                    bool sudahDibaca = data['dibaca'] ?? false;
                    data['id'] = doc.id;

                    IconData iconData;
                    Color categoryColor;
                    if (data['type'] == 'absensi') {
                      iconData = Icons.qr_code_scanner_rounded;
                      categoryColor = const Color(0xFF10B981);
                    } else if (data['type'] == 'tugas') {
                      iconData = Icons.assignment_outlined;
                      categoryColor = const Color(0xFFF59E0B);
                    } else if (data['type'] == 'materi') {
                      iconData = Icons.folder_open_rounded;
                      categoryColor = const Color(0xFF3B82F6);
                    } else {
                      iconData = Icons.notifications_none_rounded;
                      categoryColor = brandPurple;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: sudahDibaca
                            ? const Color(0xFFF8FAFC)
                            : const Color(0xFFF5F3FF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: sudahDibaca
                              ? const Color(0xFFE2E8F0)
                              : brandPurple.withOpacity(0.12),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _openNotifikasi(data),
                            onLongPress: () =>
                                _showActionBottomSheet(data['id'], sudahDibaca),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: categoryColor.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(iconData,
                                        size: 22, color: categoryColor),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                data['judul'] ?? 'Pengumuman',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: sudahDibaca
                                                      ? FontWeight.w600
                                                      : FontWeight.w800,
                                                  color: sudahDibaca
                                                      ? textDark
                                                          .withOpacity(0.8)
                                                      : textDark,
                                                ),
                                              ),
                                            ),
                                            if (!sudahDibaca)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                margin: const EdgeInsets.only(
                                                    left: 8),
                                                decoration: BoxDecoration(
                                                  color: brandPurple,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          data['pesan'] ?? '',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: sudahDibaca
                                                ? textMuted
                                                : textDark.withOpacity(0.8),
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Icon(Icons.schedule_rounded,
                                                size: 12, color: textLight),
                                            const SizedBox(width: 4),
                                            Text(
                                              _formatDate((data['createdAt']
                                                      as Timestamp)
                                                  .toDate()),
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: textLight,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                            if (data['topik_judul'] !=
                                                null) ...[
                                              Container(
                                                width: 3,
                                                height: 3,
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8),
                                                decoration: const BoxDecoration(
                                                    color: textLight,
                                                    shape: BoxShape.circle),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  '${data['topik_judul']}',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      color: brandPurple
                                                          .withOpacity(0.8),
                                                      fontWeight:
                                                          FontWeight.w600),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ]
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final Color brandPurple = AppTheme.deepPurple;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: brandPurple.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.notifications_off_outlined,
                  size: 50, color: brandPurple.withOpacity(0.4)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Kotak Masuk Kosong',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: textDark),
            ),
            const SizedBox(height: 8),
            const Text(
              'Anda tidak memiliki pemberitahuan akademis baru saat ini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: textMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
