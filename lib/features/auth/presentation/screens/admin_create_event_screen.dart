import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_styles.dart';
import '../../../../core/services/notification_service.dart';
import '../../../event_discovery/data/models/event_model.dart';
import '../../../event_discovery/data/repositories/mock_event_repository.dart';
import '../../../event_discovery/presentation/providers/admin_provider.dart';

class AdminCreateEventScreen extends ConsumerStatefulWidget {
  const AdminCreateEventScreen({super.key});

  @override
  ConsumerState<AdminCreateEventScreen> createState() => _AdminCreateEventScreenState();
}

class _AdminCreateEventScreenState extends ConsumerState<AdminCreateEventScreen> {
  int _currentStep = 0;
  final int _totalSteps = 7;
  
  // Form Controllers
  final _titleController = TextEditingController();
  String _selectedCategory = 'Music';
  final _descController = TextEditingController();
  final _organizerController = TextEditingController();

  DateTime? _startDate;
  TimeOfDay? _startTime;

  final _venueNameController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  final _bannerUrlController = TextEditingController();
  final _galleryUrlController = TextEditingController();
  final List<String> _galleryUrls = [];

  // Speakers
  final List<Map<String, String>> _speakers = [];
  final _speakerNameController = TextEditingController();
  final _speakerRoleController = TextEditingController();

  // Tickets
  final List<TicketTier> _tickets = [];
  final _ticketNameController = TextEditingController();
  final _ticketPriceController = TextEditingController();
  final _ticketSeatsController = TextEditingController();

