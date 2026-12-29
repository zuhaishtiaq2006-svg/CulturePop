import 'dart:math';
import 'package:flutter/material.dart';
import '../models/postcard.dart';
import '../theme/app_theme.dart';
import 'app_network_image.dart';

/// Shared postcard visual definitions (filters + frame styles) so Studio
/// and Profile always render saved postcards identically.
class PostcardVisuals {
  PostcardVisuals._();

  static const List<String> filterNames = [
    'Original',
    'Vintage',
    'Golden Hour',
    'Cool Mist',
    'Rose Glow',
    'Classic Noir',
  ];

  static const List<String> frameNames = [
    'Polaroid',
    'Airmail',
    'Sunset Gold',
    'Midnight',
  ];

  static ColorFilter? colorFilterFor(int index) {
    switch (index) {
      case 1: // Vintage Warm
        return ColorFilter.mode(
          const Color(0xFFD97706).withValues(alpha: 0.22),
          BlendMode.colorBurn,
        );
      case 2: // Golden Hour
        return ColorFilter.mode(
          const Color(0xFFFB923C).withValues(alpha: 0.28),
          BlendMode.overlay,
        );
      case 3: // Cool Mist
        return ColorFilter.mode(
          const Color(0xFF38BDF8).withValues(alpha: 0.22),
          BlendMode.softLight,
        );
      case 4: // Rose Glow
        return ColorFilter.mode(
          const Color(0xFFF472B6).withValues(alpha: 0.22),
          BlendMode.overlay,
        );
      case 5: // Classic Noir (grayscale matrix)
        return const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 1, 0,
        ]);
      default:
        return null;
    }
  }

  static String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = months[(date.month - 1).clamp(0, 11)];
    return '$m ${date.day}, ${date.year}';
  }

  static Widget applyFilter(int filterIndex, Widget child) {
    final filter = colorFilterFor(filterIndex);
    if (filter == null) return child;
    return ColorFiltered(colorFilter: filter, child: child);
  }

  static BoxDecoration frameDecoration(int frameStyle, bool isDark) {
    switch (frameStyle) {
      case 1: // Airmail
        return BoxDecoration(
          color: isDark ? const Color(0xFF1D2434) : const Color(0xFFFFFCF7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE63946), width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.1),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        );
      case 2: // Sunset Gold
        return BoxDecoration(
          color: isDark ? const Color(0xFF1E1A14) : const Color(0xFFFFFBF0),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gold, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        );
      case 3: // Midnight Ink
        return BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF475569), width: 1.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        );
      default: // Classic Polaroid
        return BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.09),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        );
    }
  }

  static bool isDarkFrame(int frameStyle, bool appIsDark) =>
      frameStyle == 3 || appIsDark;
}

/// Interactive 3D-flippable postcard showing photo front & handwritten airmail back.
class FlippablePostcard extends StatefulWidget {
  final Postcard postcard;
  final bool showBack;
  final VoidCallback? onTapFlip;

  const FlippablePostcard({
    super.key,
    required this.postcard,
    this.showBack = false,
    this.onTapFlip,
  });

  @override
  State<FlippablePostcard> createState() => _FlippablePostcardState();
}

