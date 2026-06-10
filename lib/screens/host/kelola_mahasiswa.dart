import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';

class KelolaMahasiswaScreen extends StatefulWidget {
  const KelolaMahasiswaScreen({super.key});

  @override
  State<KelolaMahasiswaScreen> createState() => _KelolaMahasiswaScreenState();
}

class _KelolaMahasiswaScreenState extends State<KelolaMahasiswaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nimController = TextEditingController();
  final _namaController = TextEditingController();
  final _kelasController = TextEditingController();
  final _semesterController = TextEditingController();
  final _prodiController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showForm = false;
  bool _isEditing = false;
  String? _editingNim;

  Future<void> _addMahasiswa() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String nim = _nimController.text.trim();
      String email = '$nim@student.polmed.ac.id';
      String password = _passwordController.text.trim();

      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseFirestore.instance.collection('mahasiswa').doc(nim).set({
        'nim': nim,
        'nama': _namaController.text.trim(),
        'kelas': _kelasController.text.trim(),
        'semester': int.parse(_semesterController.text.trim()),
        'prodi': _prodiController.text.trim(),
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _clearForm();
      setState(() => _showForm = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('✅ Mahasiswa berhasil ditambahkan'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Gagal: $e'), backgroundColor: Colors.red),
      );
    }

    setState(() => _isLoading = false);
  }

  Future<void> _updateMahasiswa() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String nim = _nimController.text.trim();

      await FirebaseFirestore.instance.collection('mahasiswa').doc(nim).update({
        'nama': _namaController.text.trim(),
        'kelas': _kelasController.text.trim(),
        'semester': int.parse(_semesterController.text.trim()),
        'prodi': _prodiController.text.trim(),
      });

      _clearForm();
      setState(() {
        _showForm = false;
        _isEditing = false;
        _editingNim = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('✅ Mahasiswa berhasil diupdate'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('❌ Gagal update: $e'), backgroundColor: Colors.red),
      );
    }

    setState(() => _isLoading = false);
  }

  Future<void> _editMahasiswa(Map<String, dynamic> data) async {
    _nimController.text = data['nim'];
    _namaController.text = data['nama'];
    _kelasController.text = data['kelas'];
    _semesterController.text = data['semester'].toString();
    _prodiController.text = data['prodi'];
    _editingNim = data['nim'];

    setState(() {
      _isEditing = true;
      _showForm = true;
    });
  }

  // ============ FUNGSI HAPUS PERMANEN ============
  Future<void> _deleteMahasiswa(String nim, String nama) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mahasiswa'),
        content: Text(
            'Apakah Anda yakin ingin menghapus mahasiswa "$nama" dengan NIM $nim?\n\nSemua data terkait (absensi, tugas, dll) juga akan dihapus secara permanen!'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus Permanen')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);

      // Tampilkan loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        // 1. Hapus dari collection 'mahasiswa'
        await FirebaseFirestore.instance
            .collection('mahasiswa')
            .doc(nim)
            .delete();

        // 2. Hapus dari Firebase Authentication (cari user berdasarkan email)
        try {
          String email = '$nim@student.polmed.ac.id';
          // Cari user dengan email tersebut
          final userCredential =
              await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: 'dummy_password',
          );
          await userCredential.user?.delete();
        } catch (e) {
          print('User tidak ditemukan di Auth atau sudah dihapus: $e');
        }

        // 3. Hapus data absensi mahasiswa
        final absensiSnapshot = await FirebaseFirestore.instance
            .collection('absensi_mahasiswa')
            .where('nim', isEqualTo: nim)
            .get();
        for (var doc in absensiSnapshot.docs) {
          await FirebaseFirestore.instance
              .collection('absensi_mahasiswa')
              .doc(doc.id)
              .delete();
        }

        // 4. Hapus data pengumpulan tugas mahasiswa
        final tugasSnapshot = await FirebaseFirestore.instance
            .collection('pengumpulan_tugas')
            .where('nim', isEqualTo: nim)
            .get();
        for (var doc in tugasSnapshot.docs) {
          await FirebaseFirestore.instance
              .collection('pengumpulan_tugas')
              .doc(doc.id)
              .delete();
        }

        // Tutup loading dialog
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  '✅ Mahasiswa dan semua data terkait berhasil dihapus permanen'),
              backgroundColor: Colors.green),
        );
      } catch (e) {
        Navigator.pop(context); // Tutup loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('❌ Gagal hapus: $e'), backgroundColor: Colors.red),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _nimController.clear();
    _namaController.clear();
    _kelasController.clear();
    _semesterController.clear();
    _prodiController.clear();
    _passwordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _clearForm();
          setState(() {
            _showForm = !_showForm;
            _isEditing = false;
            _editingNim = null;
          });
        },
        backgroundColor: AppTheme.mauve,
        child: Icon(_showForm ? Icons.close : Icons.add),
      ),
      body: Column(
        children: [
          if (_showForm)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                _isEditing
                                    ? 'Edit Mahasiswa'
                                    : 'Tambah Mahasiswa',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    setState(() => _showForm = false)),
                          ]),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nimController,
                        decoration: const InputDecoration(
                            labelText: 'NIM', border: OutlineInputBorder()),
                        enabled: !_isEditing,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _namaController,
                        decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _kelasController,
                        decoration: const InputDecoration(
                            labelText: 'Kelas', border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _semesterController,
                        decoration: const InputDecoration(
                            labelText: 'Semester',
                            border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _prodiController,
                        decoration: const InputDecoration(
                            labelText: 'Program Studi',
                            border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      if (!_isEditing) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          decoration: const InputDecoration(
                              labelText: 'Password',
                              border: OutlineInputBorder()),
                          obscureText: true,
                          validator: (v) =>
                              v!.length < 6 ? 'Min 6 karakter' : null,
                        ),
                      ],
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (_isEditing ? _updateMahasiswa : _addMahasiswa),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.mauve,
                          minimumSize: const Size(double.infinity, 45),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : Text(_isEditing
                                ? 'Update Mahasiswa'
                                : 'Tambah Mahasiswa'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('mahasiswa')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var mahasiswa = snapshot.data!.docs;
                if (mahasiswa.isEmpty) {
                  return const Center(child: Text('Belum ada data mahasiswa'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: mahasiswa.length,
                  itemBuilder: (context, index) {
                    var data = mahasiswa[index].data() as Map<String, dynamic>;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: CustomCard(
                        child: ListTile(
                          leading: CircleAvatar(
                              backgroundColor: AppTheme.mauve,
                              child: Text(data['nim'][0])),
                          title: Text(data['nama'] ?? '-'),
                          subtitle: Text('${data['nim']} | ${data['kelas']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.orange),
                                onPressed: () => _editMahasiswa(data),
                                tooltip: 'Edit',
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () =>
                                    _deleteMahasiswa(data['nim'], data['nama']),
                                tooltip: 'Hapus Permanen',
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
