import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/database/database_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/system_log_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../event_discovery/data/models/event_model.dart';
import '../models/booking_model.dart';

class MockBookingRepository {
  final Box<BookingModel> _bookingsBox = Hive.box<BookingModel>(DatabaseKeys.bookingsBox);
  final Box<EventModel> _eventsBox = Hive.box<EventModel>(DatabaseKeys.eventsBox);
  final SystemLogService _logService;

  MockBookingRepository(this._logService);

  List<BookingModel> getBookings() {
    return _bookingsBox.values.toList().reversed.toList();
  }

  // CORE TRANSACTION ENGINE: Booking execution
  Future<BookingModel> createBooking({
    required String eventId,
    required String userName,
    required String userEmail,
    required String tierName,
    required int quantity,
  }) async {
    final event = _eventsBox.get(eventId);
    if (event == null) {
      throw Exception('Target Event not found in local catalog.');
    }

    // 1. Find target tier in nested list
    final tierIndex = event.ticketTiers.indexWhere((t) => t.name == tierName);
    if (tierIndex == -1) {
      throw Exception('Requested ticket tier Class "$tierName" is invalid.');
    }

    final tier = event.ticketTiers[tierIndex];

    // 2. Validate seat availability limit
    if (tier.remainingSeats < quantity) {
      throw Exception(
        'Seat scarcity! Only ${tier.remainingSeats} seats available for ${tier.name}. Requested: $quantity.',
      );
    }

    // 3. Perform atomic state mutation (Seat decrement)
    tier.bookedSeats += quantity;
    event.ticketTiers[tierIndex] = tier;
    await _eventsBox.put(eventId, event);

    // 4. Generate transaction receipt models
    final bookingId = 'BME-${Random().nextInt(90000) + 10000}';
    final totalPrice = tier.price * quantity;
    final qrPayload = 'ID: $bookingId | Event: ${event.title} | Tier: $tierName | Qty: $quantity | Price: ₹$totalPrice';

    final booking = BookingModel(
      bookingId: bookingId,
      eventId: eventId,
      eventTitle: event.title,
      userName: userName,
      userEmail: userEmail,
      tierName: tierName,
      quantity: quantity,
      totalPrice: totalPrice,
      bookingDate: DateTime.now(),
      qrData: qrPayload,
    );

    // 5. Commit to NoSQL database
    await _bookingsBox.put(bookingId, booking);

    // 6. Record granular ecosystem console logs
    _logService.addLog(
      'User "$userName" reserved $quantity "${tier.name}" for "${event.title}". Total Price: ₹$totalPrice.',
      'user',
    );
    _logService.addLog(
      'Seat inventory updated for "${event.title}": ${tier.bookedSeats}/${tier.totalSeats} seats booked.',
      'system',
    );

    return booking;
  }
}

// Riverpod Provider for Booking Repository
final bookingRepositoryProvider = Provider<MockBookingRepository>((ref) {
  final logService = ref.watch(systemLogServiceProvider);
  return MockBookingRepository(logService);
});

// StateNotifier to trigger UI updates when a user performs a reservation
class BookingsNotifier extends StateNotifier<List<BookingModel>> {
  final MockBookingRepository _repo;
  final Ref _ref;

  BookingsNotifier(this._repo, this._ref) : super(_repo.getBookings());

  Future<BookingModel> reserveTicket({
    required String eventId,
    required String userName,
    required String userEmail,
    required String tierName,
    required int quantity,
  }) async {
      // Try to sync with backend if available
      try {
        final response = await http.post(
          Uri.parse('${ApiConstants.baseUrl}/bookings'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'eventId': eventId,
            'userName': userName,
            'userEmail': userEmail,
            'tierName': tierName,
            'quantity': quantity,
          }),
        ).timeout(const Duration(seconds: 5));
        
        if (response.statusCode != 201) {
          debugPrint('Backend booking sync failed: ${response.body}');
        }
      } catch (e) {
        debugPrint('Backend booking sync failed: $e');
      }

      // Always save locally so the app works seamlessly
      final booking = await _repo.createBooking(
        eventId: eventId,
        userName: userName,
        userEmail: userEmail,
        tierName: tierName,
        quantity: quantity,
      );
      
      refresh();

      _ref.read(notificationProvider.notifier).showNotification(
        title: 'Booking Confirmed!',
        message: 'Reserved $quantity x $tierName passes successfully! Qr Code generated.',
        icon: Icons.offline_pin_rounded,
        color: AppColors.primaryCyan,
      );

      return booking;

  }

  void refresh() {
    state = _repo.getBookings();
  }
}

final bookingsProvider = StateNotifierProvider<BookingsNotifier, List<BookingModel>>((ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  return BookingsNotifier(repo, ref);
});
