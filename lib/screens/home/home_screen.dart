import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/sign_in_screen.dart';
import '../listings/create_home_screen.dart';
import '../listings/create_property_screen.dart';
import '../listings/create_stay_screen.dart';
import '../listings/create_turf_screen.dart';
import 'tabs/bookings_tab.dart';
import 'tabs/explore_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/saved_tab.dart';
import 'widgets/radial_center_menu.dart';

/// Main destination screen featuring a sculpted bottom navigation bar with a
/// center `+` radial hub that fans out 4 quick marketplace categories in a ring.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isRadialMenuOpen = false;
  late final AnimationController _radialController;

  @override
  void initState() {
    super.initState();
    _radialController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      reverseDuration: const Duration(milliseconds: 260),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }
    });
  }

  @override
  void dispose() {
    _radialController.dispose();
    super.dispose();
  }

  final List<Widget> _tabs = const [
    ExploreTab(),
    SavedTab(),
    BookingsTab(),
    ProfileTab(),
  ];

  void _onTabSelected(int index) {
    if (_isRadialMenuOpen) {
      _closeRadialMenu();
    }
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  void _toggleRadialMenu() {
    HapticFeedback.mediumImpact();
    if (_isRadialMenuOpen) {
      _closeRadialMenu();
    } else {
      setState(() => _isRadialMenuOpen = true);
      _radialController.forward();
    }
  }

  void _closeRadialMenu() {
    if (!_isRadialMenuOpen) return;
    setState(() => _isRadialMenuOpen = false);
    _radialController.reverse();
  }

  void _onRadialActionTap(
    RadialMenuAction action, {
    required bool isLoggedIn,
  }) {
    HapticFeedback.selectionClick();
    _closeRadialMenu();

    if (!isLoggedIn) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.signInToCreateListing ??
                'Please sign in to publish a listing.',
          ),
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      );
      return;
    }

    final Widget screen = switch (action.categoryIndex) {
      1 => const CreateHomeScreen(),
      2 => const CreateStayScreen(),
      3 => const CreateTurfScreen(),
      4 => const CreatePropertyScreen(),
      _ => const CreateHomeScreen(),
    };

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final riverpodAuth = ref.watch(isAuthenticatedProvider);
    ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomSafePadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final isLoggedIn = riverpodAuth || AuthService.instance.isLoggedIn;
        final l10n = AppLocalizations.of(context);

        final radialActions = [
          RadialMenuAction(
            label: l10n?.radialRent ?? 'Rent',
            icon: Icons.home_work_rounded,
            gradientColors: const [Color(0xFF10B981), Color(0xFF047857)],
            categoryIndex: 1,
          ),
          RadialMenuAction(
            label: l10n?.radialStays ?? 'Stays',
            icon: Icons.hotel_rounded,
            gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
            categoryIndex: 2,
          ),
          RadialMenuAction(
            label: l10n?.radialTurfs ?? 'Turfs',
            icon: Icons.sports_soccer_rounded,
            gradientColors: const [Color(0xFF2DD4BF), Color(0xFF0F766E)],
            categoryIndex: 3,
          ),
          RadialMenuAction(
            label: l10n?.radialBuy ?? 'Buy',
            icon: Icons.real_estate_agent_rounded,
            gradientColors: const [Color(0xFF38BDF8), Color(0xFF0284C7)],
            categoryIndex: 4,
          ),
        ];

        return PopScope(
          canPop: !_isRadialMenuOpen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isRadialMenuOpen) {
              _closeRadialMenu();
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              Scaffold(
                extendBody: true,
                backgroundColor:
                    isDark ? AppColors.darkBackground : AppColors.background,
                body: IndexedStack(
                  index: _currentIndex,
                  children: _tabs,
                ),
                bottomNavigationBar: CustomPaint(
                  painter: CurvedNotchedBarPainter(
                    backgroundColor:
                        isDark ? AppColors.darkCard : AppColors.surfaceCard,
                    borderColor:
                        isDark ? AppColors.darkBorder : AppColors.border,
                    shadowColor: isDark
                        ? Colors.black.withValues(alpha: 0.45)
                        : AppColors.primaryDark.withValues(alpha: 0.14),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: 70,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _NavBarItem(
                            index: 0,
                            label: l10n?.navExplore ?? 'Explore',
                            activeIcon: Icons.explore_rounded,
                            inactiveIcon: Icons.explore_outlined,
                            isSelected: _currentIndex == 0,
                            onTap: () => _onTabSelected(0),
                          ),
                          _NavBarItem(
                            index: 1,
                            label: l10n?.navSaved ?? 'Saved',
                            activeIcon: Icons.favorite_rounded,
                            inactiveIcon: Icons.favorite_outline_rounded,
                            isSelected: _currentIndex == 1,
                            onTap: () => _onTabSelected(1),
                          ),
                          const SizedBox(width: 78),
                          _NavBarItem(
                            index: 2,
                            label: l10n?.navBookings ?? 'Bookings',
                            activeIcon: Icons.calendar_month_rounded,
                            inactiveIcon: Icons.calendar_month_outlined,
                            isSelected: _currentIndex == 2,
                            onTap: () => _onTabSelected(2),
                          ),
                          _NavBarItem(
                            index: 3,
                            label: l10n?.navProfile ??
                                (isLoggedIn ? 'Profile' : 'Account'),
                            activeIcon: Icons.person_rounded,
                            inactiveIcon: Icons.person_outline_rounded,
                            isSelected: _currentIndex == 3,
                            onTap: () => _onTabSelected(3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Center `+` Radial Hub & 4 Orbital Actions
              RadialCenterMenuOverlay(
                animation: _radialController,
                isOpen: _isRadialMenuOpen,
                isDark: isDark,
                bottomSafePadding: bottomSafePadding,
                actions: radialActions,
                onToggle: _toggleRadialMenu,
                onDismiss: _closeRadialMenu,
                onActionTap: (action) =>
                    _onRadialActionTap(action, isLoggedIn: isLoggedIn),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Enhanced Interactive & Animated Bottom Navigation Item
// ---------------------------------------------------------------------------

class _NavBarItem extends StatefulWidget {
  final int index;
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.index,
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavBarItem> createState() => _NavBarItemState();
}

class _NavBarItemState extends State<_NavBarItem> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = widget.isSelected;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: _isPressed ? 0.92 : (_isHovered && !isSelected ? 1.06 : 1.0),
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Floating Active Pod (Moves Up & Scales smoothly on Select)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(
                    0,
                    isSelected ? -5.0 : 0.0,
                    0,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Smooth Drop Shadow for Active Pod (Faded via AnimatedOpacity to prevent BoxShadow.lerp assertion)
                      Positioned.fill(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 240),
                          opacity: isSelected ? 1.0 : 0.0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (isDark ? AppColors.accent : AppColors.primary)
                                      .withValues(alpha: isDark ? 0.35 : 0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Circular Pod with Accent Ring
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        width: isSelected ? 42 : 36,
                        height: isSelected ? 42 : 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? AppColors.accent : AppColors.primary)
                              : (_isHovered
                                  ? (isDark ? AppColors.darkAccentLight : AppColors.accentLight.withValues(alpha: 0.6))
                                  : Colors.transparent),
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: isDark ? Colors.white : AppColors.accent,
                                  width: 1.5,
                                )
                              : (_isHovered
                                  ? Border.all(
                                      color: AppColors.accent.withValues(alpha: isDark ? 0.4 : 0.3),
                                      width: 1.0,
                                    )
                                  : null),
                        ),
                        child: Center(
                          child: Icon(
                            isSelected ? widget.activeIcon : widget.inactiveIcon,
                            size: isSelected ? 22 : 21,
                            color: isSelected
                                ? (isDark ? AppColors.primaryDark : Colors.white)
                                : (_isHovered
                                    ? (isDark ? AppColors.accent : AppColors.primary)
                                    : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 2),

                // Animated Label with Text Scaler Protection
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isSelected ? 11.5 : 10.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                      color: isSelected
                          ? (isDark ? AppColors.accent : AppColors.primary)
                          : (_isHovered
                              ? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)
                              : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
                      letterSpacing: isSelected ? 0.2 : 0.0,
                    ),
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

                const SizedBox(height: 2),

                // Active Mint Indicator Pill
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 14.0 : 0.0,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
