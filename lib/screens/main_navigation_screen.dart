import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../viewmodels/app_view_model.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'passport_screen.dart';
import 'profile_screen.dart';

/// Main shell View connected to [AppViewModel] via Provider (MVVM).
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppViewModel>().ensureInitialized();
    });
  }

  void switchTab(int index) {
    context.read<AppViewModel>().switchTab(index);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AppViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> pages = [
      HomeScreen(
        countries: vm.countries,
        onNavigateToExplore: () => vm.switchTab(1),
        onNavigateToPassport: () => vm.switchTab(2),
        onNavigateToProfile: () => vm.switchTab(3),
        onToggleBookmark: vm.toggleBookmark,
        avatarEmoji: vm.avatarEmoji,
        avatarBytes: vm.avatarBytes,
      ),
      ExploreScreen(
        countries: vm.countries,
        onToggleBookmark: vm.toggleBookmark,
      ),
      PassportScreen(
        countries: vm.countries,
        badges: vm.badges,
        onNavigateToExplore: () => vm.switchTab(1),
        avatarEmoji: vm.avatarEmoji,
        avatarBytes: vm.avatarBytes,
      ),
      ProfileScreen(
        countries: vm.countries,
        badges: vm.badges,
        postcards: vm.postcards,
        onNavigateToExplore: () => vm.switchTab(1),
        onUpdatePostcard: vm.updatePostcard,
        onDeletePostcard: vm.deletePostcard,
        onSyncDatabase: vm.loadFromFirestore,
        onProfileUpdated: vm.updateProfileAvatar,
        isSyncing: vm.isSyncing,
      ),
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.warmCream,
      body: IndexedStack(
        index: vm.currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          border: isDark
              ? const Border(
                  top: BorderSide(color: AppColors.darkCardBorder, width: 1),
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : AppColors.navyInk.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(vm, 0, Icons.home_rounded, 'Home', isDark),
                _buildNavItem(vm, 1, Icons.explore_rounded, 'Explore', isDark),
                _buildNavItem(vm, 2, Icons.badge_rounded, 'Passport', isDark),
                _buildNavItem(vm, 3, Icons.person_rounded, 'Profile', isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    AppViewModel vm,
    int index,
    IconData icon,
    String label,
    bool isDark,
  ) {
    final isSelected = vm.currentIndex == index;

    return GestureDetector(
      onTap: () => vm.switchTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppColors.darkCoral.withValues(alpha: 0.22)
                  : AppColors.coralLight)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? (isDark ? AppColors.darkCoral : AppColors.coral)
                  : (isDark ? AppColors.darkTextSecondary : AppColors.navyLight),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isDark ? AppColors.darkCoral : AppColors.coral,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
