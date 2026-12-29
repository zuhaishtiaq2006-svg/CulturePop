import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../theme/app_theme.dart';
import '../utils/map_helper.dart';
import '../viewmodels/explore_view_model.dart';
import '../widgets/app_network_image.dart';
import 'country_journal_screen.dart';

class ExploreScreen extends StatelessWidget {
  final List<Country> countries;
  final Function(Country) onToggleBookmark;

  const ExploreScreen({
    super.key,
    required this.countries,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();
    final list = vm.filterCountries(countries);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const filters = ExploreViewModel.filters;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Eyebrow
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCoral.withValues(alpha: 0.2) : AppColors.coralLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'A LITTLE CURIOSITY GOES FAR ✦',
                  style: TextStyle(
                    color: isDark ? AppColors.darkCoral : AppColors.coral,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Title
              Text(
                'Explore the World',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.navyInk,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 16),

              // Search Field
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: isDark ? Border.all(color: AppColors.darkCardBorder) : null,
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.25)
                          : AppColors.navyInk.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: vm.setSearchQuery,
                  style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextPrimary : AppColors.navyInk),
                  decoration: InputDecoration(
                    hintText: 'Find a country, city or dish…',
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.navyLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: Icon(Icons.search_rounded, color: isDark ? AppColors.darkTextSecondary : AppColors.navyLight, size: 20),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Filter Chips Bar
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = vm.selectedFilterIndex == index;
                    return GestureDetector(
                      onTap: () => vm.setFilterIndex(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? AppColors.darkCoral : AppColors.navyInk)
                              : (isDark ? AppColors.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected
                                ? (isDark ? AppColors.darkCoral : AppColors.navyInk)
                                : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            filters[index],
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? AppColors.darkTextSecondary : AppColors.navyLight),
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Sub-header count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Find your next little obsession',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getText(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${list.length} countries',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.coral,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Country Cards Grid
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final country = list[index];
                  return _buildCountryCard(context, country);
                },
              ),

              const SizedBox(height: 24),

              // Editorial Footer Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkCard
                      : AppColors.creamAccent.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'No plane ticket needed ✈️',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.getText(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Follow a flavor, a song or a tiny tradition. Your next discovery can start anywhere.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.getSubtext(context),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountryCard(BuildContext context, Country country) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CountryJournalScreen(
              country: country,
              onToggleBookmark: onToggleBookmark,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: isDark ? Border.all(color: AppColors.darkCardBorder, width: 1) : null,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.3)
                  : AppColors.navyInk.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Image with Overlays
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: AppNetworkImage(
                      imageUrl: country.bannerImageUrl,
                      fit: BoxFit.cover,
                      placeholderLabel: country.name,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          MapHelper.openMap(query: country.name);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBackground.withValues(alpha: 0.85)
                                : Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            border: isDark
                                ? Border.all(color: AppColors.darkCardBorder)
                                : null,
                          ),
                          child: const Icon(
                            Icons.map_rounded,
                            size: 18,
                            color: Color(0xFFE63946),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => onToggleBookmark(country),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBackground.withValues(alpha: 0.85)
                                : Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            border: isDark
                                ? Border.all(color: AppColors.darkCardBorder)
                                : null,
                          ),
                          child: Icon(
                            country.isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: country.isBookmarked
                                ? AppColors.getCoral(context)
                                : AppColors.getText(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(country.flagEmoji, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          '${country.cities.length} Famous Cities',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Card Body
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${country.flagEmoji} ${country.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.navyInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? country.primaryColor.withValues(alpha: 0.28)
                              : country.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          country.continent,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Color.lerp(country.primaryColor, Colors.white, 0.45)
                                : country.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    country.motto,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.getSubtext(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildTagPill(context, '🍽️ ${country.foods.length} Flavors'),
                            _buildTagPill(context, '🎉 ${country.festivals.length} Festivals'),
                            _buildTagPill(context, '👘 ${country.clothes.length} Attire'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: AppColors.getCoral(context)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagPill(BuildContext context, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkCardBorder.withValues(alpha: 0.85)
            : AppColors.creamAccent.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.getText(context),
        ),
      ),
    );
  }
}

extension StringIgnoreCase on String {
  bool equalsIgnoreCase(String other) => toLowerCase() == other.toLowerCase();
}
