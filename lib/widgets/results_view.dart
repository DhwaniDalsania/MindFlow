import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';
import '../services/parallax_provider.dart';
import 'journal_card.dart';
import 'task_tile.dart';
import 'constellation_map.dart';

class ResultsView extends StatefulWidget {
  final PlanResult result;
  final ToneMode tone;
  final VoidCallback? onShare;
  final ParallaxProvider? parallax;

  const ResultsView({
    super.key,
    required this.result,
    required this.tone,
    this.onShare,
    this.parallax,
  });

  @override
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView> with SingleTickerProviderStateMixin {
  late List<bool> _completed;
  late final AnimationController _auroraCtrl;

  @override
  void initState() {
    super.initState();
    _completed = List.filled(widget.result.tasks.length, false);
    _auroraCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _auroraCtrl.dispose();
    super.dispose();
  }

  void _toggleTask(int index) {
    setState(() {
      _completed[index] = !_completed[index];
    });

    final allDone = _completed.every((c) => c);
    if (allDone && !_auroraCtrl.isAnimating) {
      _auroraCtrl.repeat(reverse: true);
    } else if (!allDone) {
      _auroraCtrl.stop();
      _auroraCtrl.reset();
    }
  }

  int get _completedCount => _completed.where((c) => c).length;

  @override
  Widget build(BuildContext context) {
    final allDone = _completedCount == widget.result.tasks.length;
    final tilt = widget.parallax?.tilt ?? Offset.zero;

    return Stack(
      children: [
        // Aurora Borealis Effect
        if (allDone)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _auroraCtrl,
              builder: (context, _) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.transparent,
                        AppTheme.primary.withValues(alpha: 0.05 + _auroraCtrl.value * 0.1),
                        AppTheme.highlight.withValues(alpha: 0.05 + _auroraCtrl.value * 0.1),
                        Colors.transparent,
                      ],
                      stops: [0.0, _auroraCtrl.value * 0.5, 0.5 + _auroraCtrl.value * 0.5, 1.0],
                    ),
                  ),
                );
              },
            ),
          ).animate().fadeIn(),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SectionLabel(label: 'Your Constellation'),
                _MoonPhaseProgress(
                  completed: _completedCount,
                  total: widget.result.tasks.length,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ConstellationMap(
              tasks: widget.result.tasks,
              completedTasks: _completed,
              height: 160,
              tilt: tilt,
              scrollOffset: widget.parallax?.scrollOffset ?? 0,
            ).animate().fadeIn().slideY(begin: 0.1),
            const SizedBox(height: 24),

            // Task list with 3D entry
            ...List.generate(widget.result.tasks.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskTile(
                  task: widget.result.tasks[i],
                  index: i,
                  isCompleted: _completed[i],
                  onToggle: () => _toggleTask(i),
                ),
              ).animate(delay: (100 * i).ms)
                .fadeIn()
                .custom(
                  builder: (context, value, child) {
                    // rotateX from 15° -> 0°
                    final angle = (1 - value) * (15 * 3.14159 / 180);
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateX(angle),
                      alignment: Alignment.topCenter,
                      child: child,
                    );
                  }
                );
            }),

            const SizedBox(height: 24),

            _SectionLabel(label: 'Action Plan'),
            const SizedBox(height: 12),
            
            // Forced Perspective: slightly smaller
            Transform.scale(
              scale: 0.98,
              child: JournalCard(
                padding: const EdgeInsets.all(20),
                tilt: tilt,
                child: Column(
                  children: widget.result.plan.asMap().entries.map(
                    (e) => _PlanStep(
                      index: e.key + 1,
                      text: e.value,
                      isLast: e.key == widget.result.plan.length - 1,
                    ),
                  ).toList(),
                ),
              ),
            ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),

            const SizedBox(height: 32),

            JournalCard(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              tilt: tilt,
              child: Stack(
                children: [
                  Positioned(
                    top: -16,
                    left: -8,
                    child: Text(
                      '"',
                      style: AppTheme.headerStyle.copyWith(
                        fontSize: 80,
                        color: AppTheme.primary.withValues(alpha: 0.15),
                        height: 1,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        widget.result.insight,
                        textAlign: TextAlign.center,
                        style: AppTheme.headerStyle.copyWith(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 40,
                        height: 1,
                        color: AppTheme.primary.withValues(alpha: 0.4),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2),

            const SizedBox(height: 32),

            if (widget.onShare != null) _buildShareButton(),

            const SizedBox(height: 30),
          ],
        ),
      ],
    );
  }

  Widget _buildShareButton() {
    return GestureDetector(
      onTap: widget.onShare,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
          color: AppTheme.cardBg,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.asset(
                'assets/logo.png',
                width: 18,
                height: 18,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Share Constellation',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 600.ms).fadeIn().slideY(begin: 0.2);
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.secondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 1,
          width: 24,
          color: AppTheme.primary.withValues(alpha: 0.5),
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.1);
  }
}

class _MoonPhaseProgress extends StatelessWidget {
  final int completed;
  final int total;
  const _MoonPhaseProgress({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final phases = ['🌑', '🌒', '🌓', '🌔', '🌕'];
    int phaseIndex = 0;
    if (total > 0) {
      final progress = completed / total;
      phaseIndex = (progress * 4).round().clamp(0, 4);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$completed/$total',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          phases[phaseIndex],
          style: const TextStyle(fontSize: 18),
        ),
      ],
    ).animate().fadeIn();
  }
}

class _PlanStep extends StatelessWidget {
  final int index;
  final String text;
  final bool isLast;

  const _PlanStep({
    required this.index,
    required this.text,
    required this.isLast,
  });

  String _toRoman(int number) {
    if (number < 1 || number > 3999) return number.toString();
    const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];
    if (number <= 10) return roman[number - 1];
    return number.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 32,
          child: Column(
            children: [
              Text(
                _toRoman(index),
                style: AppTheme.headerStyle.copyWith(
                  color: AppTheme.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!isLast)
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.only(top: 8),
                  color: AppTheme.primary.withValues(alpha: 0.3),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              text,
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.textPrimary,
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
