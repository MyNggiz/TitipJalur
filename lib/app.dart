import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';

class TitipJalurApp extends StatelessWidget {
  const TitipJalurApp({super.key});

  static String resolveInitialRoute() {
    return AuthService.instance.isAuthenticated
        ? AppRoutes.home
        : AppRoutes.login;
  }

  @override
  Widget build(BuildContext context) {
    const primaryEmerald = Color(0xFF059669);
    const secondaryTeal = Color(0xFF0D9488);
    const scaffoldBg = Color(0xFFF8FAFC);

    return MaterialApp(
      title: 'TitipJalur',
      debugShowCheckedModeBanner: false,
      initialRoute: resolveInitialRoute(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryEmerald,
          primary: primaryEmerald,
          secondary: secondaryTeal,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: scaffoldBg,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
          scrolledUnderElevation: 1,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE2E8F0),
          thickness: 1,
        ),
      ),
    );
  }
}
