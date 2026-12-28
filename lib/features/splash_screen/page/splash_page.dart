import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fixhome/features/select_language/page/select_language_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _loadingController;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              LanguagePage(),

          transitionDuration: const Duration(milliseconds: 500),

          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            // Nền và các họa tiết trang trí.
            Positioned.fill(
              child: CustomPaint(painter: SplashBackgroundPainter()),
            ),

            // Logo và tên ứng dụng.
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo FixHome.
                  const FixHomeLogo(),

                  const SizedBox(height: 26),

                  // Tên ứng dụng.
                  const Text(
                    'FixHome',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1642B5),
                      letterSpacing: -1.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Slogan.
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Kết nối thợ chuẩn • An tâm mọi nhà',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF596991),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading ở phía dưới.
          ],
        ),
      ),
    );
  }
}

// ======================================================
// LOGO FIXHOME
// ======================================================

class FixHomeLogo extends StatelessWidget {
  const FixHomeLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 122,
      height: 122,
      decoration: BoxDecoration(
        color: const Color(0xFF123BAA),
        borderRadius: BorderRadius.circular(27),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1642B5).withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Hình thoi xanh phía sau dấu X.
          Transform.rotate(
            angle: 0.785,
            child: Container(
              width: 53,
              height: 35,
              decoration: BoxDecoration(
                color: const Color(0xFF1760CF),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // Dấu X màu vàng cam.
          Transform.rotate(
            angle: -0.785,
            child: Container(
              width: 76,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB52E),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          Transform.rotate(
            angle: 0.785,
            child: Container(
              width: 76,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB52E),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Chấm xanh lá.
          Positioned(
            top: 30,
            right: 31,
            child: Container(
              width: 13,
              height: 13,
              decoration: const BoxDecoration(
                color: Color(0xFF14B98A),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// VẼ NỀN SPLASH SCREEN
// ======================================================

class SplashBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Nền gradient.
    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE8F0FF), Color(0xFFF9FAFF), Color(0xFFEAF1FF)],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), backgroundPaint);

    // Các đường cong góc trên bên trái.
    final arcPaint = Paint()
      ..color = const Color(0xFF8EB3FF).withOpacity(0.30)
      ..style = PaintingStyle.fill;

    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(width * 0.54, 0)
      ..quadraticBezierTo(width * 0.40, height * 0.13, 0, height * 0.18)
      ..close();

    canvas.drawPath(topPath, arcPaint);

    final secondArcPaint = Paint()
      ..color = const Color(0xFFADC8FF).withOpacity(0.20)
      ..style = PaintingStyle.fill;

    final secondPath = Path()
      ..moveTo(0, 0)
      ..lineTo(width * 0.70, 0)
      ..quadraticBezierTo(width * 0.52, height * 0.16, 0, height * 0.22)
      ..close();

    canvas.drawPath(secondPath, secondArcPaint);

    // Hình mái nhà phía dưới bên phải.
    final housePaint = Paint()
      ..color = const Color(0xFF8EB3FF).withOpacity(0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final housePath = Path()
      ..moveTo(width * 0.45, height * 0.77)
      ..lineTo(width * 0.77, height * 0.64)
      ..lineTo(width * 1.08, height * 0.77);

    canvas.drawPath(housePath, housePaint);

    // Thân nhà.
    final bodyPaint = Paint()
      ..color = const Color(0xFF8EB3FF).withOpacity(0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 36;

    canvas.drawLine(
      Offset(width * 0.50, height * 0.76),
      Offset(width * 0.50, height * 0.90),
      bodyPaint,
    );

    // Cửa sổ nhà gồm 4 ô.
    final windowPaint = Paint()
      ..color = const Color(0xFF8EB3FF).withOpacity(0.28);

    for (int row = 0; row < 2; row++) {
      for (int col = 0; col < 2; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              width * 0.70 + col * 42,
              height * 0.73 + row * 42,
              30,
              30,
            ),
            const Radius.circular(7),
          ),
          windowPaint,
        );
      }
    }

    // Sóng màu xanh nhạt phía dưới.
    final wave1Paint = Paint()
      ..color = const Color(0xFFB7D0FF).withOpacity(0.50);

    final wave1 = Path()
      ..moveTo(0, height * 0.87)
      ..quadraticBezierTo(width * 0.50, height * 0.94, width, height * 0.88)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawPath(wave1, wave1Paint);

    // Sóng màu xanh phía dưới cùng.
    final wave2Paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8FB4FF), Color(0xFF3974DC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, height * 0.91, width, height * 0.09));

    final wave2 = Path()
      ..moveTo(0, height * 0.925)
      ..quadraticBezierTo(width * 0.50, height * 0.97, width, height * 0.925)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawPath(wave2, wave2Paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
