import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../../../event_discovery/data/models/event_model.dart';
import 'payment_checkout_sheet.dart'; // We will wire this in Phase 10

class BookingCheckoutSheet extends ConsumerStatefulWidget {
  final EventModel event;

  const BookingCheckoutSheet({
    super.key,
    required this.event,
  });

  @override
  ConsumerState<BookingCheckoutSheet> createState() => _BookingCheckoutSheetState();
}

class _BookingCheckoutSheetState extends ConsumerState<BookingCheckoutSheet> {
  // Maps Tier Name -> Selected Quantity
  final Map<String, int> _selectedQuantities = {};

  @override
  void initState() {
    super.initState();
    // Initialize quantities to 0
    for (final tier in widget.event.ticketTiers) {
      _selectedQuantities[tier.name] = 0;
    }
  }

  int get _totalPasses {
    return _selectedQuantities.values.fold(0, (sum, q) => sum + q);
  }

  double get _subtotal {
    double sum = 0.0;
    for (final tier in widget.event.ticketTiers) {
      final qty = _selectedQuantities[tier.name] ?? 0;
      sum += tier.price * qty;
    }
    return sum;
  }

  double get _convenienceFee {
    // 8% premium booking convenience fee
    return _subtotal * 0.08;
  }

  double get _grandTotal {
    return _subtotal + _convenienceFee;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // 1. DRAG HANDLE & HEADER
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Passes',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: AppColors.glassBorder, height: 20),

          // 2. SCROLLABLE TIER SELECTION ZONE
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: widget.event.ticketTiers.length,
              itemBuilder: (context, index) {
                final tier = widget.event.ticketTiers[index];
                final qty = _selectedQuantities[tier.name] ?? 0;
                final isSoldOut = tier.remainingSeats <= 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: GlassStyles.glassDecoration(
                    opacity: qty > 0 ? 0.08 : 0.03,
                    borderOpacity: qty > 0 ? 0.18 : 0.06,
                    borderRadius: 20,
                    customColor: qty > 0 ? AppColors.primaryCyan : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Tier metadata labels
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tier.name,
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '₹${tier.price.toStringAsFixed(2)} per ticket',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textPrimary.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 6),
                            isSoldOut
                                ? Text(
                                    'Sold Out',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.redAccent,
                                    ),
                                  )
                                : Text(
                                    '${tier.remainingSeats} passes left',
                                    style: GoogleFonts.inter(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: qty > 0 ? AppColors.primaryCyan : AppColors.statusSuccess,
                                    ),
                                  ),
                          ],
                        ),
                      ),

                      // Interactive Counter buttons
                      if (!isSoldOut)
                        Row(
                          children: [
                            _buildCounterButton(
                              icon: Icons.remove_rounded,
                              onTap: qty > 0
                                  ? () {
                                      setState(() {
                                        _selectedQuantities[tier.name] = qty - 1;
                                      });
                                    }
                                  : null,
                            ),
                            Container(
                              width: 32,
                              alignment: Alignment.center,
                              child: Text(
                                '$qty',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: qty > 0 ? AppColors.primaryCyan : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            _buildCounterButton(
                              icon: Icons.add_rounded,
                              onTap: (qty < tier.remainingSeats && _totalPasses < 5)
                                  ? () {
                                      setState(() {
                                        _selectedQuantities[tier.name] = qty + 1;
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),

          // 3. REAL-TIME RECEIPT DETAILS AND BILLING SUMMARY
          if (_totalPasses > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.backgroundDeep.withValues(alpha: 0.5),
                border: Border(
                  top: BorderSide(color: AppColors.glassBorder, width: 0.8),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected Passes ($_totalPasses)',
                        style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        '₹${_subtotal.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Convenience Fee (8%)',
                        style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        '₹${_convenienceFee.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  Divider(color: AppColors.glassBorder, height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grand Total',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '₹${_grandTotal.toStringAsFixed(2)}',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryCyan,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 250.ms),

          // Warning limit indicator when total reaches max allowed limit (e.g. 5)
          if (_totalPasses >= 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Maximum limit of 5 passes per transaction reached.',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.sponsorGold,
                ),
              ),
            ).animate().shake(),

          // 4. CHECKOUT CTA ACTION BUTTON
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: Container(
                decoration: BoxDecoration(
                  gradient: _totalPasses > 0 ? AppColors.primaryGradient : null,
                  color: _totalPasses > 0 ? null : AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _totalPasses > 0
                      ? [
                          BoxShadow(
                            color: AppColors.primaryCyan.withValues(alpha: 0.25),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                  border: _totalPasses > 0 ? null : Border.all(color: AppColors.glassBorder, width: 0.8),
                ),
                child: ElevatedButton(
                  onPressed: _totalPasses > 0
                      ? () {
                          _launchPaymentCheckoutSheet(context);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _totalPasses > 0
                        ? 'Proceed to Payment — ₹${_grandTotal.toStringAsFixed(2)}'
                        : 'Select passes to proceed',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _totalPasses > 0 ? Colors.black : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton({required IconData icon, required VoidCallback? onTap}) {
    final isEnabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.primaryCyan.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isEnabled ? AppColors.primaryCyan.withValues(alpha: 0.3) : AppColors.glassBorder,
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isEnabled ? AppColors.primaryCyan : AppColors.textSecondary.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  void _launchPaymentCheckoutSheet(BuildContext context) {
    // Collect pass quantities details to process bookings
    final selectedTiers = <String, int>{};
    _selectedQuantities.forEach((key, val) {
      if (val > 0) {
        selectedTiers[key] = val;
      }
    });

    // Close the Passes selector bottom sheet
    Navigator.pop(context);

    // Launch Phase 10 Payment checkout sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return PaymentCheckoutSheet(
          event: widget.event,
          selectedTiers: selectedTiers,
          grandTotal: _grandTotal,
        );
      },
    );
  }
}
