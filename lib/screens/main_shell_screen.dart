import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/interactive_bottom_nav.dart';
import 'account_settings_screen.dart';
import 'create_errand_screen.dart';
import 'dashboard_screen.dart';
import 'errand_orders_page.dart';
import 'homepage_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    Future.microtask(() {
      if (mounted) {
        ref.read(errandFeedNotifierProvider.notifier).loadErrands();
      }
    });
  }

  void _onNavigateTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomepageScreen(
        isActive: _currentIndex == 0,
        onExploreFeed: () => _onNavigateTab(1),
      ),
      const DashboardScreen(isEmbedded: true),
      ErrandOrdersPage(
        onExploreFeed: () => _onNavigateTab(1),
      ),
      const AccountSettingsScreen(),
    ];

    const navItems = [
      NavItem(
        icon: PhosphorIconsRegular.house,
        activeIcon: PhosphorIconsFill.house,
        label: 'Home',
      ),
      NavItem(
        icon: PhosphorIconsRegular.compass,
        activeIcon: PhosphorIconsFill.compass,
        label: 'Feed Rute',
      ),
      NavItem(
        icon: PhosphorIconsRegular.receipt,
        activeIcon: PhosphorIconsFill.receipt,
        label: 'Titipan',
      ),
      NavItem(
        icon: PhosphorIconsRegular.userCircle,
        activeIcon: PhosphorIconsFill.userCircle,
        label: 'Akun',
      ),
    ];

    return Scaffold(
      backgroundColor: AppDesignTokens.scaffoldBg,
      extendBody: false,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: InteractiveBottomNav(
              currentIndex: _currentIndex,
              onTap: _onNavigateTab,
              items: navItems,
              onCenterActionTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<bool>(
                    builder: (_) => const CreateErrandScreen(),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
