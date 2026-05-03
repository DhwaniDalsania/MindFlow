import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';
import '../services/share_service.dart';
import '../widgets/share_card.dart';

/// Bottom sheet for previewing and sharing the plan card.
class SharePreviewScreen extends StatefulWidget {
  final PlanResult result;
  final ToneMode tone;

  const SharePreviewScreen({
    super.key,
    required this.result,
    required this.tone,
  });

  static Future<void> show(
    BuildContext context, {
    required PlanResult result,
    required ToneMode tone,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SharePreviewScreen(result: result, tone: tone),
    );
  }

  @override
  State<SharePreviewScreen> createState() => _SharePreviewScreenState();
}

class _SharePreviewScreenState extends State<SharePreviewScreen> {
  final _cardKey = GlobalKey();
  bool _isSaving = false;
  bool _isSharing = false;

  Future<void> _saveToGallery() async {
    setState(() => _isSaving = true);
    // Permission handled in ShareService
    final success = await ShareService.saveToGallery(_cardKey);
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ Saved to gallery!'),
            backgroundColor: AppTheme.secondary.withValues(alpha: 0.9),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _shareCard() async {
    setState(() => _isSharing = true);
    await ShareService.shareCard(_cardKey);
    if (mounted) setState(() => _isSharing = false);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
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
            const SizedBox(height: 16),

            // Title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'Share your plan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Spacer(),
                  Text('✨', style: TextStyle(fontSize: 20)),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.1),

            const SizedBox(height: 16),

            // Preview card (scrollable)
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Wrap card in RepaintBoundary for screenshot
                  RepaintBoundary(
                    key: _cardKey,
                    child: ShareCard(
                      result: widget.result,
                      tone: widget.tone,
                    ),
                  ).animate().fadeIn().scale(
                        begin: const Offset(0.95, 0.95),
                        curve: Curves.easeOutCubic,
                        duration: 400.ms,
                      ),

                  const SizedBox(height: 24),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          label: _isSaving ? 'Saving...' : 'Save to Gallery',
                          icon: Icons.download_rounded,
                          onTap: _isSaving ? null : _saveToGallery,
                          color: AppTheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          label: _isSharing ? 'Sharing...' : 'Share to Apps',
                          icon: Icons.ios_share,
                          onTap: _isSharing ? null : _shareCard,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: onTap != null
              ? color.withValues(alpha: 0.18)
              : AppTheme.cardBg,
          border: Border.all(
            color: onTap != null ? color.withValues(alpha: 0.5) : AppTheme.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: onTap != null ? color : AppTheme.textDim, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: onTap != null ? color : AppTheme.textDim,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
