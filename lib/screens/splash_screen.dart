import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/app_theme.dart';
import '../models/task_model.dart';
import '../models/history_entry.dart';
import '../services/history_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Run heavy initializations in parallel
      await Future.wait([
        _initHive(),
        Future.delayed(const Duration(milliseconds: 2500)), // Ensure minimum splash time for "WOW" effect
      ]);
    } catch (e) {
      debugPrint('Initialization error: $e');
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  Future<void> _initHive() async {
    await Hive.initFlutter();
    
    // Check if adapters are already registered to prevent errors on hot restart
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(PlanResultAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HistoryEntryAdapter());
    
    await HistoryService.openBox();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Stack(
        children: [
          // Ambient background (Static version for splash)
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  Color(0x22F4C842), // Subtle gold glow
                  Colors.transparent,
                ],
              ),
            ),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo or Icon
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        blurRadius: 40,
                        spreadRadius: 10,
                      )
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo.png',
                    width: 64,
                    height: 64,
                    fit: BoxFit.contain,
                  ),
                ).animate()
                  .scale(duration: 1200.ms, curve: Curves.elasticOut)
                  .shimmer(delay: 1500.ms, duration: 2000.ms, color: Colors.white),
                
                const SizedBox(height: 32),
                
                Text(
                  'MINDFLOW AI',
                  style: AppTheme.headerStyle.copyWith(
                    letterSpacing: 8,
                    fontSize: 24,
                    color: AppTheme.primary,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                
                const SizedBox(height: 8),
                
                Text(
                  'COSMIC JOURNAL',
                  style: AppTheme.bodyStyle.copyWith(
                    letterSpacing: 4,
                    fontSize: 12,
                    color: AppTheme.secondary.withValues(alpha: 0.6),
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ],
            ),
          ),
          
          // Bottom loading indicator
          Positioned(
            bottom: 64,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 40,
                height: 2,
                child: LinearProgressIndicator(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                ),
              ),
            ).animate().fadeIn(delay: 1200.ms),
          ),
        ],
      ),
    );
  }
}
