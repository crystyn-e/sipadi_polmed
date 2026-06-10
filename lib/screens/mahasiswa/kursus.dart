import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'detail_kursus.dart';

class MahasiswaKursusScreen extends StatelessWidget {
  const MahasiswaKursusScreen({super.key});

  // --- PALETTE WARNA PREMIUM ---
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color bgWhitePure = Color(0xFFFFFFFF);

  // Warna Ungu Premium untuk Cadangan & InkWell
  static const Color purpleBase = Color(0xFF4A0072);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    String nim = user?.email?.split('@')[0] ?? '';

    return Scaffold(
      backgroundColor: bgWhitePure,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =======================================================
              // 1. HEADER - CUMA TULISAN "Kursus" (Persis Permintaan)
              // =======================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Kursus',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // =======================================================
              // 2. DAFTAR KURSUS CARD
              // =======================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('mahasiswa')
                      .doc(nim)
                      .get(),
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: CircularProgressIndicator(
                            color: purpleBase,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    }
                    if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                      return _buildEmptyState(
                        icon: Icons.no_accounts_rounded,
                        title: 'Data tidak ditemukan',
                        subtitle:
                            'Profil mahasiswa Anda belum terdaftar di sistem.',
                      );
                    }

                    final dataMahasiswa =
                        userSnapshot.data!.data() as Map<String, dynamic>;
                    final String kelas = dataMahasiswa['kelas'] ?? '';

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('mata_kuliah')
                          .where('kelas', isEqualTo: kelas)
                          .snapshots(),
                      builder: (context, streamSnapshot) {
                        if (streamSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 60),
                              child: CircularProgressIndicator(
                                color: purpleBase,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        }

                        if (!streamSnapshot.hasData ||
                            streamSnapshot.data!.docs.isEmpty) {
                          return _buildEmptyState(
                            icon: Icons.auto_stories_outlined,
                            title: 'Belum Ada Kursus',
                            subtitle:
                                'Tidak ada mata kuliah aktif untuk kelas $kelas.',
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: streamSnapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            var doc = streamSnapshot.data!.docs[index];
                            var data = doc.data() as Map<String, dynamic>;

                            String namaMatkul = data['nama'] ?? 'Mata Kuliah';
                            String kodeMatkul = data['kode'] ?? '';
                            String namaDosen =
                                data['dosen_nama'] ?? 'Dosen Pengampu';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                // Menggunakan Gradasi Ungu yang Lebih Mewah & Hidup
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF4A0072), // Royal Deep Purple
                                    Color(0xFF6A009C), // Vibrant Violet
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF4A0072)
                                        .withOpacity(0.25),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  )
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              MahasiswaDetailKursusScreen(
                                            mataKuliahId: doc.id,
                                            mataKuliahNama: namaMatkul,
                                            mataKuliahKode: kodeMatkul,
                                            dosenNama: namaDosen,
                                            initialTopikId: null,
                                            initialTab: null,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Stack(
                                      children: [
                                        // --- AKSEN LINGKARAN BACKGROUND GLOW ---
                                        Positioned(
                                          right: -20,
                                          bottom: -40,
                                          child: Container(
                                            width: 140,
                                            height: 140,
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withOpacity(0.09),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: -30,
                                          top: -30,
                                          child: Container(
                                            width: 110,
                                            height: 110,
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withOpacity(0.05),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),

                                        // --- KONTEN DI DALAM CARD ---
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 24, vertical: 26),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Baris Badge Atas (Kode Matkul & Kelas)
                                              Row(
                                                children: [
                                                  if (kodeMatkul.isNotEmpty)
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10,
                                                          vertical: 5),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white
                                                            .withOpacity(0.18),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Text(
                                                        kodeMatkul,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  if (kodeMatkul.isNotEmpty &&
                                                      kelas.isNotEmpty)
                                                    const SizedBox(width: 8),
                                                  // Badge info kelas di dalam Card sesuai permintaan
                                                  if (kelas.isNotEmpty)
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10,
                                                          vertical: 5),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white
                                                            .withOpacity(0.12),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Text(
                                                        'Kelas $kelas',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 16),

                                              // Nama Mata Kuliah
                                              Text(
                                                namaMatkul,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  height: 1.3,
                                                ),
                                              ),
                                              const SizedBox(height: 12),

                                              // Nama Dosen Pengampu
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .person_outline_rounded,
                                                    size: 14,
                                                    color: Colors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      namaDosen,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: Colors.white
                                                            .withOpacity(0.7),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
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
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: purpleBase.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: purpleBase.withOpacity(0.6)),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
