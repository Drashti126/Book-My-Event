import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/database/database_keys.dart';
import '../../../../core/services/system_log_service.dart';
import '../models/event_model.dart';

class MockEventRepository {
  final Box<EventModel> _eventsBox = Hive.box<EventModel>(DatabaseKeys.eventsBox);
  final SystemLogService _logService;

  MockEventRepository(this._logService);

  // Read all events with dynamic prioritization sorting
  List<EventModel> getEvents({
    String? categoryFilter,
    String? searchQuery,
    bool includePast = false,
  }) {
    List<EventModel> list = _eventsBox.values.toList();

    // 1. Filter out past events if not requested (and vice versa)
    if (!includePast) {
      list = list.where((e) => !e.isPastEvent).toList();
    } else {
      list = list.where((e) => e.isPastEvent).toList();
    }

    // 2. Category Filter
    if (categoryFilter != null && categoryFilter.toLowerCase() != 'all') {
      list = list.where((e) => e.category.toLowerCase() == categoryFilter.toLowerCase()).toList();
    }

    // 3. Search Query Filter (Checks title, description, venue, speakers)
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase().trim();
      list = list.where((e) {
        return e.title.toLowerCase().contains(query) ||
            e.description.toLowerCase().contains(query) ||
            e.venue.toLowerCase().contains(query) ||
            e.speakers.any((s) => s.toLowerCase().contains(query));
      }).toList();
    }

    // 4. Prioritization Ranking Engine sorting
    list.sort((a, b) {
      // Rule 1: Sponsored Priority
      if (a.isSponsored != b.isSponsored) {
        return a.isSponsored ? -1 : 1;
      }
      // Rule 2: Trending Priority
      if (a.isTrending != b.isTrending) {
        return a.isTrending ? -1 : 1;
      }
      // Rule 3: Date Chronological (Closer upcoming event is higher)
      return a.date.compareTo(b.date);
    });

    return list;
  }

  // Create a new event
  Future<void> addEvent(EventModel event) async {
    await _eventsBox.put(event.id, event);
    _logService.addLog('Event created: ${event.title}', 'DATABASE');
  }

  // Update an existing event
  Future<void> updateEvent(EventModel event) async {
    await _eventsBox.put(event.id, event);
    _logService.addLog('Event updated: ${event.title}', 'DATABASE');
  }

  // Get a specific event by ID 
  EventModel? getEventById(String id) {
    return _eventsBox.get(id);
  }

  // Create or Update Event (Admin flow)
  Future<void> saveEvent(EventModel event) async {
    final isNew = !_eventsBox.containsKey(event.id);
    await _eventsBox.put(event.id, event);
    _logService.addLog(
      isNew
          ? 'Admin created new Event: "${event.title}" under ${event.category} category.'
          : 'Admin updated Event details for: "${event.title}".',
      'admin',
    );
  }

  // Delete Event (Admin flow)
  Future<void> deleteEvent(String id) async {
    final event = _eventsBox.get(id);
    if (event != null) {
      await _eventsBox.delete(id);
      _logService.addLog('Admin deleted Event inventory: "${event.title}".', 'admin');
    }
  }

  // Increment click metrics for sponsor billing
  Future<void> incrementSponsorClicks(String id) async {
    final event = _eventsBox.get(id);
    if (event != null && event.isSponsored) {
      event.sponsorClicks += 1;
      event.sponsorReach += 15; // Simulated extra organic reach per click
      await _eventsBox.put(id, event);
    }
  }
}

// Riverpod Provider for Event Repository
final eventRepositoryProvider = Provider<MockEventRepository>((ref) {
  final logService = ref.watch(systemLogServiceProvider);
  return MockEventRepository(logService);
});

// Reactive Active Events List state Provider
class ActiveEventsNotifier extends StateNotifier<List<EventModel>> {
  final MockEventRepository _repo;
  final bool includePast;
  String _category = 'All';
  String _query = '';

  ActiveEventsNotifier(this._repo, {this.includePast = false}) : super([]) {
    _refresh();
  }

  void setFilter({String? category, String? query}) {
    if (category != null) _category = category;
    if (query != null) _query = query;
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/events')).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final List<EventModel> apiEvents = data.map((json) {
          return EventModel(
            id: json['id'],
            title: json['title'],
            category: json['category'] ?? 'Music',
            description: json['description'] ?? '',
            bannerUrl: json['imageUrl'] ?? 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?ixlib=rb-4.0.3&auto=format&fit=crop&w=1242&q=80',
            venue: json['location'] ?? 'Unknown Venue',
            date: DateTime.parse(json['date']),
            time: '18:00', // Default time since NestJS might not separate it
            ticketTiers: (json['ticketTypes'] as List<dynamic>?)?.map<TicketTier>((t) => TicketTier(
              name: t['name'],
              price: (t['price'] as num).toDouble(),
              totalSeats: t['capacity'],
              bookedSeats: (t['capacity'] as int) - (t['available'] as int),
            )).toList() ?? [],
            speakers: [],
            galleryUrls: [],
          );
        }).toList();

        // Apply filters directly to apiEvents since DB is now populated
        List<EventModel> filtered = apiEvents;
        
        if (!includePast) {
          filtered = filtered.where((e) => !e.isPastEvent).toList();
        } else {
          filtered = filtered.where((e) => e.isPastEvent).toList();
        }

        if (_category != 'All') {
          filtered = filtered.where((e) => e.category.toLowerCase() == _category.toLowerCase()).toList();
        }

        if (_query.isNotEmpty) {
          final q = _query.toLowerCase();
          filtered = filtered.where((e) => e.title.toLowerCase().contains(q) || e.venue.toLowerCase().contains(q)).toList();
        }

        state = filtered;
      }
    } catch (e) {
      _repo._logService.addLog("Failed to fetch real events: $e", "error");
      // Fallback to local mock data if network fails
      state = _repo.getEvents(
        categoryFilter: _category,
        searchQuery: _query,
        includePast: includePast,
      );
    }
  }

  void triggerRefresh() {
    _refresh();
  }
}

final activeEventsProvider = StateNotifierProvider<ActiveEventsNotifier, List<EventModel>>((ref) {
  final repo = ref.watch(eventRepositoryProvider);
  return ActiveEventsNotifier(repo, includePast: false);
});

// Reactive Past Events List state Provider
final pastEventsProvider = StateNotifierProvider<ActiveEventsNotifier, List<EventModel>>((ref) {
  final repo = ref.watch(eventRepositoryProvider);
  return ActiveEventsNotifier(repo, includePast: true);
});
