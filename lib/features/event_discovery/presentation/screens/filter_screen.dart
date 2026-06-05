import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String _activeTab = 'Categories';
  final List<String> _tabs = [
    'Categories',
    'Date',
    'Languages',
    'More Filters',
    'Price',
    'Venue'
  ];

  final Map<String, List<Map<String, dynamic>>> _filterOptions = {
    'Categories': [
      {'name': 'Comedy Shows (23)', 'selected': false},
      {'name': 'Music Shows (16)', 'selected': false},
      {'name': 'Performances (10)', 'selected': false},
      {'name': 'Kids (6)', 'selected': false},
      {'name': 'Workshops (5)', 'selected': false},
      {'name': 'Spirituality (1)', 'selected': false},
    ],
    'Date': [
      {'name': 'Today', 'selected': false},
      {'name': 'Tomorrow', 'selected': false},
      {'name': 'This Weekend', 'selected': false},
    ],
    'Languages': [
      {'name': 'English', 'selected': false},
      {'name': 'Hindi', 'selected': false},
      {'name': 'Gujarati', 'selected': false},
    ],
    'More Filters': [
      {'name': 'Outdoor Events', 'selected': false},
      {'name': 'Fast Filling', 'selected': false},
    ],
    'Price': [
      {'name': 'Free', 'selected': false},
      {'name': '0 - 500', 'selected': false},
      {'name': '501 - 2000', 'selected': false},
      {'name': '2001 & Above', 'selected': false},
    ],
    'Venue': [
      {'name': 'Auditoriums', 'selected': false},
      {'name': 'Clubs', 'selected': false},
      {'name': 'Open Grounds', 'selected': false},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // As per the light theme request image
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Filter',
          style: GoogleFonts.inter(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LEFT PANE (Tabs)
                Container(
                  width: 130,
                  color: const Color(0xFFEBEBEB),
                  child: ListView.builder(
                    itemCount: _tabs.length,
                    itemBuilder: (context, index) {
                      final tab = _tabs[index];
                      final isActive = _activeTab == tab;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _activeTab = tab;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                          decoration: BoxDecoration(
                            color: isActive ? Colors.white : Colors.transparent,
                            border: Border(
                              bottom: const BorderSide(color: Colors.black12, width: 0.5),
                              left: isActive ? const BorderSide(color: AppColors.statusError, width: 3) : BorderSide.none,
                            ),
                          ),
                          child: Text(
                            tab,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                              color: isActive ? Colors.black87 : Colors.black54,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                // RIGHT PANE (Checkboxes)
                Expanded(
                  child: Container(
                    color: Colors.white,
                    child: ListView.builder(
                      itemCount: _filterOptions[_activeTab]?.length ?? 0,
                      itemBuilder: (context, index) {
                        final option = _filterOptions[_activeTab]![index];
                        return InkWell(
                          onTap: () {
                            setState(() {
                              option['selected'] = !option['selected'];
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  option['name'],
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: option['selected'] ? AppColors.statusError : Colors.transparent,
                                    border: Border.all(
                                      color: option['selected'] ? AppColors.statusError : Colors.black54,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: option['selected']
                                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // BOTTOM ACTION BAR
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black12, width: 1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                )
              ]
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // Logic to clear filters or just close
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.statusError),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: AppColors.statusError,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Apply filters and pop
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Apply All',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
