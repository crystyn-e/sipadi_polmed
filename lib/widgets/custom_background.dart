import 'package:flutter/material.dart';

/// CustomBackground versi Luxury HD dengan Latar Putih Bersih Premium
/// Menggunakan warna dasar putih murni (#FFFFFF) yang dikombinasikan dengan
/// aksen ambient glow ungu halus agar tampilan tidak flat dan tetap elegan.
class CustomBackground extends StatelessWidget {
  /// Konten utama yang akan ditampilkan di atas latar belakang.
  final Widget child;

  const CustomBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Mengambil ukuran layar untuk memposisikan dekorasi background secara presisi
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // MENGGUNAKAN WARNA PUTIH BERSIH MURNI (Sama seperti Mobile JKN BPJS)
      backgroundColor: const Color(0xFFFFFFFF),

      // Menjaga tata letak tetap stabil saat keyboard muncul di perangkat mobile.
      resizeToAvoidBottomInset:
          true, // Diubah ke true agar saat ketik password, layar bisa sedikit bergeser otomatis dan tidak menutupi tombol masuk

      body: Stack(
        children: [
          // -------------------------------------------------------------------
          // LAYER DEKORASI BACKGROUND (Membuat tampilan Putih Bersih tapi TIDAK FLAT)
          // -------------------------------------------------------------------

          // 1. Ambient Glow Ungu Lembut di Sudut Kanan Atas
          Positioned(
            top: -screenWidth * 0.4,
            right: -screenWidth * 0.3,
            child: Container(
              width: screenWidth * 0.9,
              height: screenWidth * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF6B21A8)
                        .withOpacity(0.06), // Ungu Velvet Plum tipis sekali
                    const Color(0xFF6B21A8)
                        .withOpacity(0.00), // Memudar transparan
                  ],
                ),
              ),
            ),
          ),

          // 2. Ambient Glow Ungu Lembut di Sudut Kiri Bawah
          Positioned(
            bottom: -screenWidth * 0.5,
            left: -screenWidth * 0.4,
            child: Container(
              width: screenWidth * 1.1,
              height: screenWidth * 1.1,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF6B21A8)
                        .withOpacity(0.04), // Semburan ungu super halus
                    const Color(0xFF6B21A8).withOpacity(0.00),
                  ],
                ),
              ),
            ),
          ),

          // -------------------------------------------------------------------
          // LAYER KONTEN UTAMA
          // -------------------------------------------------------------------
          Positioned.fill(
            child: SafeArea(
              // Menghapus SafeArea ganda jika di login_screen sudah ada SafeArea
              // Namun jika ingin tetap aman dari notch, kita biarkan membungkus child.
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
