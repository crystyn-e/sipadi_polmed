import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';
import '../../../widgets/custom_background.dart';
import 'detail_kursus.dart';

class DosenNotifikasiScreen extends StatefulWidget {
  const DosenNotifikasiScreen({super.key});

  @override
  State<DosenNotifikasiScreen> createState() => _DosenNotifikasiScreenState();
}

class _DosenNotifikasiScreenState extends State<DosenNotifikasiScreen> {
  Future<void> _markAsRead(String notifId) async {
    await FirebaseFirestore.instance
        .collection('notifikasi_dosen')
        .doc(notifId)
        .update({'dibaca': true});
    setState(() {});
  }

  Future<void> _deleteNotifikasi(String notifId) async {
    await FirebaseFirestore.instance
        .collection('notifikasi_dosen')
        .doc(notifId)
        .delete();
    setState(() {});
  }

  Future<void> _deleteAllNotifikasi() async {
    final user = FirebaseAuth.instance.currentUser;
    String nip = user?.email?.split('@')[0] ?? '';

    final snapshot = await FirebaseFirestore.instance
        .collection('notifikasi_dosen')
        .where('dosen_nip', isEqualTo: nip)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi dihapus'),
        backgroundColor: Colors.green,
      ),
    );
    setState(() {});
  }

  void _openNotifikasi(Map<String, dynamic> data) async {
    final String mataKuliahId = data['mata_kuliah_id'];
    final String mataKuliahNama = data['mata_kuliah_nama'];
    final String topikId = data['topik_id'] ?? '0';
    final String type = data['type']; // 'absensi', 'tugas', 'materi'

    // Tandai sebagai sudah dibaca
    await _markAsRead(data['id']);

    // Dapatkan data mata kuliah
    final mataKuliahDoc = await FirebaseFirestore.instance
        .collection('mata_kuliah')
        .doc(mataKuliahId)
        .get();

    final String mataKuliahKode = mataKuliahDoc.data()?['kode'] ?? '';
    final String kelas = mataKuliahDoc.data()?['kelas'] ?? '';
    final String semester = mataKuliahDoc.data()?['semester']?.toString() ?? '';

    // Tentukan tab yang akan dibuka berdasarkan type
    String? initialTab;
    switch (type) {
      case 'absensi':
        initialTab = 'absensi';
        break;
      case 'tugas':
        initialTab = 'tugas';
        break;
      case 'materi':
        initialTab = 'materi';
        break;
      default:
        initialTab = null;
    }

    // Navigasi ke halaman detail kursus dengan topik dan tab yang dituju
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DosenDetailKursusScreen(
          mataKuliahId: mataKuliahId,
          mataKuliahNama: mataKuliahNama,
          mataKuliahKode: mataKuliahKode,
          kelas: kelas,
          semester: semester,
          initialTopikId: topikId,
          initialTab: initialTab,
        ),
      ),
    );
  }

  // Helper untuk menentukan warna ikon dan latar lingkaran berdasarkan tipe (gaya mahasiswa)
  Color _getTypeColor(String type) {
    switch (type) {
      case 'absensi':
        return const Color(0xFF10B981); // Hijau Emerald
      case 'tugas':
        return const Color(0xFFF59E0B); // Amber/Kuning
      case 'materi':
        return const Color(0xFF3B82F6); // Biru
      default:
        return AppTheme.mauve;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    String nip = user?.email?.split('@')[0] ?? '';

    return CustomBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Notifikasi Dosen',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.deepPurple,
          elevation: 0.5,
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    title: const Text('Hapus Semua'),
                    content: const Text(
                        'Apakah Anda yakin ingin menghapus semua notifikasi?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _deleteAllNotifikasi();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Hapus Semua'),
                      ),
                    ],
                  ),
                );
              },
              tooltip: 'Hapus Semua',
            ),
          ],
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notifikasi_dosen')
              .where('dosen_nip', isEqualTo: nip)
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off_outlined,
                        size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada notifikasi',
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            var notifikasi = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: notifikasi.length,
              itemBuilder: (context, index) {
                var data = notifikasi[index].data() as Map<String, dynamic>;
                bool sudahDibaca = data['dibaca'] ?? false;
                data['id'] = notifikasi[index].id;
                String type = data['type'] ?? '';

                IconData iconData;
                if (type == 'absensi') {
                  iconData = Icons.qr_code_scanner;
                } else if (type == 'tugas') {
                  iconData = Icons.assignment;
                } else if (type == 'materi') {
                  iconData = Icons.folder;
                } else {
                  iconData = Icons.notifications_active;
                }

                Color baseColor = _getTypeColor(type);

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _openNotifikasi(data),
                    onLongPress: () {
                      // Bottom sheet aksi seperti pada kode referensi mahasiswa jika ditekan lama
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (context) => SafeArea(
                          child: Wrap(
                            children: [
                              if (!sudahDibaca)
                                ListTile(
                                  leading: const Icon(Icons.mark_email_read,
                                      color: Colors.blue),
                                  title: const Text('Tandai Sudah Dibaca'),
                                  onTap: () {
                                    _markAsRead(data['id']);
                                    Navigator.pop(context);
                                  },
                                ),
                              ListTile(
                                leading: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                title: const Text('Hapus Notifikasi'),
                                onTap: () {
                                  _deleteNotifikasi(data['id']);
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: CustomCard(
                      // Mengubah latar belakang kontainer secara kondisional
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: sudahDibaca
                              ? Colors.white
                              : const Color(
                                  0xFFF5F3FF), // Latar ungu muda jika belum dibaca
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Lingkaran Ikon Dinamis
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: sudahDibaca
                                  ? Colors.grey.withOpacity(0.15)
                                  : baseColor.withOpacity(0.15),
                              child: Icon(
                                iconData,
                                color: sudahDibaca ? Colors.grey : baseColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Konten Teks
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['judul'] ?? 'Pengumuman',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: sudahDibaca
                                          ? FontWeight.w500
                                          : FontWeight.bold,
                                      color: sudahDibaca
                                          ? Colors.grey[700]
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data['pesan'] ?? '',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: sudahDibaca
                                          ? Colors.grey[500]
                                          : Colors.grey[800],
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Detail Informasi Tambahan (Metadata)
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 4,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.access_time,
                                              size: 12,
                                              color: Colors.grey[500]),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatDate(
                                                (data['createdAt'] as Timestamp)
                                                    .toDate()),
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[500]),
                                          ),
                                        ],
                                      ),
                                      if (data['nama_mahasiswa'] != null)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.person_outline,
                                                size: 12, color: Colors.blue),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${data['nama_mahasiswa']} (${data['nim']})',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.blue),
                                            ),
                                          ],
                                        ),
                                      if (data['topik_judul'] != null)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.tag,
                                                size: 12,
                                                color: AppTheme.mauve),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${data['topik_judul']}',
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color: AppTheme.mauve,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Indikator Belum Dibaca (Titik Ungu) / Menu Aksi Kecil
                            if (!sudahDibaca)
                              Container(
                                margin: const EdgeInsets.only(top: 4, left: 4),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppTheme.mauve,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
