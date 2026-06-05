import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../providers/auth_provider.dart';
import '../../domain/models/user_model.dart';
import 'account_settings_screen.dart';
import 'placeholder_screen.dart';
import 'gate_scanner_setup_screen.dart';
import 'marketing_promos_screen.dart';

class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).currentUser;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Admin Profile',
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // Profile Card (Header removed)
            _buildProfileCard(user),
            
            const SizedBox(height: 24),

            
            // Management Section
            _buildSectionHeader('Management Section'),

            _buildActionItem(
              context, 
              Icons.campaign_outlined, 
              'Marketing & Promos', 
              'Discount coupons & offers', 
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MarketingPromosScreen()));
              }
            ),
            _buildActionItem(
              context, 
              Icons.qr_code_scanner_rounded, 
              'Gate / Scanner Setup', 
              'Manage entry devices', 
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const GateScannerSetupScreen()));
              }
            ),
            _buildActionItem(context, Icons.handshake_outlined, 'Sponsor Management', 'Review sponsor bids', onTap: () => _navigateToPlaceholder(context, 'Sponsor Management', Icons.handshake_outlined)),
            _buildActionItem(context, Icons.account_balance_wallet_outlined, 'Payment & Payout Details', 'Bank accounts & wallets', onTap: () => _navigateToPlaceholder(context, 'Payment & Payout Details', Icons.account_balance_wallet_outlined)),
            _buildActionItem(context, Icons.history_rounded, 'Transaction History', 'View past transactions', onTap: () => _navigateToPlaceholder(context, 'Transaction History', Icons.history_rounded)),
            
            const SizedBox(height: 24),
            
            // Settings Section
            _buildSectionHeader('Settings Section'),
            _buildActionItem(
              context, 
              Icons.notifications_active_outlined, 
              'Notification Settings', 
              'Push & alerts',
              onTap: () => _navigateToPlaceholder(context, 'Notification Settings', Icons.notifications_active_outlined),
            ),
            _buildActionItem(
              context, 
              Icons.headset_mic_outlined, 
              'Partner Support & Help', 
              'Get help from platform admins',
              onTap: () => _navigateToPlaceholder(context, 'Partner Support & Help', Icons.headset_mic_outlined),
            ),
            _buildActionItem(
              context, 
              Icons.settings_outlined, 
              'Account & Settings', 
              '',
              onTap: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const AccountSettingsScreen()),
                );
              },
            ),
            
            const SizedBox(height: 32),
            
            // Account Actions
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                label: Text(
                  'Logout',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.statusError,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryCyan,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  void _navigateToPlaceholder(BuildContext context, String title, IconData icon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaceholderScreen(title: title, icon: icon),
      ),
    );
  }

  Widget _buildProfileCard(UserModel? user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: GlassStyles.glassDecoration(opacity: 0.05, borderRadius: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primaryCyan.withValues(alpha: 0.2),
            child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primaryCyan, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'Admin User',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'admin@bookmyevent.com',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () {
             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title coming soon!')));
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: AppColors.textSecondary, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textSecondary.withValues(alpha: 0.5), size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
