import 'package:hive/hive.dart';
import '../../features/event_discovery/data/models/event_model.dart';
import 'database_keys.dart';

class MockDatabaseSeeder {
  static Future<void> seedEventsIfNecessary() async {
    final eventsBox = Hive.box<EventModel>(DatabaseKeys.eventsBox);
    final usersBox = Hive.box<String>(DatabaseKeys.usersBox);

    // Check if seeding is already executed
    // final hasSeeded = usersBox.containsKey(DatabaseKeys.hasSeededKey);
    // if (hasSeeded && eventsBox.isNotEmpty) {
    //   return; // Already seeded
    // }

    // Seed events inventory
    await eventsBox.clear();

    // final now = DateTime.now();

    final seedEvents = [
      EventModel(
        id: 'evt-1',
        title: 'Arijit Singh Live Concert',
        category: 'Music',
        description: 'Experience the magic of Arijit Singh live in Mumbai. An evening full of soulful melodies and unforgettable memories.',
        bannerUrl: 'assets/images/concert/Arjit singh.jpg',
        venue: 'Jio World Garden, Mumbai',
        date: DateTime.parse('2026-07-15T18:00:00.000Z'),
        time: '18:00',
        speakers: ['Arijit Singh'],
        galleryUrls: [],
        ticketTiers: [
          TicketTier(name: 'Standard Pass', price: 2500, totalSeats: 300, bookedSeats: 0),
          TicketTier(name: 'VIP Pass', price: 3750, totalSeats: 100, bookedSeats: 2),
        ],
        isTrending: true,
        isSponsored: false,
      ),
      EventModel(
        id: 'evt-2',
        title: 'Google I/O Extended',
        category: 'Tech',
        description: 'Join developers to discuss the latest Google technologies.',
        bannerUrl: 'assets/images/concert/Google.jpg',
        venue: 'Bangalore International Centre',
        date: DateTime.parse('2026-08-05T09:00:00.000Z'),
        time: '09:00',
        speakers: ['Sundar Pichai', 'Demis Hassabis'],
        galleryUrls: [],
        ticketTiers: [
          TicketTier(name: 'Standard Pass', price: 500, totalSeats: 300, bookedSeats: 0),
          TicketTier(name: 'VIP Pass', price: 750, totalSeats: 100, bookedSeats: 0),
        ],
        isTrending: true,
        isSponsored: false,
      ),
      EventModel(
        id: 'evt-3',
        title: 'StandUp Showcase: Zakir Khan',
        category: 'Comedy',
        description: 'Zakir Khan live comedy special. Prepare for endless laughs.',
        bannerUrl: 'assets/images/concert/comady.jpg',
        venue: 'Delhi, India',
        date: DateTime.parse('2026-08-05T20:00:00.000Z'),
        time: '20:00',
        speakers: ['Zakir Khan'],
        galleryUrls: [],
        ticketTiers: [
          TicketTier(name: 'Standard Pass', price: 999, totalSeats: 300, bookedSeats: 0),
          TicketTier(name: 'VIP Pass', price: 1499, totalSeats: 100, bookedSeats: 0),
        ],
        isTrending: false,
        isSponsored: true,
      ),
      EventModel(
        id: 'evt-4',
        title: 'Tech Innovators Summit \'26',
        category: 'Tech',
        description: 'The biggest tech conference in Asia. Explore future tech.',
        bannerUrl: 'assets/images/concert/Tech Innovators.jpg',
        venue: 'Bengaluru, India',
        date: DateTime.parse('2026-09-10T09:00:00.000Z'),
        time: '09:00',
        speakers: [],
        galleryUrls: [],
        ticketTiers: [
          TicketTier(name: 'Standard Pass', price: 1500, totalSeats: 300, bookedSeats: 0),
          TicketTier(name: 'VIP Pass', price: 2250, totalSeats: 100, bookedSeats: 0),
        ],
        isTrending: false,
        isSponsored: false,
      ),
      EventModel(
        id: 'evt-5',
        title: 'El Clásico Screening',
        category: 'Sports',
        description: 'Live screening of Real Madrid vs Barcelona with fans.',
        bannerUrl: 'assets/images/concert/sports.jpg',
        venue: 'Pune, India',
        date: DateTime.parse('2026-10-25T00:30:00.000Z'),
        time: '00:30',
        speakers: [],
        galleryUrls: [],
        ticketTiers: [
          TicketTier(name: 'Standard Pass', price: 500, totalSeats: 300, bookedSeats: 0),
          TicketTier(name: 'VIP Pass', price: 750, totalSeats: 100, bookedSeats: 0),
        ],
        isTrending: false,
        isSponsored: false,
      ),
      EventModel(
        id: 'evt-6',
        title: 'Coldplay: Eco-Spheres Tour',
        category: 'Music',
        description: 'Coldplay\'s eco-friendly world tour. A massive spectacle.',
        bannerUrl: 'assets/images/concert/coldplay.jpg',
        venue: 'Mumbai, India',
        date: DateTime.parse('2026-11-15T18:00:00.000Z'),
        time: '18:00',
        speakers: ['Chris Martin'],
        galleryUrls: [],
        ticketTiers: [
          TicketTier(name: 'Standard Pass', price: 5000, totalSeats: 300, bookedSeats: 2),
          TicketTier(name: 'VIP Pass', price: 7500, totalSeats: 100, bookedSeats: 0),
        ],
        isTrending: true,
        isSponsored: false,
      ),
    ];

    for (final event in seedEvents) {
      await eventsBox.put(event.id, event);
    }

    // Set seeding marker true
    await usersBox.put(DatabaseKeys.hasSeededKey, 'true');
  }
}
