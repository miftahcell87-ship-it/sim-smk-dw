import 'package:flutter/material.dart';

/// Utilitas pendukung Responsive / Adaptive Layout untuk Flutter Multiplatform
/// (Desktop Windows/macOS/Linux, Web Chrome/Edge, dan Mobile Android/iOS)
class Responsive {
  /// Batas lebar layar perangkat mobile (< 768px)
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 768;

  /// Batas lebar layar tablet (768px <= width < 1100px)
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 768 &&
      MediaQuery.of(context).size.width < 1100;

  /// Batas lebar layar desktop / web browser widescreen (>= 1100px)
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1100;

  /// Lebar layar aktif
  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  /// Tinggi layar aktif
  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;

  /// Kalkulator jumlah kolom grid dinamis berdasarkan resolusi layar
  static int getGridCount(
    BuildContext context, {
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
    int widescreen = 6,
  }) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1440) return widescreen;
    if (w >= 1100) return desktop;
    if (w >= 768) return tablet;
    return mobile;
  }
}

/// Widget pembungkus konten agar tidak terlalu melebar (max-width) di layar desktop & web
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1360,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: Responsive.isDesktop(context) ? 24 : 16,
                vertical: Responsive.isDesktop(context) ? 20 : 12,
              ),
          child: child,
        ),
      ),
    );
  }
}

/// Widget builder adaptif untuk render layout berbeda pada mobile, tablet, dan desktop
class ResponsiveBuilder extends StatelessWidget {
  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    if (Responsive.isDesktop(context)) {
      return desktop(context);
    }
    if (Responsive.isTablet(context) && tablet != null) {
      return tablet!(context);
    }
    return mobile(context);
  }
}
