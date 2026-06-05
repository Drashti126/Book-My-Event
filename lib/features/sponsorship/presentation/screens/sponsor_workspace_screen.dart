import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../event_discovery/data/models/event_model.dart';
import '../../../event_discovery/data/repositories/mock_event_repository.dart';
import '../../data/models/sponsorship_bid_model.dart';
import '../../data/repositories/mock_sponsorship_repository.dart';

class SponsorWorkspaceScreen extends ConsumerStatefulWidget {
  const SponsorWorkspaceScreen({super.key});

  @override
  ConsumerState<SponsorWorkspaceScreen> createState() => _SponsorWorkspaceScreenState();
}

class _SponsorWorkspaceScreenState extends ConsumerState<SponsorWorkspaceScreen> {
  int _activeTab = 0; // 0 = Campaigns Workspace, 1 = Brand Mailbox
  final Set<String> _readMails = {};

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;
    final bids = ref.watch(sponsorshipProvider);
    final allEvents = ref.watch(activeEventsProvider);

    // Sum dynamic metrics for events sponsored by RedBull / Coca-Cola (User brand context)
    final sponsorBrand = user?.activeRole == 'Sponsor' ? 'RedBull' : 'RedBull';
    final sponsoredEvents = allEvents.where((e) => e.isSponsored && e.sponsorCompany?.toLowerCase() == sponsorBrand.toLowerCase()).toList();

    final totalClicks = sponsoredEvents.fold<int>(0, (sum, e) => sum + e.sponsorClicks);
    final totalReach = sponsoredEvents.fold<int>(0, (sum, e) => sum + e.sponsorReach);

    // Sum approved bids to show total budget spent
    final double totalBudgetSpent = bids
        .where((b) => b.sponsorName.toLowerCase() == sponsorBrand.toLowerCase() && b.status == 'Approved')
        .fold<double>(0.0, (sum, b) => sum + b.bidAmount);

