import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';

class ToneSelector extends StatelessWidget {
  final ToneMode selected;
  final ValueChanged<ToneMode> onChanged;
  final ToneMode? autoSelectedTone;
  final bool isStormMode;

  const ToneSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.autoSelectedTone,
    this.isStormMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final modes = ToneMode.values.where((m) {
      if (isStormMode) return m == ToneMode.storm;
      return m != ToneMode.storm;
    }).toList();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: modes.map((mode) {
        final isSelected = mode == selected;
        final isAutoSelected = mode == autoSelectedTone;
        return _ToneSymbol(
          mode: mode,
          isSelected: isSelected,
          isAutoSelected: isAutoSelected,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(mode);
          },
        );
      }).toList(),
    );
  }
}

class _ToneSymbol extends StatefulWidget {
  final ToneMode mode;
  final bool isSelected;
  final bool isAutoSelected;
  final VoidCallback onTap;

  const _ToneSymbol({
    required this.mode,
    required this.isSelected,
    required this.isAutoSelected,
    required this.onTap,
  });

  @override
  State<_ToneSymbol> createState() => _ToneSymbolState();
}

class _ToneSymbolState extends State<_ToneSymbol>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _color => widget.isSelected ? AppTheme.primary : AppTheme.textMuted;

  @override
  Widget build(BuildContext context) {
    Widget symbol = GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: widget.isSelected 
                ? AppTheme.primary.withValues(alpha: 0.1) 
                : Colors.transparent,
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.15),
                      blurRadius: 15,
                    )
                  ]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.mode.emoji,
                style: TextStyle(
                  fontSize: 24,
                  shadows: widget.isSelected 
                    ? [Shadow(color: AppTheme.primary.withValues(alpha: 0.6), blurRadius: 10)] 
                    : [],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.mode.label,
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 11,
                  fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: _color,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.isAutoSelected) {
      symbol = symbol
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(
            begin: 1.0,
            end: 1.08,
            duration: 800.ms,
            curve: Curves.easeInOut,
          )
          .shimmer(
            duration: 1500.ms,
            color: AppTheme.primary.withValues(alpha: 0.5),
          );
    }

    return symbol;
  }
}
