import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../../../event_discovery/data/models/event_model.dart';
import '../../../event_discovery/data/repositories/mock_event_repository.dart';
import '../../data/repositories/mock_booking_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../event_discovery/presentation/screens/user_offers_screen.dart';

class PaymentCheckoutSheet extends ConsumerStatefulWidget {
  final EventModel event;
  final Map<String, int> selectedTiers;
  final double grandTotal;

  const PaymentCheckoutSheet({
    super.key,
    required this.event,
    required this.selectedTiers,
    required this.grandTotal,
  });

  @override
  ConsumerState<PaymentCheckoutSheet> createState() => _PaymentCheckoutSheetState();
}

class _PaymentCheckoutSheetState extends ConsumerState<PaymentCheckoutSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  final _formKey = GlobalKey<FormState>();

  final _numberController = TextEditingController(text: '4532 7824 9012 5634');
  final _holderController = TextEditingController(text: 'ALEX MERCER');
  final _expiryController = TextEditingController(text: '12/29');
  final _cvvController = TextEditingController(text: '123');

  final FocusNode _cvvFocusNode = FocusNode();

  // Dynamic status states
  bool _isProcessing = false;
  String _processingStage = '';
  bool _isPaid = false;

  // Payment mode: 0 = Card, 1 = UPI
  int _paymentMode = 0;
  String _selectedUpi = '';
  final _upiIdController = TextEditingController(text: 'alex@paytm');

  @override
  void initState() {
    super.initState();

    // 3D Flip setup
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );

    // CVV focus triggers 3D card flip to back side
    _cvvFocusNode.addListener(() {
      if (_cvvFocusNode.hasFocus) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    });

    // Re-draw card preview on input updates
    _numberController.addListener(() => setState(() {}));
    _holderController.addListener(() => setState(() {}));
    _expiryController.addListener(() => setState(() {}));
    _cvvController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _flipController.dispose();
    _numberController.dispose();
    _holderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cvvFocusNode.dispose();
    _upiIdController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (_paymentMode == 0 && !_formKey.currentState!.validate()) return;
    if (_paymentMode == 1 && _selectedUpi.isEmpty && _upiIdController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a UPI app or enter a UPI ID')),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _processingStage = 'Securing communication channel...';
    });

    // Stage 1 simulated delay
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _processingStage = 'Authorizing payment with issuer bank...');

    // Stage 2 simulated delay
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _processingStage = 'Booking tickets & updating seat vaults...');

    // Save actual booking reservations in SQLite/Hive box!
    try {
      final authState = ref.read(authProvider);
      final user = authState.currentUser;
      final userName = user?.name ?? 'Alex Mercer';
      final userEmail = user?.email ?? 'alex@gmail.com';

      final bookingsNotifier = ref.read(bookingsProvider.notifier);

      for (final entry in widget.selectedTiers.entries) {
        await bookingsNotifier.reserveTicket(
          eventId: widget.event.id,
          userName: userName,
          userEmail: userEmail,
          tierName: entry.key,
          quantity: entry.value,
        );
      }

      // Refresh discovery events state to reflect remaining seats decrement instantly
      ref.read(activeEventsProvider.notifier).triggerRefresh();

      if (!mounted) return;
      setState(() {
        _processingStage = 'Transaction successfully authorized!';
        _isPaid = true;
      });

      await Future.delayed(const Duration(milliseconds: 1500));
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reservation failed: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!mounted) return;
    // Complete and pop back to shell
    Navigator.pop(context); // Close Payment Sheet
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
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
      child: Stack(
        children: [
          // A. Form Content Page
          IgnorePointer(
            ignoring: _isProcessing,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Drag Handle
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.glassBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Payment Gateway',
                              style: GoogleFonts.outfit(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Total booking charge: ₹${widget.grandTotal.toStringAsFixed(2)}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.primaryCyan,
                                fontWeight: FontWeight.bold,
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
                    const SizedBox(height: 16),

                    // ── Payment Mode Tab (Card | UPI) ──
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundDeep.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Row(
                        children: [
                          _buildModeTab(0, Icons.credit_card_rounded, 'Card'),
                          _buildModeTab(1, Icons.smartphone_rounded, 'UPI'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── CARD TAB ──
                    if (_paymentMode == 0) ...[
                      AnimatedBuilder(
                        animation: _flipAnimation,
                        builder: (context, child) {
                          final angle = _flipAnimation.value * pi;
                          final isBack = angle >= pi / 2;
                          return Transform(
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(angle),
                            alignment: Alignment.center,
                            child: isBack
                                ? Transform(
                                    transform: Matrix4.identity()..rotateY(pi),
                                    alignment: Alignment.center,
                                    child: _buildCardBack(),
                                  )
                                : _buildCardFront(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      _buildGlassTextField(
                        controller: _numberController,
                        hintText: 'xxxx xxxx xxxx xxxx',
                        labelText: 'Card Number',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.credit_card_rounded,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                          _CardNumberFormatter(),
                        ],
                        validator: (value) {
                          if (_paymentMode != 0) return null;
                          if (value == null || value.length < 19) return 'Enter valid 16-digit card number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildGlassTextField(
                        controller: _holderController,
                        hintText: 'e.g. ALEX MERCER',
                        labelText: 'Cardholder Name',
                        textCapitalization: TextCapitalization.characters,
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (value) {
                          if (_paymentMode != 0) return null;
                          if (value == null || value.trim().isEmpty) return 'Cardholder name is required';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildGlassTextField(
                              controller: _expiryController,
                              hintText: 'MM/YY',
                              labelText: 'Expiry Date',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.calendar_today_rounded,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                                _CardExpiryFormatter(),
                              ],
                              validator: (value) {
                                if (_paymentMode != 0) return null;
                                if (value == null || value.length < 5) return 'Enter valid date';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildGlassTextField(
                              controller: _cvvController,
                              focusNode: _cvvFocusNode,
                              hintText: '•••',
                              labelText: 'CVV',
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.lock_outline_rounded,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              validator: (value) {
                                if (_paymentMode != 0) return null;
                                if (value == null || value.length < 3) return 'Required';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    // ── UPI TAB ──
                    if (_paymentMode == 1) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Select UPI App',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildUpiOption('gpay', 'GPay', const Color(0xFF4285F4)),
                          _buildUpiOption('phonepe', 'PhonePe', const Color(0xFF5F259F)),
                          _buildUpiOption('paytm', 'Paytm', const Color(0xFF00BAF2)),
                          _buildUpiOption('bhim', 'BHIM', const Color(0xFF0F5F3E)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(child: Divider(color: AppColors.glassBorder)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('or enter UPI ID',
                                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                          ),
                          Expanded(child: Divider(color: AppColors.glassBorder)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildGlassTextField(
                        controller: _upiIdController,
                        hintText: 'yourname@upi',
                        labelText: 'UPI ID',
                        prefixIcon: Icons.alternate_email_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'e.g. mobilenumber@paytm, name@okicici, name@ybl',
                        style: GoogleFonts.inter(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    ],
                    
                    const SizedBox(height: 24),

                    // ── OFFERS & PROMOS ──
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.backgroundDeep.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.3), width: 1),
                      ),
                      child: ListTile(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const UserOffersScreen()));
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryCyan.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.local_offer_outlined, color: AppColors.primaryCyan, size: 20),
                        ),
                        title: Text(
                          'View Offers & Promos',
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── PAY BUTTON ──
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryCyan.withValues(alpha: 0.25),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _processPayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            _paymentMode == 1
                                ? 'Pay ₹${widget.grandTotal.toStringAsFixed(2)} via UPI'
                                : 'Authorize & Pay ₹${widget.grandTotal.toStringAsFixed(2)}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_rounded, size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '256-bit SSL secured payment',
                          style: GoogleFonts.inter(fontSize: 10, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ),

          // B. TRANSACTION LOADING SPINNER OVERLAY
          if (_isProcessing)
            Positioned.fill(
              child: Container(
                color: AppColors.backgroundCard.withValues(alpha: 0.96),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _isPaid
                            ? Container(
                                width: 80,
                                height: 80,
                                decoration: const BoxDecoration(
                                  color: AppColors.statusSuccess,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 44,
                                  color: Colors.black,
                                ),
                              ).animate().scale(duration: 400.ms, curve: Curves.elasticOut)
                            : SizedBox(
                                width: 64,
                                height: 64,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryCyan),
                                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                        const SizedBox(height: 32),
                        Text(
                          _isPaid ? 'Payment Success!' : 'Processing Transaction',
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _processingStage,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: _isPaid ? AppColors.statusSuccess : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate(key: ValueKey(_processingStage)).fadeIn().slideY(begin: 0.2, end: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==================== SUB-WIDGET CARD LAYOUTS ====================

  Widget _buildModeTab(int index, IconData icon, String label) {
    final isSelected = _paymentMode == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _paymentMode = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryCyan.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryCyan.withValues(alpha: 0.4) : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: isSelected ? AppColors.primaryCyan : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.primaryCyan : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpiOption(String key, String name, Color color) {
    final isSelected = _selectedUpi == key;
    return GestureDetector(
      onTap: () => setState(() => _selectedUpi = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : AppColors.glassBorder,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 8, spreadRadius: 1)]
              : [],
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  name[0],
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardFront() {
    final number = _numberController.text.isEmpty ? '4532 7824 9012 5634' : _numberController.text;
    final holder = _holderController.text.isEmpty ? 'ALEX MERCER' : _holderController.text.toUpperCase();
    final expiry = _expiryController.text.isEmpty ? '12/29' : _expiryController.text;

    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.2), width: 1),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F2027),
            Color(0xFF203A43),
            Color(0xFF2C5364),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryCyan.withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: 2,
          )
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Visa and Chip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Gold Chip Symbol
              Container(
                width: 40,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.amber[300],
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              Text(
                'VISA',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),

          // Card Number
          Text(
            number,
            style: GoogleFonts.shareTechMono(
              fontSize: 20,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),

          // Holder & Expiry
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CARD HOLDER',
                      style: GoogleFonts.inter(
                        fontSize: 8,
                        color: Colors.white54,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      holder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'EXPIRES',
                    style: GoogleFonts.inter(
                      fontSize: 8,
                      color: Colors.white54,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    expiry,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack() {
    final cvv = _cvvController.text.isEmpty ? '•••' : _cvvController.text;

    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12, width: 1),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2C5364),
            Color(0xFF203A43),
            Color(0xFF0F2027),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // Magnetic Stripe
          Container(
            height: 40,
            width: double.infinity,
            color: Colors.black,
          ),
          const SizedBox(height: 24),
          // CVV Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 36,
                    color: Colors.white12,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      'AUTHORIZED SIGNATURE',
                      style: GoogleFonts.inter(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.white30,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 36,
                  width: 60,
                  color: Colors.amber[100],
                  alignment: Alignment.center,
                  child: Text(
                    cvv,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Simulated secure card for transaction booking environment. Not a real banking system.',
              style: GoogleFonts.inter(
                fontSize: 6.5,
                color: Colors.white24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== GLASS TEXT FIELD BUILDER ====================

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hintText,
    required String labelText,
    required IconData prefixIcon,
    FocusNode? focusNode,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: GlassStyles.glassDecoration(
        opacity: 0.04,
        borderOpacity: 0.08,
        borderRadius: 16,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        validator: validator,
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted),
          hintText: hintText,
          hintStyle: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted),
          prefixIcon: Icon(prefixIcon, color: AppColors.textMuted, size: 18),
          border: InputBorder.none,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
        ),
      ),
    );
  }
}

// ==================== CUSTOM INPUT FORMATTERS ====================

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' '); // add space every 4 digits
      }
    }

    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

class _CardExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 2 == 0 && nonZeroIndex != text.length) {
        buffer.write('/'); // add slash after 2 digits
      }
    }

    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}
