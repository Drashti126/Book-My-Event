import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/hive_helper.dart';
import 'core/database/mock_database_seeder.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/glass_styles.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

import 'core/widgets/device_simulator_wrapper.dart';
import 'features/event_discovery/presentation/screens/main_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize NoSQL Storage Box Engine (Hive)
  await HiveHelper.init();
  
  // Seed Events Catalog Database with relative mock records
  await MockDatabaseSeeder.seedEventsIfNecessary();
  // Enforce dark status bar icons on light background
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
    statusBarColor: Colors.transparent, // iOS and Android transparent status bar
    statusBarIconBrightness: Brightness.dark, // Android dark icons
    statusBarBrightness: Brightness.light, // iOS dark icons (Light background)
  ));

  runApp(
    const ProviderScope(
      child: BookMyEventApp(),
    ),
  );
}

class BookMyEventApp extends StatelessWidget {
  const BookMyEventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookMyEvent Premium',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DeviceSimulatorWrapper(
        child: MainAppShell(),
      ),
    );
  }
}

class MainAppShell extends ConsumerWidget {
  const MainAppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.currentUser == null) {
      return const SplashAuthScreen();
    }

    return const MainShellScreen();
  }
}

// ==================== SPLASH & BIOMETRIC AUTH SCREEN ====================
class SplashAuthScreen extends StatefulWidget {
  const SplashAuthScreen({super.key});

  @override
  State<SplashAuthScreen> createState() => _SplashAuthScreenState();
}

class _SplashAuthScreenState extends State<SplashAuthScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _showAuthCard = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Ambient Glow shapes
          Positioned(
            top: -150,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryCyan.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.electricPurple.withValues(alpha: 0.08),
              ),
            ),
          ),

          // Main Interactive Layout
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),

                          // Branding Pulsing Logo
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + (_pulseController.value * 0.05),
                                child: child,
                              );
                            },
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryCyan.withValues(alpha: 0.3),
                                    blurRadius: 30,
                                    spreadRadius: 2,
                                  )
                                ],
                              ),
                              child: const Icon(
                                Icons.airplane_ticket_rounded,
                                color: Colors.white,
                                size: 50,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'BookMyEvent',
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                          const SizedBox(height: 8),


                          const SizedBox(height: 60),

                          if (!_showAuthCard) ...[
                            // Call-to-action button to slide in auth card
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showAuthCard = true;
                                });
                              },
                              child: Container(
                                width: double.infinity,
                                height: 60,
                                alignment: Alignment.center,
                                decoration: GlassStyles.glassDecoration(
                                  opacity: 0.1,
                                  borderOpacity: 0.2,
                                ),
                                child: Text(
                                  'Enter Ecosystem',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.primaryCyan,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ] else ...[
                            // Auth card selector sheet
                            const LoginAuthSheet(),
                          ],

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

// Traditional Login custom widget
class LoginAuthSheet extends ConsumerStatefulWidget {
  const LoginAuthSheet({super.key});

  @override
  ConsumerState<LoginAuthSheet> createState() => _LoginAuthSheetState();
}

class _LoginAuthSheetState extends ConsumerState<LoginAuthSheet> {
  String _selectedRole = 'User';
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: GlassStyles.glassDecoration(
        opacity: 0.1,
        borderOpacity: 0.2,
        borderRadius: 24,
      ).copyWith(
        color: AppColors.backgroundDeep,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Account Login',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            if (authState.error != null) ...[
              const SizedBox(height: 8),
              Text(authState.error!, style: const TextStyle(color: AppColors.statusError)),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildRoleChip('USER', Icons.person_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildRoleChip('ADMIN', Icons.shield_rounded)),
              ],
            ),
            const SizedBox(height: 24),
            
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email Address',
                hintText: 'Enter your email',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            
            if (authState.isLoading)
              const Center(child: CircularProgressIndicator(color: AppColors.primaryCyan))
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: AppColors.primaryCyan),
                        ),
                        onPressed: () async {
                          final email = _emailController.text.trim();
                          final password = _passwordController.text.trim();
                          if (email.isEmpty || password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter email and password')));
                            return;
                          }
                          // Register new user
                          final success = await ref.read(authProvider.notifier).register("New User", email, password);
                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Registered Successfully! Please Login now.'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            // Clear password field for login
                            _passwordController.clear();
                          }
                        },
                        child: const Text('Register', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryCyan)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryCyan,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final email = _emailController.text.trim();
                          final password = _passwordController.text.trim();
                          if (email.isEmpty || password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter email and password')));
                            return;
                          }
                          // Login existing user
                          ref.read(authProvider.notifier).login(email, password);
                        },
                        child: const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleChip(String role, IconData icon) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryCyan : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryCyan : AppColors.glassBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              role,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
