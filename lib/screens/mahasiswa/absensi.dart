import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';
import '../../../widgets/custom_button.dart';

class MahasiswaAbsensiScreen extends StatefulWidget {
  final String mataKuliahId;
  final String mataKuliahNama;
  final String nim;
  final String namaMahasiswa;

  const MahasiswaAbsensiScreen({
    super.key,
    required this.mataKuliahId,
    required this.mataKuliahNama,
    required this.nim,
    required this.namaMahasiswa,
  });

  @override
  State<MahasiswaAbsensiScreen> createState() => _MahasiswaAbsensiScreenState();
}

class _MahasiswaAbsensiScreenState extends State<MahasiswaAbsensiScreen> {
  String _selectedStatus = 'Hadir';
  final List<String> _statusOptions = ['Hadir', 'Izin', 'Sakit', 'Terlambat'];
  bool _isLoading = false;
  String? _selectedSesiId;
  Map<String, dynamic>? _selectedSesi;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Form Absensi',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('absensi_sesi')
                      .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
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
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Icon(Icons.warning_amber,
                                size: 40, color: Colors.orange),
                            SizedBox(height: 8),
                            Text('Belum ada sesi absensi yang dibuka dosen'),
                          ],
                        ),
                      );
                    }

                    var sesi = snapshot.data!.docs;

                    return DropdownButtonFormField<String>(
                      initialValue: _selectedSesiId,
                      hint: const Text('Pilih Sesi Absensi'),
                      decoration: const InputDecoration(
                        labelText: 'Sesi Absensi',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      items: sesi.map((s) {
                        var data = s.data() as Map<String, dynamic>;
                        String judul = data['judul'] ?? 'Pertemuan';
                        return DropdownMenuItem(
                          value: s.id,
                          child:
                              Text(judul, style: const TextStyle(fontSize: 14)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSesiId = value;
                          _selectedSesi = sesi
                              .firstWhere((s) => s.id == value)
                              .data() as Map<String, dynamic>;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                if (_selectedSesi != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.softPink.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 16, color: AppTheme.mauve),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_selectedSesi!['tanggal']} | ${_selectedSesi!['jam_mulai']} - ${_selectedSesi!['jam_selesai']}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const Text('Status Kehadiran',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: _statusOptions.map((status) {
                    return ChoiceChip(
                      label: Text(status),
                      selected: _selectedStatus == status,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedStatus = status);
                      },
                      selectedColor: AppTheme.mauve,
                      backgroundColor: AppTheme.softPink.withOpacity(0.3),
                      labelStyle: TextStyle(
                          color: _selectedStatus == status
                              ? Colors.white
                              : AppTheme.deepPurple),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Kirim Absensi',
                  onPressed: _submitAbsensi,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Riwayat Absensi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildRiwayatAbsensi(),
        ],
      ),
    );
  }

  Future<void> _submitAbsensi() async {
    if (_selectedSesiId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pilih sesi absensi terlebih dahulu'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final existing = await FirebaseFirestore.instance
        .collection('absensi_mahasiswa')
        .where('nim', isEqualTo: widget.nim)
        .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
        .where('sesi_id', isEqualTo: _selectedSesiId)
        .get();

    if (existing.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Anda sudah mengisi absensi untuk sesi ini'),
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
        'sesi_id': _selectedSesiId,
        'sesi_judul': _selectedSesi?['judul'] ?? 'Pertemuan',
        'tanggal': _selectedSesi?['tanggal'] ??
            DateTime.now().toString().split(' ')[0],
        'status': _selectedStatus,
        'waktu_absen': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('✅ Absensi berhasil: $_selectedStatus'),
            backgroundColor: Colors.green),
      );

      setState(() {
        _selectedSesiId = null;
        _selectedSesi = null;
        _selectedStatus = 'Hadir';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Gagal: $e'), backgroundColor: Colors.red),
      );
    }

    setState(() => _isLoading = false);
  }

  Widget _buildRiwayatAbsensi() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('absensi_mahasiswa')
          .where('nim', isEqualTo: widget.nim)
          .where('mata_kuliah_id', isEqualTo: widget.mataKuliahId)
          .orderBy('waktu_absen', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Belum ada riwayat absensi'));
        }

        var absensi = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: absensi.length,
          itemBuilder: (context, index) {
            var data = absensi[index].data() as Map<String, dynamic>;
            Color statusColor;
            switch (data['status']) {
              case 'Hadir':
                statusColor = Colors.green;
                break;
              case 'Izin':
                statusColor = Colors.orange;
                break;
              case 'Sakit':
                statusColor = Colors.blue;
                break;
              default:
                statusColor = Colors.red;
            }
            String judulSesi = data['sesi_judul'] ?? 'Pertemuan';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: CustomCard(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.2),
                    child:
                        Icon(Icons.check_circle, color: statusColor, size: 20),
                  ),
                  title: Text('$judulSesi - ${data['mata_kuliah_nama']}'),
                  subtitle: Text(data['tanggal']),
                  trailing: Chip(
                    label: Text(data['status']),
                    backgroundColor: statusColor.withOpacity(0.2),
                    labelStyle: TextStyle(color: statusColor),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
