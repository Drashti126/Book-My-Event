import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class DeviceSimulatorWrapper extends StatefulWidget {
  final Widget child;

  const DeviceSimulatorWrapper({
    super.key,
    required this.child,
  });

  @override
  State<DeviceSimulatorWrapper> createState() => _DeviceSimulatorWrapperState();
}

class _DeviceSimulatorWrapperState extends State<DeviceSimulatorWrapper> {
  late Timer _timeTimer;
  String _currentTime = "";

  @override
  void initState() {
    super.initState();
    _updateClock();
    // Refresh time every 10 seconds
    _timeTimer = Timer.periodic(const Duration(seconds: 10), (_) => _updateClock());
  }

  @override
  void dispose() {
    _timeTimer.cancel();
    super.dispose();
  }

  void _updateClock() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    if (mounted) {
      setState(() {
        _currentTime = "$hour:$minute";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Trigger simulator frame only when running on wider screens (Desktop / Web / Tablet)
    if (screenWidth > 500) {
      return Scaffold(
        backgroundColor: const Color(0xFF070B11),
        body: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(48),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryCyan.withValues(alpha: 0.15),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.8),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(44),
              child: Container(
                width: 395,
                height: 844,
                decoration: BoxDecoration(
                  color: AppColors.backgroundDeep,
                  border: Border.all(
                    color: const Color(0xFF2E3B52),
                    width: 8,
                  ),
                  borderRadius: BorderRadius.circular(44),
                ),
                child: Stack(
                  children: [
                    // The actual application viewport
                    Positioned.fill(
                      child: widget.child,
                    ),

                    // Top iOS simulated status bar
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 48,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black38,
                              Colors.transparent,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Clock Text
                            Text(
                              _currentTime,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            // Status bar icons (Wifi, cellular, battery)
                            Row(
                              children: [
                                const Icon(
                                  Icons.signal_cellular_4_bar_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.wifi,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  width: 22,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.white70,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  padding: const EdgeInsets.all(1),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(1),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Top Simulated Dynamic Island / Notch
                    Positioned(
                      top: 10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 110,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black45,
                                blurRadius: 4,
                                spreadRadius: 0.5,
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Small camera sensor lens reflections
                              Container(
                                margin: const EdgeInsets.only(right: 14),
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Color(0xFF0F1E36),
                                      Color(0xFF00030A),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Bottom iOS Home Indicator swipe line
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 130,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Default return for native mobile sizes: Clean fullscreen app representation
    return widget.child;
  }
}
