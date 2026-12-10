import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';
import 'theme/app_design_tokens.dart';

class TitipJalurApp extends StatelessWidget {
  const TitipJalurApp({super.key});

  static String resolveInitialRoute() {
    return AuthService.instance.isAuthenticated
        ? AppRoutes.home
        : AppRoutes.login;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TitipJalur',
      debugShowCheckedModeBanner: false,
      initialRoute: resolveInitialRoute(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: AppDesignTokens.fontFamily,
        textTheme: AppDesignTokens.textTheme,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppDesignTokens.primaryEmerald,
          primary: AppDesignTokens.primaryEmerald,
          secondary: AppDesignTokens.secondaryTeal,
          tertiary: AppDesignTokens.tertiaryAmber,
          surface: AppDesignTokens.surfaceWhite,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppDesignTokens.scaffoldBg,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppDesignTokens.surfaceWhite,
          foregroundColor: AppDesignTokens.inkPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: AppDesignTokens.title(),
        ),
        cardTheme: CardThemeData(
          color: AppDesignTokens.surfaceWhite,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: AppDesignTokens.borderRadiusMd,
            side: const BorderSide(
              color: AppDesignTokens.hairlineBorder,
              width: 1,
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shadowColor: Colors.transparent,
            textStyle: AppDesignTokens.sm(fontWeight: FontWeight.w600),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          elevation: 0,
          highlightElevation: 0,
          hoverElevation: 0,
          focusElevation: 0,
          extendedTextStyle: AppDesignTokens.body(
            fontWeight: FontWeight.w700,
            color: AppDesignTokens.surfaceWhite,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppDesignTokens.hairlineBorder,
          thickness: 1,
        ),
      ),
    );
  }
}
