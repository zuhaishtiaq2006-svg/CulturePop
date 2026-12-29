import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'viewmodels/app_view_model.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/explore_view_model.dart';
import 'viewmodels/theme_view_model.dart';
import 'viewmodels/trip_notes_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CulturePopApp());
}

// Root ThemeViewModel kept accessible via toggleAppTheme() so existing views
// continue to toggle seamlessly without breaking any call sites.
final ThemeViewModel _rootThemeViewModel = ThemeViewModel();
final ValueNotifier<ThemeMode> appThemeMode =
    ValueNotifier<ThemeMode>(ThemeMode.light);

void toggleAppTheme() {
  _rootThemeViewModel.toggleTheme();
  appThemeMode.value = _rootThemeViewModel.themeMode;
}

class CulturePopApp extends StatelessWidget {
  const CulturePopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>.value(value: _rootThemeViewModel),
        ChangeNotifierProvider<AppViewModel>(create: (_) => AppViewModel()),
        ChangeNotifierProvider<AuthViewModel>(create: (_) => AuthViewModel()),
        ChangeNotifierProvider<ExploreViewModel>(
          create: (_) => ExploreViewModel(),
        ),
        ChangeNotifierProvider<TripNotesViewModel>(
          create: (_) => TripNotesViewModel(),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeVm, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'CulturePop',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeVm.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
