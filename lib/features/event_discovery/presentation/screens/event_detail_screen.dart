import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../../data/models/event_model.dart';
import '../../../booking/presentation/screens/booking_checkout_sheet.dart'; // We will wire this in Phase 9

class EventDetailScreen extends ConsumerWidget {
  final EventModel event;

  const EventDetailScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startPrice = event.ticketTiers.isNotEmpty 
        ? event.ticketTiers.map((t) => t.price).reduce((a, b) => a < b ? a : b)
        : 0.0;
    final totalRemainingSeats = event.ticketTiers.fold<int>(0, (sum, tier) => sum + tier.remainingSeats);
    final isSoldOut = event.ticketTiers.isEmpty || totalRemainingSeats <= 0;

    return Scaffold(
      backgroundColor: AppColors.backgroundDeep,
      body: Stack(
        children: [
          // Main Scroll View
          CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              // 1. COLLAPSIBLE SLIVER HEADER WITH HERO BANNER
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.backgroundDeep,
                elevation: 0,
                leading: Container(
                  margin: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                      width: 0.8,
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 0.8,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.share_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Event link copied to clipboard!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [
                    StretchMode.zoomBackground,
                    StretchMode.blurBackground,
                  ],
                  background: Stack(
                    children: [
                      // High-res Image Cover
                      Positioned.fill(
                        child: event.bannerUrl.startsWith('assets/')
                            ? Image.asset(
                                event.bannerUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[900]),
                              )
                            : Image.network(
                                event.bannerUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[900]),
                              ),
                      ),
                      // Immersive bottom fade to dark slate background
                      Positioned.fill(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.black54,
                                AppColors.backgroundDeep,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. SCROLLABLE DETAILS SHEET BODY
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // Hot, Trending, or Promoted Badges
                      Row(
                        children: [
                          if (event.isSponsored) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.sponsorGold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.sponsorGold,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 11,
                                    color: AppColors.sponsorGold,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'PROMOTED BY ${event.sponsorCompany?.toUpperCase() ?? 'PARTNER'}',
                                    style: GoogleFonts.inter(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.sponsorGold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (event.isTrending) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryCyan.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.primaryCyan,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 11,
                                    color: AppColors.primaryCyan,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'TRENDING SELLS',
                                    style: GoogleFonts.inter(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primaryCyan,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryCyan.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.primaryCyan.withValues(alpha: 0.2),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              event.category.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryCyan,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),

                      const SizedBox(height: 16),

                      // Event Main Title
                      Text(
                        event.title,
                        style: GoogleFonts.outfit(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideX(begin: -0.05, end: 0),

                      const SizedBox(height: 20),

                      // 3. EVENT TIMINGS & VENUE CARD
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: GlassStyles.glassDecoration(
                          opacity: 0.04,
                          borderOpacity: 0.08,
                          borderRadius: 20,
                        ),
                        child: Column(
                          children: [
                            // Date row
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryCyan.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_month_rounded,
                                    color: AppColors.primaryCyan,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _getFormattedFullDate(event.date),
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Show starts at ${event.time} PM',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(color: Colors.white10, height: 1),
                            ),
                            // Venue row
                            GestureDetector(
                              onTap: () => _openInteractiveMapSheet(context),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryCyan.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.location_on_rounded,
                                      color: AppColors.primaryCyan,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          event.venue.split(',').first,
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          event.venue.contains(',')
                                              ? event.venue.substring(event.venue.indexOf(',') + 1).trim()
                                              : event.venue,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.map_outlined,
                                    color: AppColors.primaryCyan,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),

                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

                      const SizedBox(height: 24),

                      // 4. ABOUT THE EVENT BLOCK
                      Text(
                        'About The Event',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 5. SPEAKER OR PERFORMER AVATARS
                      if (event.speakers.isNotEmpty) ...[
                        Text(
                          event.category.toLowerCase() == 'comedy' ? 'Featuring Artist' : 'Performers & Speakers',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: event.speakers.length,
                            itemBuilder: (context, index) {
                              final speaker = event.speakers[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 18),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.primaryCyan.withValues(alpha: 0.3),
                                          width: 1.5,
                                        ),
                                        gradient: AppColors.primaryGradient,
                                      ),
                                      alignment: Alignment.center,
                                      child: CircleAvatar(
                                        radius: 28,
                                        backgroundColor: AppColors.backgroundDeep,
                                        child: Text(
                                          speaker.split(' ').map((s) => s[0]).take(2).join(),
                                          style: GoogleFonts.outfit(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryCyan,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      speaker,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // 6. EVENT GALLERY VIEWPORT
                      if (event.galleryUrls.isNotEmpty) ...[
                        Text(
                          'Arena & Event Showcase',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 110,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: event.galleryUrls.length,
                            itemBuilder: (context, index) {
                              final url = event.galleryUrls[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    url,
                                    width: 160,
                                    height: 110,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 160,
                                      height: 110,
                                      color: Colors.white12,
                                      child: const Icon(Icons.image, color: Colors.white30),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // 7. LIVE SEATS AVAILABILITY INDICATOR
                      Text(
                        'Live Seat Inventory',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Column(
                        children: event.ticketTiers.map((tier) {
                          final percentBooked = tier.totalSeats > 0 ? (tier.bookedSeats / tier.totalSeats) : 0.0;
                          final isTierSoldOut = tier.remainingSeats <= 0;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: GlassStyles.glassDecoration(
                              opacity: 0.03,
                              borderOpacity: 0.06,
                              borderRadius: 14,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tier.name,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    isTierSoldOut
                                        ? Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.red.withValues(alpha: 0.1),
                                              border: Border.all(color: Colors.redAccent, width: 0.6),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              'SOLD OUT',
                                              style: GoogleFonts.inter(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.redAccent,
                                              ),
                                            ),
                                          )
                                        : Text(
                                            '${tier.remainingSeats} Seats Available',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.statusSuccess,
                                            ),
                                          ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Seats Meter Progress bar
                                Stack(
                                  children: [
                                    Container(
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: AppColors.glassBorder,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: percentBooked,
                                      child: Container(
                                        height: 6,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: isTierSoldOut
                                                ? [Colors.red, Colors.redAccent]
                                                : [AppColors.primaryCyan, AppColors.electricPurple],
                                          ),
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      // Bottom spacing for padding above the bottom float drawer
                      const SizedBox(height: 170),
                    ],
                  ),
                ),
              ),
            ],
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STARTING AT',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${startPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                isSoldOut
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.glassBorder,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          'Sold Out',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryCyan.withValues(alpha: 0.25),
                              blurRadius: 15,
                              spreadRadius: 1,
                            )
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            _triggerPassSelectionFlow(context, ref);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Select Passes',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getFormattedFullDate(DateTime date) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return "${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  void _triggerPassSelectionFlow(BuildContext context, WidgetRef ref) {
    // Phase 9: Opens the gorgeous bottom select passes checkout sheet.
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BookingCheckoutSheet(event: event);
      },
    );
  }

  // ==================== GEOLOCATION & MOCK INTERACTIVE MAPS ====================
  void _openInteractiveMapSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        double currentDistanceMultiplier = 1.0;
        int activeTransitMode = 0; // 0 = Driving, 1 = Transit, 2 = Walking

        final List<Map<String, dynamic>> travelModes = [
          {'name': 'Driving', 'icon': Icons.directions_car_rounded, 'baseTime': 18, 'baseDist': 6.2},
          {'name': 'Transit', 'icon': Icons.directions_transit_rounded, 'baseTime': 35, 'baseDist': 7.8},
          {'name': 'Walking', 'icon': Icons.directions_walk_rounded, 'baseTime': 72, 'baseDist': 5.8},
        ];

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final activeMode = travelModes[activeTransitMode];
            final double currentDistance = activeMode['baseDist'] * currentDistanceMultiplier;
            final int currentDuration = (activeMode['baseTime'] * currentDistanceMultiplier).toInt();

            return Container(
              height: MediaQuery.of(context).size.height * 0.76,
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                border: Border.all(color: AppColors.glassBorder, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Grab Handle
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 50,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Navigation Route',
                              style: GoogleFonts.outfit(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Destination: ${event.title}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close_rounded, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.glassBorder, height: 12),

                  // Simulated Live Map Canvas Box
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundDeep,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.glassBorder, width: 1.2),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: MapLinesPainter(routeOffset: currentDistanceMultiplier),
                            ),
                          ),

                          // Floating dynamic ETA badge
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.glassBorder),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  )
                                ],
                              ),
                              child: Row(
                                children: [
                                  Icon(activeMode['icon'], color: AppColors.primaryCyan, size: 18),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$currentDuration min',
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${currentDistance.toStringAsFixed(1)} km left',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Interactive Slider to simulate travel progress!
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.glassBorder),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  )
                                ],
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'START',
                                    style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      min: 0.05,
                                      max: 1.0,
                                      value: currentDistanceMultiplier,
                                      activeColor: AppColors.primaryCyan,
                                      inactiveColor: AppColors.glassBorder,
                                      onChanged: (val) {
                                        setSheetState(() {
                                          currentDistanceMultiplier = val;
                                        });
                                      },
                                    ),
                                  ),
                                  Text(
                                    'ARRIVED',
                                    style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.primaryCyan),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Travel mode pills row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(travelModes.length, (idx) {
                        final mode = travelModes[idx];
                        final isSel = activeTransitMode == idx;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => activeTransitMode = idx),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSel ? AppColors.primaryCyan.withValues(alpha: 0.15) : AppColors.backgroundDeep.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSel ? AppColors.primaryCyan : AppColors.glassBorder,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(mode['icon'], color: isSel ? AppColors.primaryCyan : AppColors.textSecondary, size: 14),
                                  const SizedBox(width: 6),
                                  Text(
                                    mode['name'],
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isSel ? AppColors.primaryCyan : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // Actions Buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Opening routing directions in Google Maps for ${event.venue}!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Launch Navigation System',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ==================== DEEP STYLIZED MAP PAINT SYSTEM ====================
class MapLinesPainter extends CustomPainter {
  final double routeOffset;

  MapLinesPainter({this.routeOffset = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Deep slate backing
    final bgPaint = Paint()..color = const Color(0xFF0F0F14);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Draw Simulated grid streets
    final streetPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i + 15, size.height), streetPaint);
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i + 5), streetPaint);
    }

    // 3. Draw diagonal arterial avenues
    streetPaint.color = Colors.white.withValues(alpha: 0.07);
    streetPaint.strokeWidth = 4;
    canvas.drawLine(Offset(0, size.height * 0.8), Offset(size.width, size.height * 0.2), streetPaint);
    canvas.drawLine(Offset(size.width * 0.2, 0), Offset(size.width * 0.8, size.height), streetPaint);

    // 4. Draw elegant pulsing GPS circular radar rings
    final centerPoint = Offset(size.width * 0.5, size.height * 0.5);
    final radarPaint = Paint()
      ..color = AppColors.primaryCyan.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(centerPoint, 24, radarPaint);
    radarPaint.color = AppColors.primaryCyan.withValues(alpha: 0.05);
    canvas.drawCircle(centerPoint, 48, radarPaint);

    // 5. Draw active glowing route directions trail path
    final routePaint = Paint()
      ..color = AppColors.primaryCyan
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.1, size.height * 0.9)
      ..lineTo(size.width * 0.3, size.height * 0.7)
      ..lineTo(size.width * 0.45, size.height * 0.55)
      ..lineTo(centerPoint.dx, centerPoint.dy);

    // Filter paths dynamically via slider updates
    canvas.drawPath(path, routePaint);

    // 6. Draw GPS current location pulsing circle
    final currentOffset = Offset(
      size.width * 0.1 + (centerPoint.dx - size.width * 0.1) * (1.0 - routeOffset),
      size.height * 0.9 + (centerPoint.dy - size.height * 0.9) * (1.0 - routeOffset),
    );

    final currentPinPaint = Paint()
      ..color = AppColors.electricPurple
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentOffset, 8, currentPinPaint);

    currentPinPaint.color = Colors.white;
    canvas.drawCircle(currentOffset, 3, currentPinPaint);

    // 7. Draw target destination GPS pin
    final targetPinPaint = Paint()
      ..color = AppColors.primaryCyan
      ..style = PaintingStyle.fill;
    canvas.drawCircle(centerPoint, 10, targetPinPaint);

    targetPinPaint.color = Colors.black;
    canvas.drawCircle(centerPoint, 4, targetPinPaint);
  }

  @override
  bool shouldRepaint(covariant MapLinesPainter oldDelegate) => oldDelegate.routeOffset != routeOffset;
}