  // Settings
  bool _isFeatured = false;
  bool _allowSponsorship = false;

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    } else {
      _publishEvent();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _publishEvent() async {
    if (_titleController.text.isEmpty || _bannerUrlController.text.isEmpty || _startDate == null) {
      ref.read(notificationProvider.notifier).showNotification(
        title: 'Validation Error',
        message: 'Title, Banner, and Start Date are required.',
        icon: Icons.error_outline,
        color: AppColors.statusError,
      );
      return;
    }

    try {
      final repo = ref.read(adminRepositoryProvider);
      
      // 1. Create Event
      final createdEvent = await repo.createEvent({
        'title': _titleController.text,
        'category': _selectedCategory,
        'description': '${_descController.text}\n\nOrganizer: ${_organizerController.text}',
        'imageUrl': _bannerUrlController.text, // Assuming imageUrl acts as banner for now
        'bannerUrl': _bannerUrlController.text,
        'location': '${_venueNameController.text}, ${_cityController.text}',
        'date': _startDate!.toIso8601String(),
        'price': _tickets.isNotEmpty ? _tickets.first.price : 0.0,
        'status': 'PUBLISHED',
      });

      // 2. Add Ticket Types
      for (var t in _tickets) {
        await repo.createTicketType(createdEvent['id'], {
          'name': t.name,
          'price': t.price,
          'capacity': t.totalSeats,
          'available': t.totalSeats,
        });
      }

      // Refresh providers
      ref.invalidate(adminAnalyticsProvider);
      ref.invalidate(realEventsProvider);
      ref.invalidate(activeEventsProvider);

      if (mounted) {
        ref.read(notificationProvider.notifier).showNotification(
          title: 'Event Published',
          message: '${_titleController.text} is now active and visible to users!',
          icon: Icons.check_circle_rounded,
          color: AppColors.statusSuccess,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ref.read(notificationProvider.notifier).showNotification(
          title: 'Publish Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          color: AppColors.statusError,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDeep,
      appBar: AppBar(
        title: Text(
          'Create Event',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save Draft', style: TextStyle(color: AppColors.textSecondary)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildProgressIndicator(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildCurrentStepView(),
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryCyan : AppColors.glassBorder,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case 0: return _buildStepBasicDetails();
      case 1: return _buildStepDateTime();
      case 2: return _buildStepLocation();
      case 3: return _buildStepMedia();
      case 4: return _buildStepSpeakers();
      case 5: return _buildStepTickets();
      case 6: return _buildStepSettings();
      default: return const SizedBox();
    }
  }

  // ==================== STEP WIDGETS ====================

  Widget _buildStepWrapper({required String title, required String subtitle, required List<Widget> children}) {
    return SingleChildScrollView(
      key: ValueKey(_currentStep),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(subtitle, style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 30),
          ...children,
        ],
      ).animate().fadeIn().slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _buildStepBasicDetails() {
    return _buildStepWrapper(
      title: 'Basic Details',
      subtitle: 'What is this event about?',
      children: [
        _buildTextField('Event Title', _titleController),
        DropdownButtonFormField<String>(
          initialValue: _selectedCategory,
          decoration: const InputDecoration(labelText: 'Category'),
          items: ['Music', 'Comedy', 'Tech', 'Sports', 'Workshop']
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) => setState(() => _selectedCategory = v!),
        ),
        const SizedBox(height: 20),
        _buildTextField('Organizer Name', _organizerController),
        _buildTextField('Description', _descController, maxLines: 4),
      ],
    );
  }

  Widget _buildStepDateTime() {
    return _buildStepWrapper(
      title: 'Date & Time',
      subtitle: 'When will the event happen?',
      children: [
        ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.glassBorder)),
          tileColor: AppColors.backgroundCard,
          title: Text(_startDate == null ? 'Select Start Date' : '${_startDate!.toLocal()}'.split(' ')[0]),
          trailing: const Icon(Icons.calendar_month, color: AppColors.primaryCyan),
          onTap: () async {
            final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2030));
            if (date != null) setState(() => _startDate = date);
          },
        ),
        const SizedBox(height: 16),
        ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.glassBorder)),
          tileColor: AppColors.backgroundCard,
          title: Text(_startTime == null ? 'Select Start Time' : _startTime!.format(context)),
          trailing: const Icon(Icons.access_time, color: AppColors.primaryCyan),
          onTap: () async {
            final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
            if (time != null) setState(() => _startTime = time);
          },
        ),
      ],
    );
  }

  Widget _buildStepLocation() {
    return _buildStepWrapper(
      title: 'Location',
      subtitle: 'Where is the event hosted?',
      children: [
        _buildTextField('Venue Name', _venueNameController),
        _buildTextField('City', _cityController),
        _buildTextField('Address', _addressController, maxLines: 2),
      ],
    );
  }

  Widget _buildStepMedia() {
    return _buildStepWrapper(
      title: 'Media Upload',
      subtitle: 'Visuals to attract your audience',
      children: [
        _buildTextField('Banner Image URL (Required)', _bannerUrlController),
        if (_bannerUrlController.text.isNotEmpty)
          Container(
            height: 120,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(image: NetworkImage(_bannerUrlController.text), fit: BoxFit.cover),
            ),
          ),
        _buildTextField('Add Gallery Image URL', _galleryUrlController),
        ElevatedButton.icon(
          onPressed: () {
            if (_galleryUrlController.text.isNotEmpty) {
              setState(() {
                _galleryUrls.add(_galleryUrlController.text);
                _galleryUrlController.clear();
              });
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add to Gallery'),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _galleryUrls.map((url) => Chip(
            label: const Text('Image Added', style: TextStyle(fontSize: 10)),
            onDeleted: () => setState(() => _galleryUrls.remove(url)),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildStepSpeakers() {
    return _buildStepWrapper(
      title: 'Speakers / Performers',
      subtitle: 'Who is performing or speaking?',
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: GlassStyles.glassDecoration(opacity: 0.05, borderRadius: 16),
          child: Column(
            children: [
              _buildTextField('Speaker Name', _speakerNameController),
              _buildTextField('Role (e.g. Comedian, DJ)', _speakerRoleController),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_speakerNameController.text.isNotEmpty) {
                      setState(() {
                        _speakers.add({'name': _speakerNameController.text, 'role': _speakerRoleController.text});
                        _speakerNameController.clear();
                        _speakerRoleController.clear();
                      });
                    }
                  },
                  child: const Text('Add Speaker'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ..._speakers.map((s) => ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(s['name']!),
          subtitle: Text(s['role']!),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.statusError),
            onPressed: () => setState(() => _speakers.remove(s)),
          ),
        )),
      ],
    );
  }

  Widget _buildStepTickets() {
    return _buildStepWrapper(
      title: 'Ticket System',
      subtitle: 'Define pricing and seating capacity',
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: GlassStyles.glassDecoration(opacity: 0.05, borderRadius: 16),
          child: Column(
            children: [
              _buildTextField('Tier Name (e.g. VIP, Standard)', _ticketNameController),
              Row(
                children: [
                  Expanded(child: _buildTextField('Price (₹)', _ticketPriceController)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('Total Seats', _ticketSeatsController)),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_ticketNameController.text.isNotEmpty && _ticketPriceController.text.isNotEmpty) {
                      setState(() {
                        _tickets.add(TicketTier(
                          name: _ticketNameController.text,
                          price: double.tryParse(_ticketPriceController.text) ?? 0,
                          totalSeats: int.tryParse(_ticketSeatsController.text) ?? 100,
                        ));
                        _ticketNameController.clear();
                        _ticketPriceController.clear();
                        _ticketSeatsController.clear();
                      });
                    }
                  },
                  child: const Text('Add Ticket Tier'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ..._tickets.map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.glassBorder)),
            tileColor: AppColors.backgroundCard,
            title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('₹${t.price} • ${t.totalSeats} seats'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.statusError),
              onPressed: () => setState(() => _tickets.remove(t)),
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildStepSettings() {
    return _buildStepWrapper(
      title: 'Event Settings',
      subtitle: 'Final configurations before publishing',
      children: [
        SwitchListTile(
          title: const Text('Is Featured/Trending'),
          subtitle: const Text('Show on top of discovery feed'),
          value: _isFeatured,
          activeThumbColor: AppColors.primaryCyan,
          onChanged: (v) => setState(() => _isFeatured = v),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('Allow Sponsorship'),
          subtitle: const Text('Let brands bid to sponsor this event'),
          value: _allowSponsorship,
          activeThumbColor: AppColors.sponsorGold,
          onChanged: (v) => setState(() => _allowSponsorship = v),
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            OutlinedButton(
              onPressed: _prevStep,
              child: const Text('Back'),
            )
          else
            const SizedBox(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _currentStep == _totalSteps - 1 ? AppColors.statusSuccess : AppColors.primaryCyan,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: _nextStep,
            child: Text(_currentStep == _totalSteps - 1 ? 'Publish Event' : 'Next Step'),
          ),
        ],
      ),
    );
  }
}
