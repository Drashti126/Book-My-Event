import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';

class GateScannerSetupScreen extends StatefulWidget {
  const GateScannerSetupScreen({super.key});

  @override
  State<GateScannerSetupScreen> createState() => _GateScannerSetupScreenState();
}

class _GateScannerSetupScreenState extends State<GateScannerSetupScreen> {
  String _selectedEvent = 'Tech Conference 2026';
  String _selectedGate = 'Gate A (VIP)';
  
  final TextEditingController _manualEntryController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDeep,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDeep,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Gate / Scanner Setup',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event & Gate Selection
            _buildSectionTitle('Active Event & Gate'),
            const SizedBox(height: 12),
            _buildDropdownContainer(
              icon: Icons.event_note_rounded,
              value: _selectedEvent,
              items: ['Tech Conference 2026', 'Music Fest 2026', 'Standup Comedy Show'],
              onChanged: (val) => setState(() => _selectedEvent = val!),
            ),
            const SizedBox(height: 12),
            _buildDropdownContainer(
              icon: Icons.meeting_room_rounded,
              value: _selectedGate,
              items: ['Gate A (VIP)', 'Gate B (General)', 'Gate C (Backstage)'],
              onChanged: (val) => setState(() => _selectedGate = val!),
            ),
            
            const SizedBox(height: 32),
            
            // Live Entry Stats
            _buildSectionTitle('Live Entry Stats'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Sold', '500', AppColors.primaryCyan)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Entered', '150', AppColors.statusSuccess)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Pending', '350', AppColors.sponsorGold)),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Scanner Action
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryCyan.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryCyan.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.qr_code_scanner_rounded, size: 48, color: AppColors.primaryCyan),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ready to Scan',
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Point camera at the M-Ticket QR code',
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera opening...')));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryCyan,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Open Camera',
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Manual Entry
            _buildSectionTitle('Manual Entry'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _manualEntryController,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter Booking ID or Phone...',
                        hintStyle: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 14),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (_manualEntryController.text.isNotEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checking ticket...')));
                        _manualEntryController.clear();
                      }
                    },
                    child: Text('Verify', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.primaryCyan)),
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Staff Access
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Staff / Volunteers'),
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PIN...')));
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Staff'),
                )
              ],
            ),
            const SizedBox(height: 8),
            _buildStaffTile('Rahul Sharma', 'Gate A', 'Active'),
            _buildStaffTile('Priya Patel', 'Gate B', 'Offline'),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildDropdownContainer({required IconData icon, required String value, required List<String> items, required Function(String?) onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryCyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
                items: items.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffTile(String name, String role, String status) {
    final isActive = status == 'Active';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryCyan.withValues(alpha: 0.1),
            child: Text(name[0], style: GoogleFonts.outfit(color: AppColors.primaryCyan, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(role, style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? AppColors.statusSuccess.withValues(alpha: 0.1) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isActive ? AppColors.statusSuccess : Colors.grey.shade600,
              ),
            ),
          )
        ],
      ),
    );
  }
}
