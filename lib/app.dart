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
    const charcoalInk = Color(0xFF111827);
    const scaffoldBg = Color(0xFFF6F7F9);
    const hairlineBorder = Color(0xFFECEEF2);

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
          secondary: primaryEmerald,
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
          foregroundColor: charcoalInk,
          elevation: 0,
          scrolledUnderElevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: hairlineBorder, width: 1),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          elevation: 0,
          highlightElevation: 0,
          hoverElevation: 0,
          focusElevation: 0,
        ),
        dividerTheme: const DividerThemeData(
          color: hairlineBorder,
          thickness: 1,
        ),
      ),
    );
  }
}
