import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/history_entry.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';
import '../services/history_service.dart';
import 'journal_card.dart';

/// Swipeable history card in timeline layout.
class HistoryCard extends StatefulWidget {
  final HistoryEntry entry;
  final VoidCallback onDeleted;
  final VoidCallback onTap;

  const HistoryCard({
    super.key,
    required this.entry,
    required this.onDeleted,
    required this.onTap,
  });

  @override
  State<HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<HistoryCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swipeCtrl;
  double _dragX = 0;
  bool _confirming = false;

  PlanResult get _plan =>
      PlanResult.fromJsonString(widget.entry.planResultJson);

  ToneMode get _tone => ToneMode.values.firstWhere(
        (t) => t.name == widget.entry.tone,
        orElse: () => ToneMode.supportive,
      );

  Color get _accentColor => widget.entry.stormMode
      ? AppTheme.stormCrimson
      : AppTheme.accentForTone(_tone);

  @override
  void initState() {
    super.initState();
    _swipeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _swipeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleDelete() async {
    HapticFeedback.heavyImpact();
    await HistoryService.deleteEntry(widget.entry.id);
    widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final date = widget.entry.timestamp;
    final dateStr =
        '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final plan = _plan;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (d) {
        setState(() => _dragX = (_dragX + d.delta.dx).clamp(-80.0, 0.0));
      },
      onHorizontalDragEnd: (d) {
        if (_dragX < -50) {
          setState(() => _confirming = true);
        } else {
          setState(() {
            _dragX = 0;
            _confirming = false;
          });
        }
      },
      child: Stack(
        children: [
          // Delete background
          if (_confirming)
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.only(left: 60),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      const Color(0xFFEF4444).withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: _handleDelete,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_outline,
                                color: Colors.white, size: 22),
                            SizedBox(height: 2),
                            Text('Delete',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 150.ms),
            ),

          // Card content
          Transform.translate(
            offset: Offset(_dragX, 0),
            child: JournalCard(
              onTap: () {
                debugPrint(
                    'HistoryCard: Tap detected via JournalCard ${widget.entry.id}');
                if (_confirming) {
                  setState(() {
                    _dragX = 0;
                    _confirming = false;
                  });
                } else {
                  widget.onTap();
                }
              },
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline dot
                  Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _accentColor,
                          boxShadow: [
                            BoxShadow(
                              color: _accentColor.withValues(alpha: 0.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1.5,
                        height: 60,
                        color: AppTheme.primary.withValues(alpha: 0.2),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              _tone.emoji,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _tone.label,
                              style: TextStyle(
                                color: _accentColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (widget.entry.stormMode) ...[
                              const SizedBox(width: 8),
                              _buildBadge("⚡ STORM", AppTheme.stormCrimson),
                            ],
                            const Spacer(),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                color: AppTheme.textDim,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // First 2 tasks
                        ...plan.tasks.take(2).map((t) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin:
                                        const EdgeInsets.only(right: 8, top: 1),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.priorityColor(t.priority),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      t.title,
                                      style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )),

                        // Insight snippet
                        if (plan.insight.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            plan.insight,
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const Icon(Icons.chevron_right,
                      color: AppTheme.textDim, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}
