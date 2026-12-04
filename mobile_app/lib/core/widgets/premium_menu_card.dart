import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Card Menu Premium dengan dukungan Gambar Ikon 3D Khusus & Animasi Hover/Tap
class PremiumMenuCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? assetIcon;
  final IconData? fallbackIcon;
  final Color color;
  final String? badge;
  final VoidCallback onTap;

  const PremiumMenuCard({
    super.key,
    required this.title,
    this.subtitle,
    this.assetIcon,
    this.fallbackIcon,
    this.color = AppColors.primary,
    this.badge,
    required this.onTap,
  });

  @override
  State<PremiumMenuCard> createState() => _PremiumMenuCardState();
}

class _PremiumMenuCardState extends State<PremiumMenuCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()..scale(_isHovered ? 1.04 : 1.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withOpacity(0.6)
                  : Colors.grey.shade200,
              width: _isHovered ? 1.8 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? widget.color.withOpacity(0.22)
                    : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 16 : 8,
                offset: Offset(0, _isHovered ? 6 : 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Main Card Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Icon Box
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: widget.assetIcon != null
                            ? [
                                BoxShadow(
                                  color: widget.color.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: widget.assetIcon != null
                          ? Image.asset(
                              widget.assetIcon!,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) {
                                return Icon(
                                  widget.fallbackIcon ?? Icons.apps,
                                  color: widget.color,
                                  size: 26,
                                );
                              },
                            )
                          : Icon(
                              widget.fallbackIcon ?? Icons.apps,
                              color: widget.color,
                              size: 26,
                            ),
                    ),
                    const SizedBox(height: 8),

                    // Title
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle!,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary.withOpacity(0.8),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              // Optional Ribbon Badge
              if (widget.badge != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