class _FlippablePostcardState extends State<FlippablePostcard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: widget.showBack ? 1.0 : 0.0,
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic);
  }

  @override
  void didUpdateWidget(covariant FlippablePostcard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showBack != oldWidget.showBack) {
      if (widget.showBack) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: widget.onTapFlip,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          final angle = _anim.value * pi;
          final isFront = angle < pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: isFront
                ? _buildFront(isDark)
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _buildBack(isDark),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildAirmailStripe() {
    return SizedBox(
      height: 7,
      width: double.infinity,
      child: CustomPaint(painter: _AirmailStripePainter()),
    );
  }

  Widget _buildFront(bool appIsDark) {
    final p = widget.postcard;
    final darkCard = PostcardVisuals.isDarkFrame(p.frameStyle, appIsDark);
    final textColor = darkCard ? AppColors.darkTextPrimary : AppColors.navyInk;
    final subColor =
        darkCard ? AppColors.darkTextSecondary : AppColors.navyLight;

    return Container(
      width: double.infinity,
      decoration: PostcardVisuals.frameDecoration(p.frameStyle, appIsDark),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p.frameStyle == 1) _buildAirmailStripe(),
          Stack(
            children: [
              SizedBox(
                height: 196,
                width: double.infinity,
                child: PostcardVisuals.applyFilter(
                  p.filterIndex,
                  AppNetworkImage(
                    imageUrl: p.imageUrl,
                    fit: BoxFit.cover,
                    placeholderLabel: p.countryName,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${p.countryEmoji} ${p.countryName}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      p.stickerIcon,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    PostcardVisuals.filterNames[
                        p.filterIndex.clamp(0, PostcardVisuals.filterNames.length - 1)],
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p.recipient.trim().isNotEmpty) ...[
                        Text(
                          'To: ${p.recipient.trim()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.coral,
                          ),
                        ),
                        const SizedBox(height: 3),
                      ],
                      Text(
                        p.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                          height: 1.4,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '— ${p.sender}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: AppColors.coral,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            PostcardVisuals.formatDate(p.date),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: subColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _buildStamp(p, darkCard),
              ],
            ),
          ),
          if (p.frameStyle == 1) _buildAirmailStripe(),
        ],
      ),
    );
  }

  Widget _buildBack(bool appIsDark) {
    final p = widget.postcard;
    final darkCard = PostcardVisuals.isDarkFrame(p.frameStyle, appIsDark);
    final textColor = darkCard ? AppColors.darkTextPrimary : AppColors.navyInk;
    final subColor =
        darkCard ? AppColors.darkTextSecondary : AppColors.navyLight;
    final dividerColor = darkCard
        ? Colors.white.withValues(alpha: 0.14)
        : AppColors.navyInk.withValues(alpha: 0.14);

    return Container(
      width: double.infinity,
      height: 332,
      decoration: PostcardVisuals.frameDecoration(p.frameStyle, appIsDark),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (p.frameStyle == 1) _buildAirmailStripe(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'AIR MAIL • POSTCARD',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.8,
                          color: AppColors.coral,
                        ),
                      ),
                      Text(
                        PostcardVisuals.formatDate(p.date),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: subColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left: Message
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.stickerIcon}  Dear ${p.recipient.trim().isNotEmpty ? p.recipient.trim() : 'Friend'},',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.coral,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Text(
                                    p.message,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.55,
                                      fontStyle: FontStyle.italic,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'With love,\n${p.sender}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1.2,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          color: dividerColor,
                        ),
                        // Right: Stamp & Address Lines
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildStamp(p, darkCard),
                              const Spacer(),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'DESTINATION',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.1,
                                    color: subColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${p.countryEmoji} ${p.countryName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (int i = 0; i < 3; i++) ...[
                                Container(
                                  height: 1,
                                  width: double.infinity,
                                  color: dividerColor,
                                ),
                                const SizedBox(height: 14),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: Text(
                      'Tap card to flip back 🔄',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: subColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (p.frameStyle == 1) _buildAirmailStripe(),
        ],
      ),
    );
  }

  Widget _buildStamp(Postcard p, bool darkCard) {
    return Container(
      width: 68,
      height: 80,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: darkCard
            ? AppColors.darkCardBorder.withValues(alpha: 0.7)
            : AppColors.coralLight,
        border: Border.all(color: AppColors.coral, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(p.countryEmoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 2),
          Text(
            p.stampTitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w900,
              color: AppColors.coral,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '〰 AIRMAIL 〰',
            style: TextStyle(
              fontSize: 5.5,
              fontWeight: FontWeight.w800,
              color: darkCard
                  ? AppColors.darkTextSecondary
                  : AppColors.navyLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _AirmailStripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const stripeW = 14.0;
    const gap = 8.0;
    final red = Paint()..color = const Color(0xFFE63946);
    final blue = Paint()..color = const Color(0xFF1D4ED8);
    final bg = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    double x = -size.height;
    int idx = 0;
    while (x < size.width + size.height) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + size.height, 0)
        ..lineTo(x + size.height + stripeW, 0)
        ..lineTo(x + stripeW, size.height)
        ..close();
      canvas.drawPath(path, idx.isEven ? red : blue);
      x += stripeW + gap;
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
