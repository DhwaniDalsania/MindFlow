import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/history_entry.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';
import '../services/history_service.dart';
import '../widgets/animated_background.dart';

import '../widgets/history_card.dart';
import '../widgets/results_view.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  void _loadEntries() {
    setState(() => _entries = HistoryService.getAllEntries());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: _entries.isEmpty ? _buildEmptyState() : _buildTimeline(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primary],
                  ),
                ),
                child: const Icon(Icons.history, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'History',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              if (_entries.isNotEmpty)
                GestureDetector(
                  onTap: () async {
                    debugPrint('HistoryScreen: Clearing all history');
                    await HistoryService.clearAll();
                    _loadEntries();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                      color: AppTheme.cardBg,
                    ),
                    child: const Text(
                      'Clear all',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_entries.length} saved plan${_entries.length != 1 ? 's' : ''}',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _buildTimeline() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: _entries.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: HistoryCard(
          entry: _entries[i],
          onDeleted: _loadEntries,
          onTap: () => _openDetail(_entries[i]),
        ).animate(delay: Duration(milliseconds: 60 * i)).fadeIn().slideX(
              begin: 0.1,
            ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated ghost illustration
          const Text(
            '👻',
            style: TextStyle(fontSize: 72),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .slideY(begin: -0.05, end: 0.05, duration: 1800.ms)
              .then()
              .slideY(begin: 0.05, end: -0.05, duration: 1800.ms),
          const SizedBox(height: 20),
          const Text(
            'No memories yet...',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your saved plans will appear here',
            style: TextStyle(color: AppTheme.textDim, fontSize: 13),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  void _openDetail(HistoryEntry entry) {
    debugPrint('HistoryScreen: Attempting to open detail for ${entry.id}');
    try {
      final plan = PlanResult.fromJsonString(entry.planResultJson);
      final tone = ToneMode.values.firstWhere(
        (t) => t.name == entry.tone,
        orElse: () => ToneMode.supportive,
      );

      debugPrint('HistoryScreen: Plan decoded successfully, showing bottom sheet');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.bgDark,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.all(20),
                  children: [
                    ResultsView(result: plan, tone: tone),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    } catch (e) {
      debugPrint('HistoryScreen: Error decoding plan: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: Could not open this plan. $e')),
        );
      }
    }
  }
}
