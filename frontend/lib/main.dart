import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/form_screen.dart';
import 'screens/home_screen.dart';
import 'screens/loading_screen.dart';
import 'screens/results_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..initialize(),
      child: const SchemeFinderApp(),
    ),
  );
}

class SchemeFinderApp extends StatelessWidget {
  const SchemeFinderApp({super.key});

  Widget _buildScreen(AppScreen screen) {
    switch (screen) {
      case AppScreen.home:
        return const HomeScreen(key: ValueKey(AppScreen.home));
      case AppScreen.form:
        return const FormScreen(key: ValueKey(AppScreen.form));
      case AppScreen.loading:
        return const LoadingScreen(key: ValueKey(AppScreen.loading));
      case AppScreen.results:
        return const ResultsScreen(key: ValueKey(AppScreen.results));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = context.select<AppProvider, AppScreen>((p) => p.currentScreen);
    final fontScale = context.select<AppProvider, double>((p) => p.fontScale);

    return MaterialApp(
      title: 'SchemeFinder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system, // Automatically follows system light/dark theme
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final systemFactor = mediaQuery.textScaler.scale(1.0);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(systemFactor * fontScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        reverseDuration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final scaleAnimation = Tween<double>(
            begin: 0.985,
            end: 1.0,
          ).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: scaleAnimation,
              child: child,
            ),
          );
        },
        child: _buildScreen(screen),
      ),
    );
  }
}