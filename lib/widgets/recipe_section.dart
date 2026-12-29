import 'package:flutter/material.dart';
import '../data/recipe_library.dart';
import '../models/country.dart';
import '../theme/app_theme.dart';

/// Interactive step-by-step recipe panel with checkable steps & chef's tip.
class RecipeSection extends StatefulWidget {
  final FoodItem food;
  final Country country;

  const RecipeSection({
    super.key,
    required this.food,
    required this.country,
  });

  @override
  State<RecipeSection> createState() => _RecipeSectionState();
}

class _RecipeSectionState extends State<RecipeSection> {
  final Set<int> _doneSteps = <int>{};

  Color _difficultyColor(String d) {
    switch (d.toLowerCase()) {
      case 'easy':
        return AppColors.mint;
      case 'advanced':
        return AppColors.coral;
      default:
        return AppColors.gold;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recipe = RecipeLibrary.getRecipe(widget.food, widget.country);
    final diffColor = _difficultyColor(recipe.difficulty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('👨‍🍳', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'STEP-BY-STEP RECIPE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: AppColors.getCoral(context),
                ),
              ),
            ),
            Text(
              '${_doneSteps.length}/${recipe.steps.length} done',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _doneSteps.length == recipe.steps.length
                    ? AppColors.mint
                    : AppColors.getSubtext(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Quick meta pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _metaPill(context, Icons.timer_outlined, 'Prep: ${recipe.prepTime}', AppColors.sky, isDark),
            _metaPill(context, Icons.local_fire_department_rounded, 'Cook: ${recipe.cookTime}', AppColors.peach, isDark),
            _metaPill(context, Icons.restaurant_rounded, recipe.servings, AppColors.lavender, isDark),
            _metaPill(context, Icons.auto_awesome_rounded, recipe.difficulty, diffColor, isDark),
          ],
        ),

        const SizedBox(height: 14),

        // Interactive cooking steps
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipe.steps.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, idx) {
            final done = _doneSteps.contains(idx);
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  if (done) {
                    _doneSteps.remove(idx);
                  } else {
                    _doneSteps.add(idx);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.mint.withValues(alpha: isDark ? 0.16 : 0.1)
                      : (isDark
                          ? AppColors.darkBackground
                          : AppColors.warmCream),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: done
                        ? AppColors.mint.withValues(alpha: 0.6)
                        : (isDark
                            ? AppColors.darkCardBorder
                            : AppColors.creamAccent),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.mint
                            : AppColors.coral.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: done
                            ? const Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: Colors.white,
                              )
                            : Text(
                                '${idx + 1}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.coral,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        recipe.steps[idx],
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: done
                              ? AppColors.getSubtext(context)
                              : AppColors.getText(context),
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        if (recipe.chefTip.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2A200F)
                  : AppColors.goldLight.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF5B3F11)
                    : AppColors.gold.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chef\'s Tip: ${recipe.chefTip}',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getText(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _metaPill(
    BuildContext context,
    IconData icon,
    String text,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: isDark ? Color.lerp(color, Colors.white, 0.35) : color,
            ),
          ),
        ],
      ),
    );
  }
}
