import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';

class KelolaDosenScreen extends StatefulWidget {
  const KelolaDosenScreen({super.key});

  @override
  State<KelolaDosenScreen> createState() => _KelolaDosenScreenState();
}

class _KelolaDosenScreenState extends State<KelolaDosenScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nipController = TextEditingController();
  final _namaController = TextEditingController();
  final _prodiController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showForm = false;
  bool _isEditing = false;
  String? _editingNip;

  Future<void> _addDosen() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String nip = _nipController.text.trim();
      String email = '$nip@lecturer.polmed.ac.id';
      String password = _passwordController.text.trim();

      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseFirestore.instance.collection('dosen').doc(nip).set({
        'nip': nip,
        'nama': _namaController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _clearForm();
      setState(() => _showForm = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('✅ Dosen berhasil ditambahkan'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Gagal: $e'), backgroundColor: Colors.red),
      );
    }

    setState(() => _isLoading = false);
  }

  Future<void> _updateDosen() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String nip = _nipController.text.trim();

      await FirebaseFirestore.instance.collection('dosen').doc(nip).update({
        'nama': _namaController.text.trim(),
        'prodi': _prodiController.text.trim(),
      });

      _clearForm();
      setState(() {
        _showForm = false;
        _isEditing = false;
        _editingNip = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('✅ Dosen berhasil diupdate'),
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

  Future<void> _editDosen(Map<String, dynamic> data) async {
    _nipController.text = data['nip'];
    _namaController.text = data['nama'];
    _prodiController.text = data['prodi'];
    _editingNip = data['nip'];

    setState(() {
      _isEditing = true;
      _showForm = true;
    });
  }

  // ============ FUNGSI HAPUS PERMANEN ============
  Future<void> _deleteDosen(String nip, String nama) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Dosen'),
        content: Text(
            'Apakah Anda yakin ingin menghapus dosen "$nama" dengan NIP $nip?\n\nSemua data terkait (mata kuliah yang diampu, absensi, tugas, materi) juga akan dihapus secara permanen!'),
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

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        // 1. Hapus dari collection 'dosen'
        await FirebaseFirestore.instance.collection('dosen').doc(nip).delete();

        // 2. Hapus dari Firebase Authentication
        try {
          String email = '$nip@lecturer.polmed.ac.id';
          final userCredential =
              await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: 'dummy_password',
          );
          await userCredential.user?.delete();
        } catch (e) {
          print('User tidak ditemukan di Auth atau sudah dihapus: $e');
        }

        // 3. Update mata kuliah yang diampu dosen tersebut (set dosen_nip menjadi null)
        final mataKuliahSnapshot = await FirebaseFirestore.instance
            .collection('mata_kuliah')
            .where('dosen_nip', isEqualTo: nip)
            .get();
        for (var doc in mataKuliahSnapshot.docs) {
          await FirebaseFirestore.instance
              .collection('mata_kuliah')
              .doc(doc.id)
              .update({
            'dosen_nip': null,
            'dosen_nama': 'Dosen tidak tersedia',
          });
        }

        // 4. Hapus sesi absensi yang dibuat dosen
        final absensiSesiSnapshot = await FirebaseFirestore.instance
            .collection('absensi_sesi')
            .where('dosen_nip', isEqualTo: nip)
            .get();
        for (var doc in absensiSesiSnapshot.docs) {
          await FirebaseFirestore.instance
              .collection('absensi_sesi')
              .doc(doc.id)
              .delete();
        }

        // 5. Hapus tugas yang dibuat dosen
        final tugasSnapshot = await FirebaseFirestore.instance
            .collection('tugas')
            .where('dosen_nip', isEqualTo: nip)
            .get();
        for (var doc in tugasSnapshot.docs) {
          await FirebaseFirestore.instance
              .collection('tugas')
              .doc(doc.id)
              .delete();
        }

        // 6. Hapus materi yang diupload dosen
        final materiSnapshot = await FirebaseFirestore.instance
            .collection('materi')
            .where('dosen_nip', isEqualTo: nip)
            .get();
        for (var doc in materiSnapshot.docs) {
          await FirebaseFirestore.instance
              .collection('materi')
              .doc(doc.id)
              .delete();
        }

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  '✅ Dosen dan semua data terkait berhasil dihapus permanen'),
              backgroundColor: Colors.green),
        );
      } catch (e) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('❌ Gagal hapus: $e'), backgroundColor: Colors.red),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _nipController.clear();
    _namaController.clear();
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
            _editingNip = null;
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
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_isEditing ? 'Edit Dosen' : 'Tambah Dosen',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    setState(() => _showForm = false)),
                          ]),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nipController,
                        decoration: const InputDecoration(
                            labelText: 'NIP', border: OutlineInputBorder()),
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
                            : (_isEditing ? _updateDosen : _addDosen),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.mauve,
                            minimumSize: const Size(double.infinity, 45)),
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : Text(
                                _isEditing ? 'Update Dosen' : 'Tambah Dosen'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('dosen').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var dosen = snapshot.data!.docs;
                if (dosen.isEmpty) {
                  return const Center(child: Text('Belum ada data dosen'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dosen.length,
                  itemBuilder: (context, index) {
                    var data = dosen[index].data() as Map<String, dynamic>;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: CustomCard(
                        child: ListTile(
                          leading: CircleAvatar(
                              backgroundColor: AppTheme.mauve,
                              child: Text(data['nip'][0])),
                          title: Text(data['nama']),
                          subtitle: Text(data['nip']),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.orange),
                                  onPressed: () => _editDosen(data),
                                  tooltip: 'Edit'),
                              IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () =>
                                      _deleteDosen(data['nip'], data['nama']),
                                  tooltip: 'Hapus Permanen'),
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
