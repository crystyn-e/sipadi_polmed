import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme.dart';
import '../../../widgets/custom_background.dart';

class MahasiswaAkunScreen extends StatelessWidget {
  const MahasiswaAkunScreen({super.key});

  // --- PREMIUM MINIMALIST COLOR PALETTE ---
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color bgWhitePure = Color(0xFFFFFFFF);

  Future<void> _logout(BuildContext context) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(fontWeight: FontWeight.w800, color: textDark),
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun ini?',
          style: TextStyle(color: textMuted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
                style:
                    TextStyle(color: textMuted, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Ya, Logout',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    String nim = user?.email?.split('@')[0] ?? '';
    final Color brandPurple = AppTheme.deepPurple;

    return CustomBackground(
      child: Scaffold(
        backgroundColor:
            Colors.transparent, // Menjaga kustomisasi latar belakang Anda

        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          title: const Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textDark,
              letterSpacing: -0.5,
            ),
          ),
        ),

        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('mahasiswa')
              .doc(nim)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                  child: CircularProgressIndicator(
                      color: brandPurple, strokeWidth: 2));
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: Text('Data mahasiswa tidak ditemukan.',
                    style: TextStyle(color: textMuted)),
              );
            }

            var data = snapshot.data!.data() as Map<String, dynamic>;
            String namaLengkap = data['nama'] ?? 'Mahasiswa';

            // Ekstrak Inisial Nama Otomatis
            List<String> namaSplit = namaLengkap.split(' ');
            String inisial = namaSplit.length > 1
                ? '${namaSplit[0][0]}${namaSplit[1][0]}'.toUpperCase()
                : namaLengkap[0].toUpperCase();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  // =======================================================
                  // 1. DETAIL AVATAR ATAS (Clean & Luxury)
                  // =======================================================
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: brandPurple.withOpacity(0.3),
                                width: 2.5),
                          ),
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: brandPurple.withOpacity(0.1),
                            child: Text(
                              inisial,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: brandPurple,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          namaLengkap,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mahasiswa Aktif',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: brandPurple,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  // =======================================================
                  // 2. CARD PERSEGI PANJANG PER TEXT/INFORMASI (Sesuai Request)
                  // =======================================================
                  _buildRectangleInfoCard(
                    icon: Icons.badge_rounded,
                    label: 'Nomor Induk Mahasiswa (NIM)',
                    value: data['nim'] ?? '-',
                    iconColor: const Color(0xFF6366F1),
                    bgColor: const Color(0xFFEEF2FF),
                    brandPurple: brandPurple,
                  ),

                  _buildRectangleInfoCard(
                    icon: Icons.account_balance_rounded,
                    label: 'Program Studi',
                    value: data['prodi'] ?? '-',
                    iconColor: const Color(0xFF0D9488),
                    bgColor: const Color(0xFFF0FDFA),
                    brandPurple: brandPurple,
                  ),

                  _buildRectangleInfoCard(
                    icon: Icons.mail_rounded,
                    label: 'Alamat Email Institusi',
                    value: data['email'] ?? '-',
                    iconColor: const Color(0xFFDB2777),
                    bgColor: const Color(0xFFFDF2F8),
                    brandPurple: brandPurple,
                  ),

                  const SizedBox(height: 32),

                  // =======================================================
                  // 3. LOGOUT GAYA BARU (Text + Icon Merah Tanpa Box Button kaku)
                  // =======================================================
                  InkWell(
                    onTap: () => _logout(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize
                            .min, // Agar area klik menciut pas di text
                        children: const [
                          Icon(
                            Icons.logout_rounded,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Keluar dari Akun',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Widget pembangun Card Persegi Panjang terpisah untuk tiap-tiap teks informasi
  Widget _buildRectangleInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color bgColor,
    required Color brandPurple,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(
          bottom: 14), // Jarak renggang antar card persegi panjang
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: bgWhitePure,
        borderRadius:
            BorderRadius.circular(18), // Sisi melengkung modern smooth
        border: Border.all(color: brandPurple.withOpacity(0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: brandPurple.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Lingkaran Ikon Berwarna Pastel Cerah
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 16),

          // Konten Teks di dalam Persegi Panjang
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
