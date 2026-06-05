import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../../../../core/services/system_log_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'home_screen.dart';
import 'filter_screen.dart';
import '../../../booking/presentation/screens/my_bookings_screen.dart';
import '../../../sponsorship/presentation/screens/sponsor_workspace_screen.dart';

import '../../../auth/presentation/screens/admin_events_screen.dart';
import '../../../auth/presentation/screens/admin_bookings_screen.dart';
import '../../../auth/presentation/screens/admin_profile_screen.dart';
import '../../../auth/presentation/screens/placeholder_screen.dart';
import '../../../auth/presentation/screens/account_settings_screen.dart';
import 'user_offers_screen.dart';
import 'saved_events_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;
    final activeNotification = ref.watch(notificationProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final activeRole = user.activeRole;

    // Define navigation tabs and screens dynamically based on active role
    final List<Widget> screens = [];
    final List<BottomNavigationBarItem> navItems = [];

    if (activeRole == 'Admin') {
      screens.addAll([
        const HomeScreen(),
        const AdminEventsScreen(),
        const AdminBookingsScreen(),
        const AdminProfileScreen(),
      ]);
      navItems.addAll([
        const BottomNavigationBarItem(
          icon: Icon(Icons.explore_outlined),
          activeIcon: Icon(Icons.explore_rounded),
          label: 'Discover',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.event_note_outlined),
          activeIcon: Icon(Icons.event_note_rounded),
          label: 'Events',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.analytics_outlined),
          activeIcon: Icon(Icons.analytics_rounded),
          label: 'Bookings',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined),
          activeIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Profile',
        ),
      ]);
    } else {
      // Screen 1 is always Event Discovery (Discover)
      screens.add(const HomeScreen());
      navItems.add(const BottomNavigationBarItem(
        icon: Icon(Icons.explore_outlined),
        activeIcon: Icon(Icons.explore_rounded),
        label: 'Discover',
      ));

      // Screen 2 adapts dynamically based on role
      if (activeRole == 'Sponsor') {
        screens.add(const SponsorWorkspaceScreen());
        navItems.add(const BottomNavigationBarItem(
          icon: Icon(Icons.business_center_outlined),
          activeIcon: Icon(Icons.business_center_rounded),
          label: 'Sponsor Hub',
        ));
      } else {
        // Default: Standard User
        screens.add(const MyBookingsScreen());
        navItems.add(const BottomNavigationBarItem(
          icon: Icon(Icons.airplane_ticket_outlined),
          activeIcon: Icon(Icons.airplane_ticket_rounded),
          label: 'My Tickets',
        ));
      }

      // Screen 3 is the Profile tab
      screens.add(const ProfileScreen());
      navItems.add(const BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        activeIcon: Icon(Icons.person_rounded),
        label: 'Profile',
      ));
    }

    // Double check active navigation boundary
    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: _scaffoldKey,
      extendBody: false, // Screen content stops exactly at the navbar and does NOT scroll behind/under it
      endDrawer: const SystemLogConsoleDrawer(),
      body: Stack(
        children: [
          // Current Selected Tab Screen viewport
          screens[_currentIndex],

          // Glowing In-App Push Notification Overlay
          if (activeNotification != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 20,
              right: 20,
              child: GestureDetector(
                onTap: () => ref.read(notificationProvider.notifier).dismiss(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: GlassStyles.glassDecoration(
                    opacity: 0.14,
                    borderOpacity: 0.28,
                    borderRadius: 20,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: activeNotification.color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          activeNotification.icon,
                          color: activeNotification.color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeNotification.title,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeNotification.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 10.5,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => ref.read(notificationProvider.notifier).dismiss(),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white38,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .slideY(begin: -0.6, end: 0, duration: 350.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 250.ms)
                  .shimmer(delay: 400.ms, duration: 1200.ms, color: Colors.white24),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          border: Border(
            top: BorderSide(color: AppColors.glassBorder, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Theme(
            data: Theme.of(context).copyWith(
              canvasColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              backgroundColor: Colors.transparent,
              selectedItemColor: AppColors.primaryCyan,
              unselectedItemColor: AppColors.textSecondary,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              selectedLabelStyle: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
              unselectedLabelStyle: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
              items: navItems,
            ),
          ),
        ),
      ),
    ));
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;

    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppColors.backgroundDeep,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'My Profile',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.primaryCyan.withValues(alpha: 0.1),
                      child: Text(
                        user.name.isNotEmpty ? user.name.substring(0, 1).toUpperCase() : 'U',
                        style: GoogleFonts.outfit(fontSize: 34, fontWeight: FontWeight.bold, color: AppColors.primaryCyan),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              


              _buildProfileOption(context, Icons.favorite_border_rounded, 'Saved/Favorite Events', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedEventsScreen()));
              }),
              _buildProfileOption(context, Icons.local_offer_outlined, 'Offers & Promos', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const UserOffersScreen()));
              }),
              _buildProfileOption(context, Icons.filter_alt_outlined, 'Filter Preferences', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const FilterScreen()));
              }),
              _buildProfileOption(context, Icons.notifications_none_rounded, 'Notification Settings', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: 'Notification Settings', icon: Icons.notifications_none_rounded)));
              }),
              _buildProfileOption(context, Icons.settings_outlined, 'Account & Settings', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AccountSettingsScreen()));
              }),
              _buildProfileOption(context, Icons.help_outline_rounded, 'Help & Support', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: 'Help & Support', icon: Icons.help_outline_rounded)));
              }),
              _buildProfileOption(context, Icons.privacy_tip_outlined, 'Privacy Policy', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: 'Privacy Policy', icon: Icons.privacy_tip_outlined)));
              }),
              
              const SizedBox(height: 24),
              
              GestureDetector(
                onTap: () {
                  ref.read(authProvider.notifier).logout();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.statusError.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.statusError.withValues(alpha: 0.2), width: 1),
                  ),
                  child: Center(
                    child: Text(
                      'Logout',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.statusError,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String title, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primaryCyan, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textSecondary, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== SLIDING FULL TERMINAL DRAWER ====================
class SystemLogConsoleDrawer extends ConsumerWidget {
  const SystemLogConsoleDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(systemLogsProvider);

    return Drawer(
      backgroundColor: AppColors.backgroundDeep,
      width: MediaQuery.of(context).size.width * 0.84,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.terminal_rounded, color: AppColors.primaryCyan, size: 22),
                      const SizedBox(width: 10),
                      Text(
                        'Audit Terminal',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => ref.read(systemLogsProvider.notifier).clearLogs(),
                        icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.statusError, size: 20),
                        tooltip: 'Clear Console',
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(color: AppColors.glassBorder, height: 1),

            // Live list terminal
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder, width: 1),
                ),
                child: logs.isEmpty
                    ? Center(
                        child: Text(
                          'Console silent. Waiting for system events...',
                          style: GoogleFonts.shareTechMono(fontSize: 12, color: Colors.white24),
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: logs.length,
                        itemBuilder: (context, index) {
                          final log = logs[index];
                          Color typeColor;
                          switch (log.type.toLowerCase()) {
                            case 'admin':
                              typeColor = const Color(0xFF4ADE80);
                              break;
                            case 'sponsor':
                              typeColor = const Color(0xFFFBBF24);
                              break;
                            case 'booking':
                              typeColor = const Color(0xFF22D3EE);
                              break;
                            default:
                              typeColor = const Color(0xFFA5B4FC);
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '>> [${log.type.toUpperCase()}]',
                                      style: GoogleFonts.shareTechMono(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: typeColor,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _getFormattedTime(log.timestamp),
                                      style: GoogleFonts.shareTechMono(
                                        fontSize: 9,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Text(
                                    log.message,
                                    style: GoogleFonts.shareTechMono(
                                      fontSize: 11.5,
                                      color: const Color(0xFFE2E8F0),
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getFormattedTime(DateTime dt) {
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}";
  }
}
