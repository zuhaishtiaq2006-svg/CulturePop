import 'package:flutter/material.dart';
import '../models/country.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_network_image.dart';
import '../widgets/recipe_section.dart';

/// Personal Cookbook wall showing every favorited dish across all 25 countries.
class SavedDishesScreen extends StatefulWidget {
  final List<Country> countries;
  final VoidCallback? onChanged;

  const SavedDishesScreen({
    super.key,
    required this.countries,
    this.onChanged,
  });

  @override
  State<SavedDishesScreen> createState() => _SavedDishesScreenState();
}

class _SavedDishesScreenState extends State<SavedDishesScreen> {
  String _search = '';

  List<({Country country, FoodItem food})> get _favorites {
    final list = <({Country country, FoodItem food})>[];
    for (final c in widget.countries) {
      for (final f in c.foods) {
        if (f.isFavorite) {
          final q = _search.trim().toLowerCase();
          if (q.isEmpty ||
              f.name.toLowerCase().contains(q) ||
              c.name.toLowerCase().contains(q) ||
              f.category.toLowerCase().contains(q)) {
            list.add((country: c, food: f));
          }
        }
      }
    }
    return list;
  }

  Future<void> _removeFavorite(Country country, FoodItem food) async {
    setState(() {
      food.isFavorite = false;
    });
    widget.onChanged?.call();
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance
          .setFavoriteFood(uid, country.id, food.name, false);
    }
  }

  void _showDishModal(Country country, FoodItem food) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.getSubtext(ctx).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: AppNetworkImage(
                    imageUrl: food.imageUrl,
                    fit: BoxFit.cover,
                    placeholderLabel: food.name,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCoralLight
                          : AppColors.coralLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${country.flagEmoji} ${country.name}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.getCoral(ctx),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    food.priceRange,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: AppColors.getText(ctx),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                food.name,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.getText(ctx),
                ),
              ),
              Text(
                food.localName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? Color.lerp(country.primaryColor, Colors.white, 0.45)
                      : country.primaryColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                food.description,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.getSubtext(ctx),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: food.ingredients.map((ing) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.creamAccent.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ing,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getText(ctx),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              RecipeSection(food: food, country: country),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.coralLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '🥢 ${food.tableEtiquette}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getText(ctx),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _favorites;

    return Scaffold(
      backgroundColor: AppColors.getBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.getBg(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.getText(context),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Saved Dishes Cookbook',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: AppColors.getText(context),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.getCardBg(context),
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: AppColors.getBorder(context)),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: TextStyle(color: AppColors.getText(context)),
                decoration: InputDecoration(
                  hintText: 'Search saved dishes or country…',
                  hintStyle: TextStyle(
                    color: AppColors.getSubtext(context),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.getSubtext(context),
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCoralLight
                                  : AppColors.coralLight,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              Icons.restaurant_menu_rounded,
                              size: 40,
                              color: AppColors.getCoral(context),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your cookbook is empty',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.getText(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap the heart icon on any dish across 25 countries to save it here forever!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.getSubtext(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    physics: const BouncingScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = items[index];
                      return GestureDetector(
                        onTap: () => _showDishModal(entry.country, entry.food),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.getCardBg(context),
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: AppColors.getBorder(context)),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SizedBox(
                                  width: 82,
                                  height: 82,
                                  child: AppNetworkImage(
                                    imageUrl: entry.food.imageUrl,
                                    fit: BoxFit.cover,
                                    placeholderLabel: entry.food.name,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${entry.country.flagEmoji} ${entry.country.name}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.getCoral(context),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      entry.food.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.getText(context),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      entry.food.tasteProfile,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.getSubtext(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.favorite_rounded,
                                  color: AppColors.rose,
                                ),
                                tooltip: 'Remove from saved',
                                onPressed: () =>
                                    _removeFavorite(entry.country, entry.food),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
