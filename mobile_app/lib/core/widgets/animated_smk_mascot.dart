import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/responsive_layout.dart';

/// Banner Animasi Khas Anak Sekolah SMK SAS dengan Maskot 3D & Efek Floating Interaktif
class AnimatedSmkMascotBanner extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onActionTap;
  final String? actionLabel;

  const AnimatedSmkMascotBanner({
    super.key,
    this.title = 'SMK BISA! SMK HEBAT! 🚀',
    this.subtitle = 'Portal Terpadu Pembelajaran Vokasi, Praktikum Bengkel & Digitalisasi SMK SAS.',
    this.onActionTap,
    this.actionLabel,
  });

  @override
  State<AnimatedSmkMascotBanner> createState() => _AnimatedSmkMascotBannerState();
}

class _AnimatedSmkMascotBannerState extends State<AnimatedSmkMascotBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _floatAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -4.0, end: 6.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutSine),
    );

    _glowAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);

    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF0F172A), // Dark navy
                Color(0xFF1E293B), // Slate
                Color(0xFF1E3A8A), // Royal blue accent
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withOpacity(_glowAnimation.value * 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(0.12),
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Ambient Decorative Glow Shapes in Background
              Positioned(
                right: -40,
                top: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF38BDF8).withOpacity(0.15),
                  ),
                ),
              ),
              Positioned(
                left: -30,
                bottom: -30,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF59E0B).withOpacity(0.12),
                  ),
                ),
              ),

              // Content Layout
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 28 : 20,
                  vertical: isDesktop ? 24 : 18,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Text Column
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Tag Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.accent.withOpacity(0.4)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.school, size: 14, color: AppColors.accent),
                                SizedBox(width: 6),
                                Text(
                                  'SMK SAS EXCELLENCE',
                                  style: TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Title
                          Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: isDesktop ? 22 : (isTablet ? 19 : 17),
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Subtitle
                          Text(
                            widget.subtitle,
                            style: TextStyle(
                              fontSize: isDesktop ? 13 : 11.5,
                              color: Colors.white.withOpacity(0.85),
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 14),

                          // Tags Row
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _buildPillTag('⚡ Presensi RFID', const Color(0xFF10B981)),
                              _buildPillTag('🔧 Bengkel TEFA', const Color(0xFFF97316)),
                              _buildPillTag('💻 Lab CBT & AI', const Color(0xFF38BDF8)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Floating 3D Animated Mascot Illustration
                    Expanded(
                      flex: 4,
                      child: Transform.translate(
                        offset: Offset(0, _floatAnimation.value),
                        child: Container(
                          height: isDesktop ? 150 : 130,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/smk_students_hero.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) {
                              return Container(
                                color: AppColors.primaryLight,
                                child: const Center(
                                  child: Icon(Icons.people_alt, color: Colors.white, size: 40),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPillTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
