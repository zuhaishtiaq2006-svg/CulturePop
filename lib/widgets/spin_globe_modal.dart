import 'dart:math';
import 'package:flutter/material.dart';
import '../models/country.dart';
import '../theme/app_theme.dart';

/// Shows an animated "Spin the Globe" mystery destination wheel modal.
Future<void> showSpinGlobeModal(
  BuildContext context, {
  required List<Country> countries,
  required ValueChanged<Country> onExploreCountry,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SpinGlobeSheet(
      countries: countries,
      onExploreCountry: onExploreCountry,
    ),
  );
}

class _SpinGlobeSheet extends StatefulWidget {
  final List<Country> countries;
  final ValueChanged<Country> onExploreCountry;

  const _SpinGlobeSheet({
    required this.countries,
    required this.onExploreCountry,
  });

  @override
  State<_SpinGlobeSheet> createState() => _SpinGlobeSheetState();
}

class _SpinGlobeSheetState extends State<_SpinGlobeSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Animation<double>? _spinAnimation;
  double _currentAngle = 0.0;
  bool _isSpinning = false;
  Country? _winner;
  late List<Country> _wheelCountries;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // Show up to 12 diverse slices on the wheel for crisp legibility.
    if (widget.countries.length <= 12) {
      _wheelCountries = List<Country>.from(widget.countries);
    } else {
      final shuffled = List<Country>.from(widget.countries)..shuffle(_random);
      _wheelCountries = shuffled.take(12).toList();
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..addListener(() {
        setState(() {
          _currentAngle = _spinAnimation?.value ?? 0.0;
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spinWheel() {
    if (_isSpinning || _wheelCountries.isEmpty) return;

    final count = _wheelCountries.length;
    final sliceAngle = (2 * pi) / count;
    final targetIndex = _random.nextInt(count);

    // Pointer sits at the top (-pi / 2). Align target slice center directly under it.
    final fullTurns = (4 + _random.nextInt(3)) * 2 * pi;
    final targetSliceCenter = (targetIndex + 0.5) * sliceAngle;
    final desiredMod = (-pi / 2 - targetSliceCenter) % (2 * pi);
    final currentMod = _currentAngle % (2 * pi);
    double delta = desiredMod - currentMod;
    if (delta < 0) delta += 2 * pi;

    final endAngle = _currentAngle + fullTurns + delta;

    setState(() {
      _isSpinning = true;
      _winner = null;
    });

    _spinAnimation = Tween<double>(
      begin: _currentAngle,
      end: endAngle,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutQuart,
      ),
    );

    _controller.forward(from: 0.0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _isSpinning = false;
        _winner = _wheelCountries[targetIndex];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: isDark
            ? const Border(
                top: BorderSide(color: AppColors.darkCardBorder, width: 1.2),
              )
            : null,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.getSubtext(context).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkCoralLight
                      : AppColors.coralLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'MYSTERY DESTINATION ✦',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: AppColors.getCoral(context),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Spin the Globe',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.getText(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Let serendipity pick your next cultural escape!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.getSubtext(context),
                ),
              ),

              const SizedBox(height: 20),

              // Spinning Wheel with Top Pointer
              SizedBox(
                width: 266,
                height: 274,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Wheel
                    Positioned(
                      top: 12,
                      child: Transform.rotate(
                        angle: _currentAngle,
                        child: SizedBox(
                          width: 252,
                          height: 252,
                          child: CustomPaint(
                            painter: _GlobeWheelPainter(
                              countries: _wheelCountries,
                              isDark: isDark,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Center Hub
                    Positioned(
                      top: 12 + 126 - 24,
                      child: GestureDetector(
                        onTap: _spinWheel,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark
                                ? AppColors.darkBackground
                                : Colors.white,
                            border: Border.all(
                              color: AppColors.getCoral(context),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('🌍', style: TextStyle(fontSize: 22)),
                          ),
                        ),
                      ),
                    ),

                    // Top Pointer Arrow
                    Positioned(
                      top: 0,
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 40,
                        color: AppColors.getCoral(context),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Winner Reveal Card
              if (_winner != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBackground
                        : AppColors.warmCream,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _winner!.primaryColor.withValues(alpha: 0.55),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(_winner!.flagEmoji,
                          style: const TextStyle(fontSize: 34)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You landed on ${_winner!.name}!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.getText(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _winner!.motto,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.getSubtext(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Action Buttons
              if (_winner == null)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSpinning ? null : _spinWheel,
                    icon: const Icon(Icons.casino_rounded, size: 20),
                    label: Text(
                      _isSpinning ? 'SPINNING...' : 'SPIN THE GLOBE',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.getCoral(context),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _spinWheel,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text(
                            'Spin Again',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.getText(context),
                            side: BorderSide(
                              color: isDark
                                  ? AppColors.darkCardBorder
                                  : AppColors.creamAccent,
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final chosen = _winner!;
                            Navigator.pop(context);
                            widget.onExploreCountry(chosen);
                          },
                          icon: const Icon(Icons.flight_takeoff_rounded,
                              size: 18),
                          label: const Text(
                            'Explore Now',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.getCoral(context),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlobeWheelPainter extends CustomPainter {
  final List<Country> countries;
  final bool isDark;

  _GlobeWheelPainter({required this.countries, required this.isDark});

  static const List<Color> _palette = [
    Color(0xFFE76F51),
    Color(0xFF2A9D8F),
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFEA580C),
    Color(0xFF6366F1),
    Color(0xFFDC2626),
    Color(0xFF14B8A6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final count = countries.length;
    if (count == 0) return;

    final sliceAngle = (2 * pi) / count;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (int i = 0; i < count; i++) {
      final startAngle = i * sliceAngle;
      final paint = Paint()
        ..color = _palette[i % _palette.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sliceAngle, true, paint);

      final divider = Paint()
        ..color = isDark ? AppColors.darkCard : Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawArc(rect, startAngle, sliceAngle, true, divider);

      // Draw flag emoji near outer rim of slice
      final midAngle = startAngle + sliceAngle / 2;
      final emojiPos = Offset(
        center.dx + cos(midAngle) * (radius * 0.68),
        center.dy + sin(midAngle) * (radius * 0.68),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: countries[i].flagEmoji,
          style: const TextStyle(fontSize: 22),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(emojiPos.dx, emojiPos.dy);
      canvas.rotate(midAngle + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Outer gold rim ring
    final rim = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, rim);
  }

  @override
  bool shouldRepaint(covariant _GlobeWheelPainter oldDelegate) => false;
}
