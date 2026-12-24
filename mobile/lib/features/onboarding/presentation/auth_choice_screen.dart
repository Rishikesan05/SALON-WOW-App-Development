import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import 'widgets/arrow_right_icon.dart';

/// Screen 03: Auth Choice Screen (matched to Figma node 10:121).
/// Displays location badge, brand emblem, Log in CTA (to Screen 04),
/// and Create account CTA with status feedback while Screen 07 is pending.
class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  void _handleCreateAccountTap(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          content: Text(
            'Account registration is coming soon.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── Top Location Pill ("PAMBAHINNA") ───
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEEEA),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CustomPaint(
                            size: Size(10.67, 13.33),
                            painter: _LocationPinPainter(),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'PAMBAHINNA',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF444748),
                              letterSpacing: 0.275,
                              height: 14 / 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ─── Centered Emblem, Copy & Auth Buttons ───
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 112,
                                height: 112,
                                child: Center(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.pureBlack
                                              .withValues(alpha: 0.08),
                                          blurRadius: 14,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.asset(
                                        'assets/images/salon_wow_logo.png',
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        semanticLabel: 'Salon WOW Logo',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                              Text(
                                'Welcome to Salon WOW',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.6,
                                  height: 32 / 24,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 270),
                                child: Text(
                                  'Book your next appointment with\nease.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.neutralSubtext,
                                    height: 24.38 / 15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),

                              // ─── Primary CTA (Log in) + Secondary CTA (Create account) ───
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Column(
                                  children: [
                                    Material(
                                      color: AppColors.pureBlack,
                                      borderRadius: BorderRadius.circular(8),
                                      elevation: 1,
                                      shadowColor: AppColors.pureBlack
                                          .withValues(alpha: 0.05),
                                      child: InkWell(
                                        onTap: () => context.push('/login'),
                                        mouseCursor: SystemMouseCursors.click,
                                        borderRadius: BorderRadius.circular(8),
                                        child: SizedBox(
                                          width: double.infinity,
                                          height: 50,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Log in',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                  letterSpacing: 0.375,
                                                  height: 20 / 15,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const ArrowRightIcon(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.pureBlack
                                                .withValues(alpha: 0.05),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          side: const BorderSide(
                                            color: AppColors.pureBlack,
                                            width: 1,
                                          ),
                                        ),
                                        child: InkWell(
                                          onTap: () =>
                                              _handleCreateAccountTap(context),
                                          mouseCursor: SystemMouseCursors.click,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: 50,
                                            child: Center(
                                              child: Text(
                                                'Create account',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                  letterSpacing: 0.375,
                                                  height: 20 / 15,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders the exact location pin icon from Figma node 10:128 (`assets/icons/location_pin.svg`).
class _LocationPinPainter extends CustomPainter {
  const _LocationPinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 10.6667;
    final sy = size.height / 13.3333;

    final outer = Path()
      ..moveTo(5.33333 * sx, 13.3333 * sy)
      ..cubicTo(
        3.54444 * sx,
        11.8111 * sy,
        2.20833 * sx,
        10.3972 * sy,
        1.325 * sx,
        9.09167 * sy,
      )
      ..cubicTo(
        0.441667 * sx,
        7.78611 * sy,
        0,
        6.57778 * sy,
        0,
        5.46667 * sy,
      )
      ..cubicTo(
        0,
        3.8 * sy,
        0.536111 * sx,
        2.47222 * sy,
        1.60833 * sx,
        1.48333 * sy,
      )
      ..cubicTo(
        2.68056 * sx,
        0.494444 * sy,
        3.92222 * sx,
        0,
        5.33333 * sx,
        0,
      )
      ..cubicTo(
        6.74444 * sx,
        0,
        7.98611 * sx,
        0.494444 * sy,
        9.05833 * sx,
        1.48333 * sy,
      )
      ..cubicTo(
        10.1306 * sx,
        2.47222 * sy,
        10.6667 * sx,
        3.8 * sy,
        10.6667 * sx,
        5.46667 * sy,
      )
      ..cubicTo(
        10.6667 * sx,
        6.57778 * sy,
        10.225 * sx,
        7.78611 * sy,
        9.34167 * sx,
        9.09167 * sy,
      )
      ..cubicTo(
        8.45833 * sx,
        10.3972 * sy,
        7.12222 * sx,
        11.8111 * sy,
        5.33333 * sx,
        13.3333 * sy,
      )
      ..close();

    final innerCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(5.33333 * sx, 5.33333 * sy),
          radius: 1.5 * sx,
        ),
      );

    final pinRing = Path()
      ..moveTo(5.33333 * sx, 11.5667 * sy)
      ..cubicTo(
        6.68889 * sx,
        10.3222 * sy,
        7.69444 * sx,
        9.19167 * sy,
        8.35 * sx,
        8.175 * sy,
      )
      ..cubicTo(
        9.00556 * sx,
        7.15833 * sy,
        9.33333 * sx,
        6.25556 * sy,
        9.33333 * sx,
        5.46667 * sy,
      )
      ..cubicTo(
        9.33333 * sx,
        4.25556 * sy,
        8.94722 * sx,
        3.26389 * sy,
        8.175 * sx,
        2.49167 * sy,
      )
      ..cubicTo(
        7.40278 * sx,
        1.71944 * sy,
        6.45556 * sx,
        1.33333 * sy,
        5.33333 * sx,
        1.33333 * sy,
      )
      ..cubicTo(
        4.21111 * sx,
        1.33333 * sy,
        3.26389 * sx,
        1.71944 * sy,
        2.49167 * sx,
        2.49167 * sy,
      )
      ..cubicTo(
        1.71944 * sx,
        3.26389 * sy,
        1.33333 * sx,
        4.25556 * sy,
        1.33333 * sx,
        5.46667 * sy,
      )
      ..cubicTo(
        1.33333 * sx,
        6.25556 * sy,
        1.66111 * sx,
        7.15833 * sy,
        2.31667 * sx,
        8.175 * sy,
      )
      ..cubicTo(
        2.97222 * sx,
        9.19167 * sy,
        3.97778 * sx,
        10.3222 * sy,
        5.33333 * sx,
        11.5667 * sy,
      )
      ..close();

    final combined = Path.combine(
      PathOperation.difference,
      outer,
      pinRing,
    );
    final finalPin = Path.combine(
      PathOperation.union,
      combined,
      innerCut,
    );

    final paint = Paint()
      ..color = AppColors.goldMuted
      ..style = PaintingStyle.fill;

    canvas.drawPath(finalPin, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
