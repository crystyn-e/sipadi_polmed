import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;
  final List<IconData> icons;
  final List<String> labels;
  final int? badgeCount;

  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.icons,
    required this.labels,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double itemWidth = size.width / icons.length;

    // --- WARNA UNGU CORPORATE DISINKRONKAN ---
    const Color brandPurple =
        Color(0xFF500078); // Diambil dari kain ungu corporate
    const Color textMuted =
        Color(0xFF64748B); // Abu-abu Slate modern agar kontras di latar putih

    return SizedBox(
      height:
          90, // Dinaikkan sedikit agar memberi ruang aman shadow bagian bawah
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. ANIMATED BACKGROUND (Lengkungan Putih Eksklusif)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 75,
              decoration: BoxDecoration(
                boxShadow: [
                  // Shadow melingkar yang super smooth di sekeliling dock navbar
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                  BoxShadow(
                    color: brandPurple.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutQuart,
                tween: Tween<double>(begin: 0, end: selectedIndex.toDouble()),
                builder: (context, value, child) {
                  return CustomPaint(
                    size: Size(size.width, 75),
                    painter: BottomNavPainter(
                      animValue: value,
                      itemCount: icons.length,
                    ),
                  );
                },
              ),
            ),
          ),

          // 2. FLOATING BOLA (Menggunakan Ungu Corporate yang Tegas)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutQuart,
            left: (itemWidth * selectedIndex) + (itemWidth / 2) - 28,
            top: 4, // Diturunkan sedikit agar proporsional dengan dock baru
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: brandPurple,
                shape: BoxShape.circle,
                boxShadow: [
                  // Efek glow ungu di bawah bola mengambang
                  BoxShadow(
                    color: brandPurple.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                icons[selectedIndex],
                color: Colors.white,
                size: 24,
              ),
            ),
          ),

          // 3. MENU ITEMS
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 75,
            child: Row(
              children: List.generate(icons.length, (index) {
                final isSelected = selectedIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTap(index),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Ruang penahan agar text/icon tidak tertabrak bola floating
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: isSelected ? 34 : 0,
                        ),
                        if (!isSelected)
                          Icon(
                            icons[index],
                            color: textMuted,
                            size: 23,
                          ),
                        const SizedBox(height: 5),
                        Text(
                          labels[index],
                          style: TextStyle(
                            color: isSelected ? brandPurple : textMuted,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            fontSize: 11,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class BottomNavPainter extends CustomPainter {
  final double animValue;
  final int itemCount;

  BottomNavPainter({
    required this.animValue,
    required this.itemCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Paint khusus untuk memisahkan garis atas navigasi agar terlihat berdimensi
    final borderPaint = Paint()
      ..color = const Color(0xFFE2E8F0) // Abu-abu Slate tipis penanda batas
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final path = Path();
    final double itemWidth = size.width / itemCount;
    final double centerX = (itemWidth * animValue) + (itemWidth / 2);

    const double holeWidth =
        88.0; // Diperlebar sedikit agar lengkungan lebih dinamis
    const double holeDepth = 34.0;

    path.moveTo(0, 0);
    path.lineTo(centerX - holeWidth / 2, 0);

    // Lengkungan Masuk
    path.cubicTo(
      centerX - holeWidth / 3,
      0,
      centerX - holeWidth / 4,
      holeDepth,
      centerX,
      holeDepth,
    );

    // Lengkungan Keluar
    path.cubicTo(
      centerX + holeWidth / 4,
      holeDepth,
      centerX + holeWidth / 3,
      0,
      centerX + holeWidth / 2,
      0,
    );

    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    // Render Background Putih Utama
    canvas.drawPath(path, paint);

    // RENDER OUTLINE ATAS: Membuat garis pembatas melengkung yang presisi dengan background utama
    final borderPath = Path();
    borderPath.moveTo(0, 0);
    borderPath.lineTo(centerX - holeWidth / 2, 0);
    borderPath.cubicTo(
      centerX - holeWidth / 3,
      0,
      centerX - holeWidth / 4,
      holeDepth,
      centerX,
      holeDepth,
    );
    borderPath.cubicTo(
      centerX + holeWidth / 4,
      holeDepth,
      centerX + holeWidth / 3,
      0,
      centerX + holeWidth / 2,
      0,
    );
    borderPath.lineTo(size.width, 0);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant BottomNavPainter oldDelegate) {
    return oldDelegate.animValue != animValue;
  }
}
