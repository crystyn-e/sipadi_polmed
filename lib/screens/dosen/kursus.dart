import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'detail_kursus.dart';

class DosenKursusScreen extends StatelessWidget {
  const DosenKursusScreen({super.key});

  // --- PALETTE WARNA PENDUKUNG ---
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color bgWhitePure = Color(0xFFFFFFFF);
  static const Color purpleBase = Color(0xFF4A0072);

  // --- DAFTAR GRADASI WARNA-WARNI PREMIUM YANG DINAMIS ---
  static const List<List<Color>> cardGradients = [
    [Color(0xFF4A0072), Color(0xFF6A009C)], // Royal Purple to Vibrant Violet
    [Color(0xFF0EA5E9), Color(0xFF2563EB)], // Ocean Blue to Deep Blue
    [Color(0xFF0D9488), Color(0xFF10B981)], // Emerald Teal to Mint Green
    [Color(0xFFF59E0B), Color(0xFFEF4444)], // Sunset Orange to Coral Red
    [Color(0xFFEC4899), Color(0xFF8B5CF6)], // Pastel Pink to Neon Purple
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    String nip = user?.email?.split('@')[0] ?? '';

    return Scaffold(
      backgroundColor: bgWhitePure,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =======================================================
              // 1. HEADER - TULISAN "Kursus"
              // =======================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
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
              // 2. DAFTAR KURSUS CARD (WARNA-WARNI DINAMIS)
              // =======================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('mata_kuliah')
                      .where('dosen_nip', isEqualTo: nip)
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
                            'Anda belum mengampu mata kuliah aktif saat ini.',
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
                        String kelas = data['kelas'] ?? '-';
                        String sksInfo = data['sks'] != null
                            ? '${data['sks']} SKS'
                            : '- SKS';

                        // Menentukan warna gradasi secara dinamis berdasarkan urutan item (index)
                        List<Color> currentGradient =
                            cardGradients[index % cardGradients.length];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            // Gradasi warna dinamis yang membuat UI sangat cerah dan bervariasi
                            gradient: LinearGradient(
                              colors: currentGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: currentGradient[0].withOpacity(0.3),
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
                                splashColor: Colors.white.withOpacity(0.15),
                                highlightColor: Colors.white.withOpacity(0.05),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DosenDetailKursusScreen(
                                        mataKuliahId: doc.id,
                                        mataKuliahNama: namaMatkul,
                                        mataKuliahKode: kodeMatkul,
                                        kelas: kelas,
                                        semester:
                                            (data['semester'] ?? '').toString(),
                                      ),
                                    ),
                                  );
                                },
                                child: Stack(
                                  children: [
                                    // --- AKSEN LINGKARAN GLOW LATAR BELAKANG ---
                                    Positioned(
                                      right: -20,
                                      bottom: -40,
                                      child: Container(
                                        width: 140,
                                        height: 140,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.12),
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
                                          color: Colors.white.withOpacity(0.06),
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
                                                        .withOpacity(0.22),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Text(
                                                    kodeMatkul,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              if (kodeMatkul.isNotEmpty &&
                                                  kelas.isNotEmpty)
                                                const SizedBox(width: 8),
                                              if (kelas.isNotEmpty &&
                                                  kelas != '-')
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.14),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Text(
                                                    'Kelas $kelas',
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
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
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              height: 1.3,
                                            ),
                                          ),
                                          const SizedBox(height: 12),

                                          // Info Beban SKS Mengajar
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.menu_book_rounded,
                                                size: 14,
                                                color: Colors.white
                                                    .withOpacity(0.8),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  sksInfo,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.white
                                                        .withOpacity(0.8),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- EMPTY STATE DENGAN SENTUHAN UNGU ---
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