    final myBids = bids.where((b) => b.sponsorName.toLowerCase() == sponsorBrand.toLowerCase()).toList();
    final unreadCount = myBids.where((b) => !_readMails.contains(b.bidId)).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 68, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dynamic Title + Sponsor Badge Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sponsor Portal',
                    style: GoogleFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.sponsorGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.sponsorGold, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 12, color: AppColors.sponsorGold),
                        const SizedBox(width: 4),
                        Text(
                          sponsorBrand.toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.sponsorGold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            // Gorgeous Custom Segmented Toggle tabs
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white10, width: 0.8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _activeTab == 0 ? Colors.white.withValues(alpha: 0.04) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _activeTab == 0 ? Colors.white10 : Colors.transparent,
                            width: 0.8,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Campaign Workspace',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _activeTab == 0 ? Colors.white : Colors.white60,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _activeTab == 1 ? Colors.white.withValues(alpha: 0.04) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _activeTab == 1 ? Colors.white10 : Colors.transparent,
                            width: 0.8,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Brand Mailbox',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _activeTab == 1 ? Colors.white : Colors.white60,
                              ),
                            ),
                            if (unreadCount > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: const BoxDecoration(
                                  color: AppColors.sponsorGold,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$unreadCount',
                                  style: GoogleFonts.inter(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tab Switch Viewport
            if (_activeTab == 0) ...[
              // 1. BRAND ANALYTICS SUMMARY
              Text(
                'Campaign Visibility Performance',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'TOTAL CLICKS',
                      value: '$totalClicks',
                      icon: Icons.ads_click_rounded,
                      accentColor: AppColors.primaryCyan,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'EST. REACH',
                      value: '$totalReach',
                      icon: Icons.track_changes_rounded,
                      accentColor: AppColors.statusSuccess,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildMetricCard(
                title: 'TOTAL SPONSORSHIP BUDGET DEPLOYED',
                value: '₹${totalBudgetSpent.toStringAsFixed(2)}',
                icon: Icons.workspace_premium_rounded,
                accentColor: AppColors.sponsorGold,
                isWide: true,
              ),

              const SizedBox(height: 28),

              // 2. ACTIVE CAMPAIGNS LOG HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Boost Auction Campaigns',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openBidPlacementSheet(context, allEvents),
                    icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.sponsorGold),
                    label: Text(
                      'Submit Boost Bid',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.sponsorGold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. CAMPAIGNS LISTING
              myBids.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: myBids.map((bid) => _buildBidCard(bid)).toList(),
                    ),
            ] else ...[
              // 4. BRAND MAILBOX INBOX LIST
              _buildMailboxSection(myBids),
            ],
          ],
        ),
      ),
    ),
  );
}

  // ==================== WIDGET BUILDERS ====================

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
    bool isWide = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: GlassStyles.glassDecoration(
        opacity: 0.04,
        borderOpacity: 0.08,
        borderRadius: 20,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: isWide ? 22 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidCard(SponsorshipBidModel bid) {
    Color statusColor;
    switch (bid.status.toLowerCase()) {
      case 'approved':
        statusColor = AppColors.statusSuccess;
        break;
      case 'rejected':
        statusColor = AppColors.statusError;
        break;
      default:
        statusColor = AppColors.sponsorGold;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: GlassStyles.glassDecoration(
        opacity: 0.04,
        borderOpacity: 0.08,
        borderRadius: 18,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 0.8),
                      ),
                      child: Text(
                        bid.status.toUpperCase(),
                        style: GoogleFonts.inter(
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      bid.bidId,
                      style: GoogleFonts.shareTechMono(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  bid.eventTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Placed on ${_getFormattedDate(bid.bidDate)}',
                  style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'BID VALUE',
                style: GoogleFonts.inter(fontSize: 8, color: AppColors.textMuted, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                '₹${bid.bidAmount.toStringAsFixed(0)}',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.sponsorGold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(Icons.campaign_outlined, size: 48, color: Colors.white24),
            const SizedBox(height: 12),
            Text(
              'No active boost campaigns yet.',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white30),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Submit Boost Bid" to sponsor public events.',
              style: GoogleFonts.inter(fontSize: 10.5, color: Colors.white24),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== SIMULATED SPONSOR MAILBOX ====================

  Widget _buildMailboxSection(List<SponsorshipBidModel> myBids) {
    if (myBids.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              const Icon(Icons.mail_outline_rounded, size: 48, color: Colors.white24),
              const SizedBox(height: 12),
              Text(
                'Your brand inbox is quiet.',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.white30),
              ),
              const SizedBox(height: 4),
              Text(
                'Submit boost proposal bids to receive compliance logs.',
                style: GoogleFonts.inter(fontSize: 10.5, color: Colors.white24),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Brand Audit Log Messages',
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: myBids.length,
          itemBuilder: (context, index) {
            final bid = myBids[index];
            final isRead = _readMails.contains(bid.bidId);

            String subject;
            String shortDesc;
            IconData icon;
            Color iconColor;

            if (bid.status == 'Approved') {
              subject = 'Spotlight Boost Approved: ${bid.eventTitle}';
              shortDesc = 'Your spotlight promotion proposal is active globally.';
              icon = Icons.mark_email_read_rounded;
              iconColor = AppColors.statusSuccess;
            } else if (bid.status == 'Rejected') {
              subject = 'Spotlight Proposal Declined: ${bid.eventTitle}';
              shortDesc = 'Campaign boost request could not be completed.';
              icon = Icons.unsubscribe_rounded;
              iconColor = AppColors.statusError;
            } else {
              subject = 'Proposal Received: ${bid.eventTitle}';
              shortDesc = 'Audit queue acknowledgement receipt for BID-${bid.bidId.split("-").last}.';
              icon = Icons.drafts_rounded;
              iconColor = AppColors.sponsorGold;
            }

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: GlassStyles.glassDecoration(
                opacity: isRead ? 0.02 : 0.06,
                borderOpacity: isRead ? 0.05 : 0.15,
                borderRadius: 16,
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                onTap: () => _openMailDetailsDialog(bid, subject, icon, iconColor),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                          color: isRead ? Colors.white70 : Colors.white,
                        ),
                      ),
                    ),
                    if (!isRead) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.sponsorGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    shortDesc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: Colors.white24,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _openMailDetailsDialog(
    SponsorshipBidModel bid,
    String subject,
    IconData icon,
    Color iconColor,
  ) {
    // Mark as read instantly
    setState(() {
      _readMails.add(bid.bidId);
    });

    showDialog(
      context: context,
      builder: (context) {
        String longBody;
        if (bid.status == 'Approved') {
          longBody = "Congratulations! Your auction spot promotion proposal has been officially approved by the BookMyEvent platform administrator.\n\n"
              "The visibility score for \"${bid.eventTitle}\" has been elevated globally to priority spot carousel index. Reach analytics will automatically sync click rates as public users interact with the event listings.\n\n"
              "Financial Summary:\n"
              "• Campaign ID: ${bid.bidId}\n"
              "• Bid Deployed: ₹${bid.bidAmount.toStringAsFixed(2)}\n"
              "• Current Priority status: Boost Active";
        } else if (bid.status == 'Rejected') {
          longBody = "Your auction boost request has been audited and rejected by the administration team.\n\n"
              "The target event did not comply with active catalog placement directives. The bid allocation of ₹${bid.bidAmount.toStringAsFixed(2)} has been credited back to your sponsor campaign vault.\n\n"
              "Please contact partner support for details or resubmit a boost bid with modified values.";
        } else {
          longBody = "Your proposal has been successfully registered into our distributed auction queue.\n\n"
              "Compliance teams will audit \"${bid.eventTitle}\" boost request within the upcoming 12 hours. Ensure target event metrics and billing categories match your selected campaign details.\n\n"
              "Pending Review Status:\n"
              "• Allocation Reserve: ₹${bid.bidAmount.toStringAsFixed(2)}\n"
              "• Priority elevation: Pending Approval";
        }

        return Dialog(
          backgroundColor: AppColors.backgroundDeep,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.backgroundDeep,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white10, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Audit Mail Details',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white10, height: 24),
                Text(
                  subject,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  longBody,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Close Message',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== SEED / DATE HELPERS ====================

  String _getFormattedDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  void _openBidPlacementSheet(BuildContext context, List<EventModel> events) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SponsorBidPlacementSheet(events: events);
      },
    );
  }
}

class SponsorBidPlacementSheet extends ConsumerStatefulWidget {
  final List<EventModel> events;

  const SponsorBidPlacementSheet({
    super.key,
    required this.events,
  });

  @override
  ConsumerState<SponsorBidPlacementSheet> createState() => _SponsorBidPlacementSheetState();
}

class _SponsorBidPlacementSheetState extends ConsumerState<SponsorBidPlacementSheet> {
  late String _selectedEventId;
  double _bidAmount = 150.0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedEventId = widget.events.first.id;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: BoxDecoration(
        color: AppColors.backgroundDeep,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        border: Border.all(color: Colors.white10, width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'New Spotlight Bid',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: Colors.white70),
              ),
            ],
          ),
          const Divider(color: Colors.white10, height: 16),

          const SizedBox(height: 12),

          // Event Selection Dropdown
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TARGET PUBLIC EVENT',
                style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: GlassStyles.glassDecoration(
                  opacity: 0.04,
                  borderOpacity: 0.08,
                  borderRadius: 14,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedEventId,
                    dropdownColor: AppColors.backgroundDeep,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
                    items: widget.events.map((e) {
                      return DropdownMenuItem<String>(
                        value: e.id,
                        child: Text(
                          e.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 13, color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedEventId = val);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Bid Slider Controls
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AUCTION BOOST BID AMOUNT',
                    style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.textMuted),
                  ),
                  Text(
                    '₹${_bidAmount.toStringAsFixed(0)}',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.sponsorGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Slider(
                min: 50.0,
                max: 1500.0,
                value: _bidAmount,
                activeColor: AppColors.sponsorGold,
                inactiveColor: Colors.white10,
                onChanged: (val) {
                  setState(() => _bidAmount = val);
                },
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('₹50', style: GoogleFonts.inter(fontSize: 9, color: Colors.white24)),
                  Text('₹1,500', style: GoogleFonts.inter(fontSize: 9, color: Colors.white24)),
                ],
              ),
            ],
          ),

          const Spacer(),

          // Submit Deployed Campaign
          SizedBox(
            width: double.infinity,
            height: 52,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.sponsorGold, Color(0xFFFFC107)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitCampaign,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                      )
                    : Text(
                        'Confirm Boost Campaign Placement',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Future<void> _submitCampaign() async {
    setState(() => _isSubmitting = true);

    try {
      final authState = ref.read(authProvider);
      final user = authState.currentUser;
      final sponsorBrand = user?.activeRole == 'Sponsor' ? 'RedBull' : 'RedBull';

      await ref.read(sponsorshipProvider.notifier).submitSponsorCampaign(
            eventId: _selectedEventId,
            sponsorName: sponsorBrand,
            bidAmount: _bidAmount,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Campaign Boost Bid proposed and queued successfully!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error placing boost bid: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
