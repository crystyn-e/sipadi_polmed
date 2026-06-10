import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_card.dart';

class HostDashboard extends StatelessWidget {
  const HostDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.deepPurple.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    size: 32,
                    color: AppTheme.deepPurple,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Host Administrator',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Selamat datang di Panel Administrator',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Statistik Sistem',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          FutureBuilder(
            future: FirebaseFirestore.instance.collection('mahasiswa').get(),
            builder: (context, snapshot) {
              int jumlah = snapshot.hasData ? snapshot.data!.docs.length : 0;
              return _buildStatCard(
                icon: Icons.people,
                title: 'Mahasiswa',
                value: jumlah.toString(),
                color: Colors.blue,
              );
            },
          ),
          const SizedBox(height: 12),
          FutureBuilder(
            future: FirebaseFirestore.instance.collection('dosen').get(),
            builder: (context, snapshot) {
              int jumlah = snapshot.hasData ? snapshot.data!.docs.length : 0;
              return _buildStatCard(
                icon: Icons.school,
                title: 'Dosen',
                value: jumlah.toString(),
                color: Colors.green,
              );
            },
          ),
          const SizedBox(height: 12),
          FutureBuilder(
            future: FirebaseFirestore.instance.collection('mata_kuliah').get(),
            builder: (context, snapshot) {
              int jumlah = snapshot.hasData ? snapshot.data!.docs.length : 0;
              return _buildStatCard(
                icon: Icons.book,
                title: 'Mata Kuliah',
                value: jumlah.toString(),
                color: Colors.orange,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
