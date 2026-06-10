import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';

class KelolaMataKuliahScreen extends StatefulWidget {
  const KelolaMataKuliahScreen({super.key});

  @override
  State<KelolaMataKuliahScreen> createState() => _KelolaMataKuliahScreenState();
}

class _KelolaMataKuliahScreenState extends State<KelolaMataKuliahScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _sksController = TextEditingController();
  final _semesterController = TextEditingController();
  final _kelasController = TextEditingController();
  final _prodiController = TextEditingController();
  String? _selectedDosenNip;
  List<Map<String, dynamic>> _dosenList = [];
  bool _isLoading = false;
  bool _showForm = false;
  bool _isEditing = false;
  String? _editingId;

  // Filter
  String? _filterProdi;
  String? _filterSemester;
  String? _filterKelas;

  final List<String> _prodiList = [
    'Manajemen Informatika',
    'Teknik Informatika',
    'Sistem Informasi',
    'Teknik Komputer',
    'Rekayasa Perangkat Lunak',
  ];

  final List<String> _semesterList = ['1', '2', '3', '4', '5', '6', '7', '8'];

  // Kelas per semester
  final Map<String, List<String>> _kelasBySemester = {
    '1': [
      'TI-1A',
      'TI-1B',
      'TI-1C',
      'TI-1D',
      'MI-1A',
      'MI-1B',
      'MI-1C',
      'SI-1A',
      'SI-1B',
      'TK-1A',
      'TK-1B',
      'RPL-1A',
      'RPL-1B'
    ],
    '2': [
      'TI-2A',
      'TI-2B',
      'TI-2C',
      'TI-2D',
      'MI-2A',
      'MI-2B',
      'MI-2C',
      'SI-2A',
      'SI-2B',
      'TK-2A',
      'TK-2B',
      'RPL-2A',
      'RPL-2B'
    ],
    '3': [
      'TI-3A',
      'TI-3B',
      'TI-3C',
      'TI-3D',
      'MI-3A',
      'MI-3B',
      'MI-3C',
      'SI-3A',
      'SI-3B',
      'TK-3A',
      'TK-3B',
      'RPL-3A',
      'RPL-3B'
    ],
    '4': [
      'TI-4A',
      'TI-4B',
      'TI-4C',
      'TI-4D',
      'MI-4A',
      'MI-4B',
      'MI-4C',
      'SI-4A',
      'SI-4B',
      'TK-4A',
      'TK-4B',
      'RPL-4A',
      'RPL-4B'
    ],
    '5': [
      'TI-5A',
      'TI-5B',
      'TI-5C',
      'TI-5D',
      'MI-5A',
      'MI-5B',
      'MI-5C',
      'SI-5A',
      'SI-5B',
      'TK-5A',
      'TK-5B',
      'RPL-5A',
      'RPL-5B'
    ],
    '6': [
      'TI-6A',
      'TI-6B',
      'TI-6C',
      'TI-6D',
      'MI-6A',
      'MI-6B',
      'MI-6C',
      'SI-6A',
      'SI-6B',
      'TK-6A',
      'TK-6B',
      'RPL-6A',
      'RPL-6B'
    ],
    '7': [
      'TI-7A',
      'TI-7B',
      'TI-7C',
      'TI-7D',
      'MI-7A',
      'MI-7B',
      'MI-7C',
      'SI-7A',
      'SI-7B',
      'TK-7A',
      'TK-7B',
      'RPL-7A',
      'RPL-7B'
    ],
    '8': [
      'TI-8A',
      'TI-8B',
      'TI-8C',
      'TI-8D',
      'MI-8A',
      'MI-8B',
      'MI-8C',
      'SI-8A',
      'SI-8B',
      'TK-8A',
      'TK-8B',
      'RPL-8A',
      'RPL-8B'
    ],
  };

  List<String> get _filteredKelasList {
    final semester = _semesterController.text;
    if (semester.isEmpty) return [];
    return _kelasBySemester[semester] ?? [];
  }

  @override
  void initState() {
    super.initState();
    _loadDosen();
  }

  Future<void> _loadDosen() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('dosen').get();
      setState(() {
        _dosenList = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'nip': doc.id,
            'nama': data['nama'] ?? '',
            'prodi': data['prodi'] ?? '',
          };
        }).toList();
      });
    } catch (e) {
      print('Error loading dosen: $e');
    }
  }

  List<Map<String, dynamic>> get _filteredDosenList {
    if (_prodiController.text.isEmpty) return _dosenList;
    return _dosenList.where((dosen) {
      return dosen['prodi'] == _prodiController.text;
    }).toList();
  }

  Future<void> _addMataKuliah() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDosenNip == null) {
      _showSnackbar('Pilih dosen pengampu', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String dosenNama = _dosenList
          .firstWhere((d) => d['nip'] == _selectedDosenNip)['nama'] as String;

      await FirebaseFirestore.instance.collection('mata_kuliah').add({
        'kode': _kodeController.text.trim(),
        'nama': _namaController.text.trim(),
        'sks': int.parse(_sksController.text.trim()),
        'semester': int.parse(_semesterController.text.trim()),
        'kelas': _kelasController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'dosen_nip': _selectedDosenNip,
        'dosen_nama': dosenNama,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _clearForm();
      setState(() => _showForm = false);
      _showSnackbar('✅ Mata Kuliah berhasil ditambahkan', Colors.green);
    } catch (e) {
      _showSnackbar('❌ Gagal: $e', Colors.red);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _updateMataKuliah() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDosenNip == null) {
      _showSnackbar('Pilih dosen pengampu', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String dosenNama = _dosenList
          .firstWhere((d) => d['nip'] == _selectedDosenNip)['nama'] as String;

      await FirebaseFirestore.instance
          .collection('mata_kuliah')
          .doc(_editingId)
          .update({
        'kode': _kodeController.text.trim(),
        'nama': _namaController.text.trim(),
        'sks': int.parse(_sksController.text.trim()),
        'semester': int.parse(_semesterController.text.trim()),
        'kelas': _kelasController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'dosen_nip': _selectedDosenNip,
        'dosen_nama': dosenNama,
      });

      _clearForm();
      setState(() {
        _showForm = false;
        _isEditing = false;
        _editingId = null;
      });
      _showSnackbar('✅ Mata Kuliah berhasil diupdate', Colors.green);
    } catch (e) {
      _showSnackbar('❌ Gagal update: $e', Colors.red);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _editMataKuliah(Map<String, dynamic> data, String id) async {
    _kodeController.text = data['kode']?.toString() ?? '';
    _namaController.text = data['nama']?.toString() ?? '';
    _sksController.text = data['sks']?.toString() ?? '';
    _semesterController.text = data['semester']?.toString() ?? '';
    _kelasController.text = data['kelas']?.toString() ?? '';
    _prodiController.text = data['prodi']?.toString() ?? '';
    _selectedDosenNip = data['dosen_nip']?.toString();
    _editingId = id;

    setState(() {
      _isEditing = true;
      _showForm = true;
    });
  }

  Future<void> _deleteMataKuliah(String id, String nama) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mata Kuliah'),
        content: Text(
            'Apakah Anda yakin ingin menghapus mata kuliah "$nama"?\n\nSemua data terkait juga akan dihapus!'),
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

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await FirebaseFirestore.instance
            .collection('mata_kuliah')
            .doc(id)
            .delete();
        _showSnackbar('✅ Mata Kuliah berhasil dihapus', Colors.green);
      } catch (e) {
        _showSnackbar('❌ Gagal hapus: $e', Colors.red);
      }
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _kodeController.clear();
    _namaController.clear();
    _sksController.clear();
    _semesterController.clear();
    _kelasController.clear();
    _prodiController.clear();
    _selectedDosenNip = null;
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  void _resetFilters() {
    setState(() {
      _filterProdi = null;
      _filterSemester = null;
      _filterKelas = null;
    });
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
            _editingId = null;
          });
        },
        backgroundColor: AppTheme.mauve,
        child: Icon(_showForm ? Icons.close : Icons.add),
      ),
      body: Column(
        children: [
          // ========== FILTER SECTION ==========
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Filter Mata Kuliah',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.deepPurple)),
                    TextButton(
                        onPressed: _resetFilters,
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: const Text('Reset Filter',
                            style: TextStyle(fontSize: 12, color: Colors.red))),
                  ],
                ),
                const SizedBox(height: 10),

                // Filter Prodi
                DropdownButtonFormField<String>(
                  initialValue: _filterProdi,
                  hint: const Text('Filter Program Studi',
                      style: TextStyle(fontSize: 13)),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    filled: true,
                    fillColor: AppTheme.cream,
                    prefixIcon: const Icon(Icons.school,
                        size: 18, color: AppTheme.mauve),
                  ),
                  items: _prodiList.map((prodi) {
                    return DropdownMenuItem(
                        value: prodi,
                        child:
                            Text(prodi, style: const TextStyle(fontSize: 13)));
                  }).toList(),
                  onChanged: (value) => setState(() => _filterProdi = value),
                ),
                const SizedBox(height: 8),

                // Filter Semester
                DropdownButtonFormField<String>(
                  initialValue: _filterSemester,
                  hint: const Text('Filter Semester',
                      style: TextStyle(fontSize: 13)),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    filled: true,
                    fillColor: AppTheme.cream,
                    prefixIcon: const Icon(Icons.numbers,
                        size: 18, color: AppTheme.mauve),
                  ),
                  items: _semesterList.map((sem) {
                    return DropdownMenuItem(
                        value: sem,
                        child: Text('Semester $sem',
                            style: const TextStyle(fontSize: 13)));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _filterSemester = value;
                      _filterKelas = null;
                    });
                  },
                ),
                const SizedBox(height: 8),

                // Filter Kelas (hanya muncul jika semester dipilih)
                if (_filterSemester != null)
                  DropdownButtonFormField<String>(
                    initialValue: _filterKelas,
                    hint: const Text('Filter Kelas',
                        style: TextStyle(fontSize: 13)),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: AppTheme.cream,
                      prefixIcon: const Icon(Icons.class_,
                          size: 18, color: AppTheme.mauve),
                    ),
                    items: _kelasBySemester[_filterSemester]!.map((kelas) {
                      return DropdownMenuItem(
                          value: kelas,
                          child: Text(kelas,
                              style: const TextStyle(fontSize: 13)));
                    }).toList(),
                    onChanged: (value) => setState(() => _filterKelas = value),
                  ),

                // Indikator filter aktif
                if (_filterProdi != null ||
                    _filterSemester != null ||
                    _filterKelas != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (_filterProdi != null)
                          Chip(
                            label: Text(_filterProdi!),
                            backgroundColor: AppTheme.mauve.withOpacity(0.2),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () =>
                                setState(() => _filterProdi = null),
                          ),
                        if (_filterSemester != null)
                          Chip(
                            label: Text('Semester $_filterSemester'),
                            backgroundColor: AppTheme.mauve.withOpacity(0.2),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () =>
                                setState(() => _filterSemester = null),
                          ),
                        if (_filterKelas != null)
                          Chip(
                            label: Text('Kelas $_filterKelas'),
                            backgroundColor: AppTheme.mauve.withOpacity(0.2),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () =>
                                setState(() => _filterKelas = null),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ========== FORM TAMBAH/EDIT ==========
          if (_showForm)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _isEditing
                                    ? 'Edit Mata Kuliah'
                                    : 'Tambah Mata Kuliah',
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.deepPurple),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 24),
                                onPressed: () =>
                                    setState(() => _showForm = false),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Kode MK
                          TextFormField(
                            controller: _kodeController,
                            decoration: const InputDecoration(
                                labelText: 'Kode MK',
                                border: OutlineInputBorder()),
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 12),

                          // Nama Mata Kuliah
                          TextFormField(
                            controller: _namaController,
                            decoration: const InputDecoration(
                                labelText: 'Nama Mata Kuliah',
                                border: OutlineInputBorder()),
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 12),

                          // Program Studi
                          DropdownButtonFormField<String>(
                            initialValue: _prodiController.text.isEmpty
                                ? null
                                : _prodiController.text,
                            hint: const Text('Pilih Prodi'),
                            decoration: const InputDecoration(
                                labelText: 'Program Studi',
                                border: OutlineInputBorder()),
                            items: _prodiList
                                .map((prodi) => DropdownMenuItem(
                                    value: prodi, child: Text(prodi)))
                                .toList(),
                            onChanged: (value) =>
                                _prodiController.text = value!,
                            validator: (v) => v == null ? 'Pilih Prodi' : null,
                          ),
                          const SizedBox(height: 12),

                          // Semester
                          DropdownButtonFormField<String>(
                            initialValue: _semesterController.text.isEmpty
                                ? null
                                : _semesterController.text,
                            hint: const Text('Pilih Semester'),
                            decoration: const InputDecoration(
                                labelText: 'Semester',
                                border: OutlineInputBorder()),
                            items: _semesterList.map((sem) {
                              return DropdownMenuItem(
                                  value: sem, child: Text('Semester $sem'));
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _semesterController.text = value!;
                                _kelasController.clear();
                              });
                            },
                            validator: (v) =>
                                v == null ? 'Pilih Semester' : null,
                          ),
                          const SizedBox(height: 12),

                          // SKS
                          TextFormField(
                            controller: _sksController,
                            decoration: const InputDecoration(
                                labelText: 'SKS', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 12),

                          // Kelas
                          DropdownButtonFormField<String>(
                            initialValue: _kelasController.text.isEmpty
                                ? null
                                : _kelasController.text,
                            hint: const Text('Pilih Kelas'),
                            decoration: const InputDecoration(
                                labelText: 'Kelas',
                                border: OutlineInputBorder()),
                            items: _filteredKelasList.map((kelas) {
                              return DropdownMenuItem(
                                  value: kelas, child: Text(kelas));
                            }).toList(),
                            onChanged: (value) =>
                                _kelasController.text = value!,
                            validator: (v) {
                              if (_semesterController.text.isEmpty) {
                                return 'Pilih semester dulu';
                              }
                              if (v == null) return 'Pilih Kelas';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          // Dosen Pengampu
                          DropdownButtonFormField<String>(
                            initialValue: _selectedDosenNip,
                            hint: const Text('Pilih Dosen'),
                            decoration: const InputDecoration(
                                labelText: 'Dosen Pengampu',
                                border: OutlineInputBorder()),
                            items: _filteredDosenList.map((dosen) {
                              return DropdownMenuItem(
                                value: dosen['nip'] as String,
                                child:
                                    Text('${dosen['nip']} - ${dosen['nama']}'),
                              );
                            }).toList(),
                            onChanged: (value) =>
                                setState(() => _selectedDosenNip = value),
                            validator: (v) => v == null ? 'Pilih Dosen' : null,
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : (_isEditing
                                      ? _updateMataKuliah
                                      : _addMataKuliah),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.mauve,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2)
                                  : Text(
                                      _isEditing
                                          ? 'Update Mata Kuliah'
                                          : 'Tambah Mata Kuliah',
                                      style: const TextStyle(fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // ========== LIST MATA KULIAH ==========
          if (!_showForm)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('mata_kuliah')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var mataKuliah = snapshot.data!.docs;

                  // Filter template
                  mataKuliah = mataKuliah.where((doc) {
                    return doc.id != '_template_mk';
                  }).toList();

                  // Filter Prodi
                  if (_filterProdi != null && _filterProdi!.isNotEmpty) {
                    mataKuliah = mataKuliah.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return data['prodi'] == _filterProdi;
                    }).toList();
                  }

                  // Filter Semester
                  if (_filterSemester != null && _filterSemester!.isNotEmpty) {
                    mataKuliah = mataKuliah.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final semester = data['semester'];
                      return semester.toString() == _filterSemester;
                    }).toList();
                  }

                  // Filter Kelas
                  if (_filterKelas != null && _filterKelas!.isNotEmpty) {
                    mataKuliah = mataKuliah.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return data['kelas'] == _filterKelas;
                    }).toList();
                  }

                  if (mataKuliah.isEmpty) {
                    return const Center(child: Text('Tidak ada mata kuliah'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: mataKuliah.length,
                    itemBuilder: (context, index) {
                      final data =
                          mataKuliah[index].data() as Map<String, dynamic>;

                      final String nama = data['nama']?.toString() ?? '-';
                      final String kode = data['kode']?.toString() ?? '-';
                      final String kelas = data['kelas']?.toString() ?? '-';
                      final String prodi = data['prodi']?.toString() ?? '-';
                      final String dosenNama =
                          data['dosen_nama']?.toString() ?? '-';
                      final String sks = data['sks']?.toString() ?? '0';
                      final String semester =
                          data['semester']?.toString() ?? '0';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: CustomCard(
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: AppTheme.mauve,
                              child: Text(sks,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                            title: Text(nama,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              '$kode | Smt $semester | $kelas\n$prodi\nDosen: $dosenNama',
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.orange, size: 20),
                                  onPressed: () => _editMataKuliah(
                                      data, mataKuliah[index].id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red, size: 20),
                                  onPressed: () => _deleteMataKuliah(
                                      mataKuliah[index].id, nama),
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
