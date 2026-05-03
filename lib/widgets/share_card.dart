import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';

/// Exportable plan card with Cosmic Journal theme.
/// Designed for screenshot capture.
class ShareCard extends StatelessWidget {
  final PlanResult result;
  final ToneMode tone;

  const ShareCard({
    super.key,
    required this.result,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.bgDark,
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Paper texture noise
            Positioned.fill(child: CustomPaint(painter: _PaperTexturePainter())),

            // Top gold line
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 1.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppTheme.primary.withValues(alpha: 0.6),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Card content
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 28),
                  _buildTasksSection(),
                  const SizedBox(height: 24),
                  _buildPlanSection(),
                  const SizedBox(height: 24),
                  _buildInsightSection(),
                  const SizedBox(height: 20),
                  _buildFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.5)),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/logo.png',
              width: 18,
              height: 18,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MindFlow',
              style: AppTheme.headerStyle.copyWith(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              'your thoughts, illuminated',
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.textMuted,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONSTELLATION',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.secondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        ...result.tasks.take(4).map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(Icons.star, color: AppTheme.priorityColor(task.priority), size: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      task.title,
                      style: AppTheme.bodyStyle.copyWith(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  String _toRoman(int number) {
    if (number < 1 || number > 3999) return number.toString();
    const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];
    if (number <= 10) return roman[number - 1];
    return number.toString();
  }

  Widget _buildPlanSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ACTION PLAN',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        ...result.plan.take(4).toList().asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      _toRoman(e.key + 1),
                      style: AppTheme.headerStyle.copyWith(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      e.value,
                      style: AppTheme.bodyStyle.copyWith(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildInsightSection() {
    return Stack(
      children: [
        Positioned(
          top: -8,
          left: -4,
          child: Text(
            '"',
            style: AppTheme.headerStyle.copyWith(
              color: AppTheme.primary.withValues(alpha: 0.15),
              fontSize: 50,
              height: 1,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12, left: 16),
          child: Text(
            result.insight,
            style: AppTheme.headerStyle.copyWith(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${tone.emoji} ${tone.label} Mode',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.textMuted,
            fontSize: 10,
          ),
        ),
        Text(
          'mindflow.ai ✨',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.textMuted,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _PaperTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // We just want a small consistent pattern
    final paint = Paint()
      ..color = AppTheme.secondary.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    
    // Simplistic noise to avoid heavy computation during screenshot
    const spacing = 4.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        if ((x + y) % 3 == 0) {
          canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
