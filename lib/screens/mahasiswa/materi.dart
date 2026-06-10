import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';

class MateriScreen extends StatelessWidget {
  final String mataKuliahId;

  const MateriScreen({super.key, required this.mataKuliahId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('materi')
          .where('mata_kuliah_id', isEqualTo: mataKuliahId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        var materi = snapshot.data!.docs;
        if (materi.isEmpty) {
          return const Center(child: Text('Belum ada materi'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: materi.length,
          itemBuilder: (context, index) {
            var data = materi[index].data() as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: CustomCard(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.mauve.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.picture_as_pdf, color: AppTheme.mauve),
                  ),
                  title: Text(data['judul']),
                  subtitle: Text(data['deskripsi'] ?? ''),
                  trailing: const Icon(Icons.download, color: Colors.grey),
                  onTap: () {
                    // TODO: Download file
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Fitur download akan segera tersedia')),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
