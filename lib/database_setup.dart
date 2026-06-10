import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseSetup {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ RUN MIGRATION ============
  Future<void> runMigration() async {
    print('🟢 Memulai setup database...');

    await _createMahasiswaCollection();
    await _createDosenCollection();
    await _createMataKuliahCollection();
    await _createAbsensiSesiCollection();
    await _createAbsensiMahasiswaCollection();
    await _createTugasCollection();
    await _createPengumpulanTugasCollection();
    await _createMateriCollection();
    await _createDiskusiCollection();

    print('✅ Setup database selesai!');
  }

  // 1. COLLECTION: mahasiswa
  Future<void> _createMahasiswaCollection() async {
    const dummyId = '_template_mahasiswa';
    await _firestore.collection('mahasiswa').doc(dummyId).set({
      'nim': 'string | contoh: 2405102062 | PRIMARY KEY',
      'nama': 'string | nama lengkap mahasiswa',
      'password': 'string | hashed password',
      'kelas': 'string | contoh: TI-1A',
      'semester': 'number | contoh: 2',
      'prodi': 'string | contoh: Manajemen Informatika',
      'email': 'string | contoh: nim@student.polmed.ac.id',
      'foto': 'string | url foto profil (opsional)',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "mahasiswa" siap');
  }

  // 2. COLLECTION: dosen
  Future<void> _createDosenCollection() async {
    await _firestore.collection('dosen').doc('_template_dosen').set({
      'nip': 'string | contoh: 199001012023011001 | PRIMARY KEY',
      'nama': 'string | nama lengkap dosen',
      'password': 'string | hashed password',
      'prodi': 'string | contoh: Manajemen Informatika',
      'email': 'string | contoh: nip@lecturer.polmed.ac.id',
      'foto': 'string | url foto profil (opsional)',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "dosen" siap');
  }

  // 3. COLLECTION: mata_kuliah (DIPERBAIKI - ditambah field 'prodi')
  Future<void> _createMataKuliahCollection() async {
    await _firestore.collection('mata_kuliah').doc('_template_mk').set({
      'kode': 'string | contoh: MI101',
      'nama': 'string | contoh: Pemrograman Mobile',
      'sks': 'number | contoh: 3',
      'semester': 'number | contoh: 2',
      'kelas': 'string | contoh: TI-1A',
      'prodi':
          'string | contoh: Manajemen Informatika', // ← TAMBAHKAN FIELD PRODI
      'dosen_nip': 'string | nip dosen pengampu',
      'dosen_nama': 'string | nama dosen pengampu',
      'ruangan': 'string | contoh: Lab RPL',
      'hari': 'string | contoh: Senin',
      'jam_mulai': 'string | contoh: 08:00',
      'jam_selesai': 'string | contoh: 10:00',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "mata_kuliah" siap');
  }

  // 4. COLLECTION: absensi_sesi
  Future<void> _createAbsensiSesiCollection() async {
    await _firestore.collection('absensi_sesi').doc('_template_sesi').set({
      'mata_kuliah_id': 'string | id mata kuliah',
      'mata_kuliah_nama': 'string | nama mata kuliah',
      'dosen_nip': 'string | nip dosen pembuat',
      'tanggal': 'string | contoh: 2024-04-23',
      'jam_mulai': 'string | contoh: 08:00',
      'jam_selesai': 'string | contoh: 10:00',
      'status': 'string | aktif/selesai',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "absensi_sesi" siap');
  }

  // 5. COLLECTION: absensi_mahasiswa
  Future<void> _createAbsensiMahasiswaCollection() async {
    await _firestore
        .collection('absensi_mahasiswa')
        .doc('_template_absen')
        .set({
      'nim': 'string | nim mahasiswa',
      'nama_mahasiswa': 'string | nama mahasiswa',
      'mata_kuliah_id': 'string | id mata kuliah',
      'mata_kuliah_nama': 'string | nama mata kuliah',
      'sesi_id': 'string | id sesi absensi',
      'tanggal': 'string | contoh: 2024-04-23',
      'status': 'string | Hadir/Izin/Sakit/Terlambat',
      'keterangan': 'string | keterangan tambahan (opsional)',
      'waktu_absen': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "absensi_mahasiswa" siap');
  }

  // 6. COLLECTION: tugas
  Future<void> _createTugasCollection() async {
    await _firestore.collection('tugas').doc('_template_tugas').set({
      'mata_kuliah_id': 'string | id mata kuliah',
      'mata_kuliah_nama': 'string | nama mata kuliah',
      'dosen_nip': 'string | nip dosen pembuat',
      'dosen_nama': 'string | nama dosen pembuat',
      'judul': 'string | judul tugas',
      'deskripsi': 'string | deskripsi tugas',
      'deadline': FieldValue.serverTimestamp(),
      'file_url': 'string | url file tugas',
      'max_file_size': 'number | 2 (max 2MB)',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "tugas" siap');
  }

  // 7. COLLECTION: pengumpulan_tugas
  Future<void> _createPengumpulanTugasCollection() async {
    await _firestore
        .collection('pengumpulan_tugas')
        .doc('_template_kumpul')
        .set({
      'tugas_id': 'string | id tugas',
      'nim': 'string | nim mahasiswa',
      'nama_mahasiswa': 'string | nama mahasiswa',
      'file_url': 'string | url file jawaban',
      'waktu_kumpul': FieldValue.serverTimestamp(),
      'nilai': 'number | null (diisi dosen)',
      'komentar': 'string | komentar dosen (opsional)',
      'status': 'string | dikumpul/dinilai',
    });
    print('  ✅ Collection "pengumpulan_tugas" siap');
  }

  // 8. COLLECTION: materi
  Future<void> _createMateriCollection() async {
    await _firestore.collection('materi').doc('_template_materi').set({
      'mata_kuliah_id': 'string | id mata kuliah',
      'mata_kuliah_nama': 'string | nama mata kuliah',
      'dosen_nip': 'string | nip dosen uploader',
      'dosen_nama': 'string | nama dosen uploader',
      'judul': 'string | judul materi',
      'deskripsi': 'string | deskripsi materi',
      'file_url': 'string | url file materi',
      'tipe_file': 'string | pdf/doc/ppt/video',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "materi" siap');
  }

  // 9. COLLECTION: diskusi
  Future<void> _createDiskusiCollection() async {
    await _firestore.collection('diskusi').doc('_template_diskusi').set({
      'mata_kuliah_id': 'string | id mata kuliah',
      'user_id': 'string | nim/nip',
      'user_name': 'string | nama user',
      'user_role': 'string | mahasiswa/dosen',
      'pesan': 'string | isi pesan',
      'parent_id': 'string | null (untuk reply)',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Collection "diskusi" siap');
  }

  // ============ HAPUS TEMPLATE ============
  Future<void> cleanTemplate() async {
    await _firestore
        .collection('mahasiswa')
        .doc('_template_mahasiswa')
        .delete();
    await _firestore.collection('dosen').doc('_template_dosen').delete();
    await _firestore.collection('mata_kuliah').doc('_template_mk').delete();
    await _firestore.collection('absensi_sesi').doc('_template_sesi').delete();
    await _firestore
        .collection('absensi_mahasiswa')
        .doc('_template_absen')
        .delete();
    await _firestore.collection('tugas').doc('_template_tugas').delete();
    await _firestore
        .collection('pengumpulan_tugas')
        .doc('_template_kumpul')
        .delete();
    await _firestore.collection('materi').doc('_template_materi').delete();
    await _firestore.collection('diskusi').doc('_template_diskusi').delete();
    print('🧹 Template documents cleaned');
  }

  // ============ ISI DATA AWAL (SEEDER) ============
  Future<void> runSeeder() async {
    print('🟢 Mengisi data awal...');

    // 1. Data Mahasiswa
    await _firestore.collection('mahasiswa').doc('2405102062').set({
      'nim': '2405102062',
      'nama': 'Ahmad Mahasiswa',
      'password': '123456',
      'kelas': 'TI-1A',
      'semester': 2,
      'prodi': 'Manajemen Informatika',
      'email': '2405102062@student.polmed.ac.id',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Mahasiswa: Ahmad Mahasiswa (2405102062)');

    // 2. Data Mahasiswa 2 (untuk testing)
    await _firestore.collection('mahasiswa').doc('2405102063').set({
      'nim': '2405102063',
      'nama': 'Budi Santoso',
      'password': '123456',
      'kelas': 'TI-1B',
      'semester': 2,
      'prodi': 'Teknik Informatika',
      'email': '2405102063@student.polmed.ac.id',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Mahasiswa: Budi Santoso (2405102063)');

    // 3. Data Dosen
    await _firestore.collection('dosen').doc('199001012023011001').set({
      'nip': '199001012023011001',
      'nama': 'Dr. Budi Dosen',
      'password': '123456',
      'prodi': 'Manajemen Informatika',
      'email': '199001012023011001@lecturer.polmed.ac.id',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Dosen: Dr. Budi Dosen');

    // 4. Data Dosen 2
    await _firestore.collection('dosen').doc('198501012023011002').set({
      'nip': '198501012023011002',
      'nama': 'Dr. Siti Dosen',
      'password': '123456',
      'prodi': 'Teknik Informatika',
      'email': '198501012023011002@lecturer.polmed.ac.id',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Dosen: Dr. Siti Dosen');

    // 5. Data Mata Kuliah dengan field prodi
    await _firestore.collection('mata_kuliah').add({
      'kode': 'MI101',
      'nama': 'Pemrograman Mobile',
      'sks': 3,
      'semester': 2,
      'kelas': 'TI-1A',
      'prodi': 'Manajemen Informatika',
      'dosen_nip': '199001012023011001',
      'dosen_nama': 'Dr. Budi Dosen',
      'ruangan': 'Lab RPL',
      'hari': 'Senin',
      'jam_mulai': '08:00',
      'jam_selesai': '10:00',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Mata Kuliah: Pemrograman Mobile');

    await _firestore.collection('mata_kuliah').add({
      'kode': 'TI201',
      'nama': 'Jaringan Komputer',
      'sks': 3,
      'semester': 3,
      'kelas': 'TI-2A',
      'prodi': 'Teknik Informatika',
      'dosen_nip': '198501012023011002',
      'dosen_nama': 'Dr. Siti Dosen',
      'ruangan': 'Lab Jaringan',
      'hari': 'Selasa',
      'jam_mulai': '13:00',
      'jam_selesai': '15:00',
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Mata Kuliah: Jaringan Komputer');

    print('✅ Seeder selesai! Data awal terisi');
  }
}
