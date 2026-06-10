import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'widgets/custom_button.dart';
import 'widgets/custom_background.dart';
import 'screens/mahasiswa/main_screen.dart';
import 'screens/dosen/main_screen.dart';
import 'screens/host/host_panel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  // --- PALET WARNA BARU (DEEP CORPORATE PURPLE) ---
  // Warna ungu profesional yang teduh, matang, dan berkelas, setara standar UI/UX global.
  static const Color brandPurple =
      Color(0xFF500078); // Ungu Corporate (Hanya untuk aksen & tombol)
  static const Color brandFocus =
      Color(0xFF320050); // Ungu Tua saat form ditekan/aktif
  static const Color textDark =
      Color(0xFF0F172A); // Slate Dark (Hitam pekat premium untuk teks judul)
  static const Color textLabel =
      Color(0xFF475569); // Muted Slate untuk nama label (NPM/Password)
  static const Color textMuted =
      Color(0xFF94A3B8); // Abu-abu soft untuk placeholder/hint text
  static const Color borderColor =
      Color(0xFFCBD5E1); // Abu-abu standar industri untuk pembatas form

  // --- TEMPAT GANTI FOTO / LOGO BEBAS ---
  final String _logoPath = 'assets/images/logo-polmed.png';

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String username = _usernameController.text.trim();
      String password = _passwordController.text.trim();

      // 1. CEK HOST
      if (username == 'admin_sipadi' && password == 'Admin123!') {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HostPanel()),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // 2. CEK MAHASISWA
      else if (username.length == 10 &&
          RegExp(r'^[0-9]+$').hasMatch(username)) {
        String email = '$username@student.polmed.ac.id';
        final userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        if (userCredential.user != null) {
          final userDoc = await FirebaseFirestore.instance
              .collection('mahasiswa')
              .doc(username)
              .get();

          if (userDoc.exists) {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const MahasiswaMainScreen()),
              );
            }
          } else {
            _showError('Data mahasiswa tidak ditemukan');
            await FirebaseAuth.instance.signOut();
          }
        }
      }

      // 3. CEK DOSEN
      else if (username.length == 18 &&
          RegExp(r'^[0-9]+$').hasMatch(username)) {
        String email = '$username@lecturer.polmed.ac.id';
        final userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        if (userCredential.user != null) {
          final userDoc = await FirebaseFirestore.instance
              .collection('dosen')
              .doc(username)
              .get();

          if (userDoc.exists) {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const DosenMainScreen()),
              );
            }
          } else {
            _showError('Data dosen tidak ditemukan');
            await FirebaseAuth.instance.signOut();
          }
        }
      } else {
        _showError('Username atau password salah');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        _showError('Akun tidak ditemukan');
      } else if (e.code == 'wrong-password') {
        _showError('Password salah');
      } else {
        _showError('Login gagal: ${e.message}');
      }
    } catch (e) {
      _showError('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomBackground(
      child: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // LOGO BEBAS (Bentuk Asli Tanpa Background Warna/Lingkaran kaku)
                Container(
                  constraints: const BoxConstraints(
                    maxHeight: 100,
                    maxWidth: 220,
                  ),
                  child: Image.network(
                    _logoPath,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(
                            color: brandPurple, strokeWidth: 2),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.image_rounded,
                        size: 64,
                        color: textMuted),
                  ),
                ),

                const SizedBox(height: 16),

                // JUDUL UTAMA (Menggunakan Hitam Slate yang Tegas dan Elegan)
                const Text(
                  'SIPADI',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Masuk untuk melanjutkan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textLabel,
                  ),
                ),

                const SizedBox(height: 40),

                // AREA FORM YANG BERSIH & SEIMBANG (Meniru Referensi image_2.png)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label Nama Pengguna
                    const Text(
                      'Nama Pengguna',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textLabel,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _usernameController,
                      style: const TextStyle(
                          fontSize: 15,
                          color: textDark,
                          fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Nama Pengguna',
                        hintStyle: const TextStyle(
                            color: textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w400),
                        // Menggunakan warna Ungu Corporate HANYA untuk icon penanda
                        prefixIcon: const Icon(Icons.person_rounded,
                            color: brandPurple, size: 20),
                        filled: true,
                        fillColor: Colors.white, // Latar belakang putih bersih
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 18, horizontal: 16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: borderColor, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: brandFocus,
                              width: 2), // Efek menyala pas aktif
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: Color(0xFFEF4444), width: 1.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: Color(0xFFEF4444), width: 2),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Nama pengguna wajib diisi';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Label Password
                    const Text(
                      'Kata Sandi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textLabel,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(
                          fontSize: 15,
                          color: textDark,
                          fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Kata Sandi',
                        hintStyle: const TextStyle(
                            color: textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w400),
                        prefixIcon: const Icon(Icons.vpn_key_rounded,
                            color: brandPurple, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            // Warna mata non-aktif mengikuti tema netral
                            color: textMuted,
                            size: 20,
                          ),
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 18, horizontal: 16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: borderColor, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: brandFocus, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: Color(0xFFEF4444), width: 1.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: Color(0xFFEF4444), width: 2),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi wajib diisi';
                        }
                        return null;
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 36),

                // 4. TOMBOL LOGIN (Sinkron dengan warna Ungu Corporate baru)
                Theme(
                  data: Theme.of(context).copyWith(
                    elevatedButtonTheme: ElevatedButtonThemeData(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandPurple,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  child: CustomButton(
                    text: 'Log in',
                    onPressed: _handleLogin,
                    isLoading: _isLoading,
                  ),
                ),

                const SizedBox(height: 54),

                // 5. FOOTER ASLI & BERSIH
                const Text(
                  'POLITEKNIK NEGERI MEDAN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sistem Pembelajaran Digital © 2026',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
