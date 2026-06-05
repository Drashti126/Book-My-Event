import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'dart:math';
import '../../../../core/database/database_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/system_log_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../event_discovery/data/models/event_model.dart';
import '../../../event_discovery/data/repositories/mock_event_repository.dart';
import '../models/sponsorship_bid_model.dart';

class MockSponsorshipRepository {
  final Box<SponsorshipBidModel> _bidsBox = Hive.box<SponsorshipBidModel>(DatabaseKeys.sponsorBidsBox);
  final Box<EventModel> _eventsBox = Hive.box<EventModel>(DatabaseKeys.eventsBox);
  final SystemLogService _logService;

  MockSponsorshipRepository(this._logService);

  List<SponsorshipBidModel> getBids() {
    return _bidsBox.values.toList().reversed.toList();
  }

  // SUBMIT BID (Sponsor Workspace flow)
  Future<SponsorshipBidModel> submitBid({
    required String eventId,
    required String sponsorName,
    required double bidAmount,
  }) async {
    final event = _eventsBox.get(eventId);
    if (event == null) {
      throw Exception('Target Event not found in catalog.');
    }

    final bidId = 'BID-${Random().nextInt(90000) + 10000}';
    final bid = SponsorshipBidModel(
      bidId: bidId,
      eventId: eventId,
      eventTitle: event.title,
      sponsorName: sponsorName,
      bidAmount: bidAmount,
      status: 'Pending',
      bidDate: DateTime.now(),
    );

    await _bidsBox.put(bidId, bid);

    _logService.addLog(
      'Sponsor "$sponsorName" submitted boost bid of ₹$bidAmount for: "${event.title}". Status: Pending Admin review.',
      'sponsor',
    );

    return bid;
  }

  // APPROVE BID (Admin Flow -> elevates event search ranking priority)
  Future<void> approveBid(String bidId) async {
    final bid = _bidsBox.get(bidId);
    if (bid == null) throw Exception('Sponsorship campaign bid not found.');

    final event = _eventsBox.get(bid.eventId);
    if (event == null) throw Exception('Associated Event not found in catalog.');

    // 1. Mutate bid status to Approved
    bid.status = 'Approved';
    await _bidsBox.put(bidId, bid);

    // 2. Elevate event flags
    event.isSponsored = true;
    event.sponsorCompany = bid.sponsorName;
    // Initialize dummy/mock performance indicators
    event.sponsorReach = 100 + Random().nextInt(500);
    event.sponsorClicks = 5 + Random().nextInt(30);
    await _eventsBox.put(event.id, event);

    // 3. Emit logs
    _logService.addLog(
      'Admin APPROVED sponsorship boost for "${event.title}" from sponsor: "${bid.sponsorName}".',
      'admin',
    );
    _logService.addLog(
      'Event visibility updated! "${event.title}" elevated to Top Priority in active search and listing results.',
      'system',
    );
  }

  // REJECT BID (Admin Flow)
  Future<void> rejectBid(String bidId) async {
    final bid = _bidsBox.get(bidId);
    if (bid == null) throw Exception('Sponsorship campaign bid not found.');

    bid.status = 'Rejected';
    await _bidsBox.put(bidId, bid);

    _logService.addLog(
      'Admin REJECTED sponsorship boost request for "${bid.eventTitle}" from sponsor: "${bid.sponsorName}".',
      'admin',
    );
  }
}

// Riverpod Provider for Sponsorship Repository
final sponsorshipRepositoryProvider = Provider<MockSponsorshipRepository>((ref) {
  final logService = ref.watch(systemLogServiceProvider);
  return MockSponsorshipRepository(logService);
});

// StateNotifier for dynamic campaigns list
class SponsorshipNotifier extends StateNotifier<List<SponsorshipBidModel>> {
  final MockSponsorshipRepository _repo;
  final Ref _ref;

  SponsorshipNotifier(this._repo, this._ref) : super(_repo.getBids());

  Future<void> submitSponsorCampaign({
    required String eventId,
    required String sponsorName,
    required double bidAmount,
  }) async {
    await _repo.submitBid(eventId: eventId, sponsorName: sponsorName, bidAmount: bidAmount);
    state = _repo.getBids(); // Refresh state

    _ref.read(notificationProvider.notifier).showNotification(
      title: 'Campaign Bid Placed',
      message: 'Your sponsor boost bid of ₹$bidAmount is queued for review!',
      icon: Icons.gavel_rounded,
      color: AppColors.sponsorGold,
    );
  }

  Future<void> approveCampaign(String bidId) async {
    await _repo.approveBid(bidId);
    state = _repo.getBids(); // Refresh lists
    _ref.read(activeEventsProvider.notifier).triggerRefresh(); // Refresh home event lists instantly!

    _ref.read(notificationProvider.notifier).showNotification(
      title: 'Sponsorship Approved!',
      message: 'Campaign boost activated successfully!',
      icon: Icons.verified_rounded,
      color: AppColors.statusSuccess,
    );
  }

  Future<void> rejectCampaign(String bidId) async {
    await _repo.rejectBid(bidId);
    state = _repo.getBids(); // Refresh lists

    _ref.read(notificationProvider.notifier).showNotification(
      title: 'Sponsorship Rejected',
      message: 'Campaign bid proposal has been rejected.',
      icon: Icons.cancel_rounded,
      color: AppColors.statusError,
    );
  }

  void refresh() {
    state = _repo.getBids();
  }
}

final sponsorshipProvider = StateNotifierProvider<SponsorshipNotifier, List<SponsorshipBidModel>>((ref) {
  final repo = ref.watch(sponsorshipRepositoryProvider);
  return SponsorshipNotifier(repo, ref);
});
