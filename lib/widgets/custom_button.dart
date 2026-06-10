import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // --- KONFIGURASI WARNA UNGU CORPORATE BARU (Dari image_0.png) ---
    const Color brandPurple = Color(0xFF500078);
    const Color textLight = Colors.white;

    // 1. TAMPILAN JIKA TOMBOL BERBENTUK OUTLINED (Hanya Garis Tepi)
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: brandPurple,
                ),
              )
            : (icon != null ? Icon(icon, size: 20) : const SizedBox.shrink()),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700, // Teks tebal profesional
            letterSpacing: 0.3,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: brandPurple,
          side: const BorderSide(
              color: brandPurple, width: 1.5), // Garis tebal proporsional
          minimumSize: const Size(
              double.infinity, 54), // Tinggi dinaikkan ke 54 agar lebih premium
          disabledForegroundColor: brandPurple.withOpacity(0.38),
          // side: BorderSide(color: brandPurple.withOpacity(0.12)), // Hilangkan ini karena error di Side
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
                14), // Radius 14 agar serasi dengan form login
          ),
        ),
      );
    }

    // 2. TAMPILAN UTAMA (ELEVATED BUTTON / TOMBOL BLOK PADAT - Meniru image_4.png)
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: brandPurple,
        foregroundColor: textLight,
        elevation: 0, // Mengilangkan bayangan bawaan yang kaku
        minimumSize: const Size(double.infinity,
            54), // Tinggi disamakan 54 agar nyaman ditekan jempol
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(14), // Kelengkungan modern yang presisi
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: textLight,
              ),
            )
          : Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight:
                    FontWeight.w700, // Membuat teks tombol menonjol dan tegas
                letterSpacing: 0.3,
              ),
            ),
    );
  }
}
