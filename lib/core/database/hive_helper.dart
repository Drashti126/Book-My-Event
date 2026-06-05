import 'package:hive_flutter/hive_flutter.dart';
import '../../features/event_discovery/data/models/event_model.dart';
import '../../features/booking/data/models/booking_model.dart';
import '../../features/sponsorship/data/models/sponsorship_bid_model.dart';
import 'system_log_model.dart';
import 'database_keys.dart';

class HiveHelper {
  static Future<void> init() async {
    // 1. Initialize Hive Flutter path providers
    await Hive.initFlutter();

    // 2. Register all manual TypeAdapters
    _registerAdapters();

    // 3. Open all core boxes in memory
    await _openBoxes();
  }

  static void _registerAdapters() {
    Hive.registerAdapter(EventModelAdapter());
    Hive.registerAdapter(TicketTierAdapter());
    Hive.registerAdapter(BookingModelAdapter());
    Hive.registerAdapter(SponsorshipBidModelAdapter());
    Hive.registerAdapter(SystemLogModelAdapter());
  }

  static Future<void> _openBoxes() async {
    await Hive.openBox<EventModel>(DatabaseKeys.eventsBox);
    await Hive.openBox<BookingModel>(DatabaseKeys.bookingsBox);
    await Hive.openBox<SponsorshipBidModel>(DatabaseKeys.sponsorBidsBox);
    await Hive.openBox<SystemLogModel>(DatabaseKeys.logsBox);
    await Hive.openBox<String>(DatabaseKeys.usersBox); // Stores active role & login details
  }

  // Clear all boxes database utility (useful for resetting database)
  static Future<void> clearDatabase() async {
    await Hive.box<EventModel>(DatabaseKeys.eventsBox).clear();
    await Hive.box<BookingModel>(DatabaseKeys.bookingsBox).clear();
    await Hive.box<SponsorshipBidModel>(DatabaseKeys.sponsorBidsBox).clear();
    await Hive.box<SystemLogModel>(DatabaseKeys.logsBox).clear();
    await Hive.box<String>(DatabaseKeys.usersBox).clear();
  }
}
