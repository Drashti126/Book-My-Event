import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/mock_event_repository.dart';
import '../../../booking/data/repositories/mock_booking_repository.dart';

final adminRepositoryProvider = Provider((ref) => AdminRepository());

final adminAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final events = ref.watch(activeEventsProvider);
  final bookings = ref.watch(bookingsProvider);
  
  // Force local dynamic calculation so UI exactly matches the local state
  double totalRevenue = 0;
  for (var b in bookings) {
    totalRevenue += b.totalPrice;
  }

  return {
    'totalUsers': 1,
    'totalEvents': events.length,
    'totalBookings': bookings.length,
    'totalRevenue': totalRevenue.toInt(),
  };
});

final realEventsProvider = FutureProvider<List<dynamic>>((ref) async {
  final repo = ref.watch(adminRepositoryProvider);
  return repo.getEvents();
});
