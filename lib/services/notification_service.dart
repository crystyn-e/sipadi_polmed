import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  // Kirim notifikasi ke semua mahasiswa di kelas
  static Future<void> sendToAllMahasiswaInClass({
    required String kelas,
    required String judul,
    required String pesan,
    required String type,
    required String mataKuliahId,
    required String mataKuliahNama,
    String? topikId,
    String? topikJudul,
  }) async {
    final firestore = FirebaseFirestore.instance;

    try {
      final mahasiswaSnapshot = await firestore
          .collection('mahasiswa')
          .where('kelas', isEqualTo: kelas)
          .get();

      if (mahasiswaSnapshot.docs.isEmpty) return;

      final batch = firestore.batch();
      for (var doc in mahasiswaSnapshot.docs) {
        final nim = doc.id;
        final notifRef = firestore.collection('notifikasi').doc();
        batch.set(notifRef, {
          'nim': nim,
          'judul': judul,
          'pesan': pesan,
          'type': type,
          'mata_kuliah_id': mataKuliahId,
          'mata_kuliah_nama': mataKuliahNama,
          'topik_id': topikId,
          'topik_judul': topikJudul,
          'dibaca': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      print(
          '✅ Notifikasi dikirim ke ${mahasiswaSnapshot.docs.length} mahasiswa');
    } catch (e) {
      print('❌ Gagal kirim notifikasi: $e');
    }
  }

  // Kirim notifikasi ke dosen
  static Future<void> sendToDosen({
    required String dosenNip,
    required String judul,
    required String pesan,
    required String type,
    required String mataKuliahId,
    required String mataKuliahNama,
    String? topikId,
    String? topikJudul,
    String? nim,
    String? namaMahasiswa,
  }) async {
    final firestore = FirebaseFirestore.instance;

    try {
      await firestore.collection('notifikasi_dosen').add({
        'dosen_nip': dosenNip,
        'nim': nim,
        'nama_mahasiswa': namaMahasiswa,
        'judul': judul,
        'pesan': pesan,
        'type': type,
        'mata_kuliah_id': mataKuliahId,
        'mata_kuliah_nama': mataKuliahNama,
        'topik_id': topikId,
        'topik_judul': topikJudul,
        'dibaca': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Notifikasi dikirim ke dosen: $dosenNip');
    } catch (e) {
      print('❌ Gagal kirim notifikasi ke dosen: $e');
    }
  }

  // Hitung jumlah notifikasi belum dibaca untuk mahasiswa
  static Stream<int> getUnreadCountMahasiswa(String nim) {
    return FirebaseFirestore.instance
        .collection('notifikasi')
        .where('nim', isEqualTo: nim)
        .where('dibaca', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Hitung jumlah notifikasi belum dibaca untuk dosen
  static Stream<int> getUnreadCountDosen(String nip) {
    return FirebaseFirestore.instance
        .collection('notifikasi_dosen')
        .where('dosen_nip', isEqualTo: nip)
        .where('dibaca', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Tandai semua notifikasi sebagai sudah dibaca untuk mahasiswa
  static Future<void> markAllAsReadMahasiswa(String nim) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('notifikasi')
        .where('nim', isEqualTo: nim)
        .where('dibaca', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'dibaca': true});
    }
    await batch.commit();
    print('✅ Semua notifikasi mahasiswa ditandai sudah dibaca');
  }

  // Tandai semua notifikasi sebagai sudah dibaca untuk dosen
  static Future<void> markAllAsReadDosen(String nip) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('notifikasi_dosen')
        .where('dosen_nip', isEqualTo: nip)
        .where('dibaca', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'dibaca': true});
    }
    await batch.commit();
    print('✅ Semua notifikasi dosen ditandai sudah dibaca');
  }
}
