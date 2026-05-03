import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/app_theme.dart';

class StormBanner extends StatelessWidget {
  const StormBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      width: double.infinity,
      color: AppTheme.stormCrimson.withValues(alpha: 0.8),
      child: Stack(
        children: [
          _buildMarquee(),
          Positioned(
            left: 10,
            top: 6,
            child: const Icon(Icons.bolt, size: 18, color: AppTheme.stormElectric)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 400.ms),
          ),
        ],
      ),
    ).animate().slideY(begin: -1, end: 0, duration: 400.ms);
  }

  Widget _buildMarquee() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '⚡ NEURAL STORM ACTIVE — SHAKE TO CALM ⚡',
              style: AppTheme.bodyStyle.copyWith(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
          ),
        );
      },
    ).animate(onPlay: (c) => c.repeat())
     .custom(
       duration: 10.seconds,
       builder: (context, value, child) {
         return Transform.translate(
           offset: Offset(-value * 400, 0),
           child: child,
         );
       },
     );
  }
}
