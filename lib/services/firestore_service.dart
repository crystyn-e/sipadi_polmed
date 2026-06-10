import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ MAHASISWA ============
  Future<Map<String, dynamic>?> getMahasiswa(String nim) async {
    final doc = await _firestore.collection('mahasiswa').doc(nim).get();
    return doc.exists ? doc.data() : null;
  }

  // ============ MATA KULIAH ============
  Stream<QuerySnapshot> getMataKuliahByKelas(String kelas) {
    return _firestore
        .collection('mata_kuliah')
        .where('kelas', isEqualTo: kelas)
        .snapshots();
  }

  // ============ ABSENSI ============
  Future<void> submitAbsensi({
    required String nim,
    required String mataKuliahId,
    required String mataKuliahNama,
    required String status,
  }) async {
    final now = DateTime.now();
    final tanggal = '${now.year}-${now.month}-${now.day}';

    await _firestore.collection('absensi_mahasiswa').add({
      'nim': nim,
      'mata_kuliah_id': mataKuliahId,
      'mata_kuliah_nama': mataKuliahNama,
      'tanggal': tanggal,
      'status': status,
      'waktu_absen': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getRiwayatAbsensi(String nim) {
    return _firestore
        .collection('absensi_mahasiswa')
        .where('nim', isEqualTo: nim)
        .orderBy('waktu_absen', descending: true)
        .snapshots();
  }

  // ============ TUGAS ============
  Stream<QuerySnapshot> getTugasByMataKuliah(String mataKuliahId) {
    return _firestore
        .collection('tugas')
        .where('mata_kuliah_id', isEqualTo: mataKuliahId)
        .orderBy('deadline')
        .snapshots();
  }

  Future<void> submitTugas({
    required String tugasId,
    required String nim,
    required String namaMahasiswa,
    required String fileUrl,
  }) async {
    await _firestore.collection('pengumpulan_tugas').add({
      'tugas_id': tugasId,
      'nim': nim,
      'nama_mahasiswa': namaMahasiswa,
      'file_url': fileUrl,
      'waktu_kumpul': Timestamp.now(),
      'nilai': null,
    });
  }

  // ============ MATERI ============
  Stream<QuerySnapshot> getMateriByMataKuliah(String mataKuliahId) {
    return _firestore
        .collection('materi')
        .where('mata_kuliah_id', isEqualTo: mataKuliahId)
        .orderBy('tanggal_upload', descending: true)
        .snapshots();
  }
}
