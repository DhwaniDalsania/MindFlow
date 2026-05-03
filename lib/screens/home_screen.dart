import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';
import '../services/ai_service.dart';
import '../services/history_service.dart';
import '../services/parallax_provider.dart';
import '../widgets/animated_background.dart';
import '../widgets/journal_card.dart';
import '../widgets/tone_selector.dart';
import '../widgets/results_view.dart';
import '../widgets/neural_loader.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/mood_scanner.dart';
import '../widgets/mood_orb.dart';
import 'history_screen.dart';
import 'share_preview_screen.dart';
import '../services/storm_service.dart';
import '../widgets/storm_background.dart';
import '../widgets/storm_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  final _parallaxProvider = ParallaxProvider();

  // IMMUTABLE except: manual chip tap OR predict button tap. NOTHING ELSE.
  ToneMode _tone = ToneMode.supportive;
  ToneMode? _autoDetectedTone;
  bool _isLoading = false;
  bool _isDetectingMood = false;
  PlanResult? _result;
  String? _error;
  String? _detectedMood;
  int _navIndex = 0;

  bool _isStormActive = false;
  bool _isFlashActive = false;

  late final AnimationController _headerAnim;
  late final Animation<double> _headerFade;
  late final AnimationController _shimmerCtrl;
  late final AnimationController _stormShakeCtrl;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _headerFade = CurvedAnimation(parent: _headerAnim, curve: Curves.easeOut);

    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _stormShakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 125),
    );

    // Init Storm Service
    StormService().init();
    StormService().stormStream.listen((active) {
      if (active) {
        _activateStorm();
      } else {
        _deactivateStorm();
      }
    });
  }

  void _onScroll() {
    _parallaxProvider.updateScroll(_scrollController.offset);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _focusNode.dispose();
    _headerAnim.dispose();
    _shimmerCtrl.dispose();
    _parallaxProvider.dispose();
    super.dispose();
  }

  Future<void> _organizeThoughts() async {
    final input = _controller.text.trim();
    if (input.isEmpty) {
      HapticFeedback.heavyImpact();
      return;
    }

    HapticFeedback.mediumImpact();
    _focusNode.unfocus();

    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });

    await Future.delayed(const Duration(milliseconds: 200));
    _scrollToBottom();

    try {
      final result = await AIService.organizeThoughts(input, _tone, isStormMode: _isStormActive);
      if (mounted) {
        setState(() {
          _result = result;
          _isLoading = false;
        });
        HapticFeedback.lightImpact();

        await HistoryService.saveEntry(
          inputText: input,
          tone: _tone,
          result: result,
          stormMode: _isStormActive,
        );

        await Future.delayed(const Duration(milliseconds: 100));
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'The stars are clouded. Check your API key and try again.';
          _isLoading = false;
        });
        HapticFeedback.vibrate();
      }
    }
  }

  Future<void> _predictTone() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _isDetectingMood = true;
      _detectedMood = null;
      _autoDetectedTone = null;
    });

    try {
      final (mood, confidence) = await AIService.detectMood(input);
      if (mounted) {
        final detectedTone = AIService.moodToTone(mood);
        setState(() {
          _isDetectingMood = false;
          _detectedMood = mood;
          _tone = detectedTone;
        });
        _showMoodToast(mood, detectedTone);
      }
    } catch (_) {
      if (mounted) setState(() => _isDetectingMood = false);
    }
  }

  // ─── Neural Storm Sequence ────────────────────────────────────────────────
  void _activateStorm() async {
    HapticFeedback.vibrate();
    
    // Step 1: Rapid Flash
    setState(() => _isFlashActive = true);
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() => _isFlashActive = false);
    await Future.delayed(const Duration(milliseconds: 50));
    setState(() => _isFlashActive = true);
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() => _isFlashActive = false);

    // Step 2: Color Shift (visual only via background)
    await Future.delayed(const Duration(milliseconds: 200));

    // Step 3: Settling in
    setState(() {
      _isStormActive = true;
    });
    
    _stormShakeCtrl.repeat(reverse: true);
    await Future.delayed(const Duration(milliseconds: 400));
  }

  void _deactivateStorm() async {
    setState(() => _isStormActive = false);
    _stormShakeCtrl.stop();
    _stormShakeCtrl.reset();
    
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("🌙 Storm passed. Clarity returns.", style: AppTheme.bodyStyle),
        backgroundColor: AppTheme.bgDark.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _showMoodToast(String mood, ToneMode tone) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Detected: ${mood[0].toUpperCase()}${mood.substring(1)} → Switching to ${tone.label} ${tone.emoji}',
          style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w500),
        ),
        backgroundColor: AppTheme.accentForTone(tone).withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _reset() {
    HapticFeedback.selectionClick();
    setState(() {
      _result = null;
      _error = null;
      _controller.clear();
      _autoDetectedTone = null;
      _detectedMood = null;
    });
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _parallaxProvider,
      builder: (context, _) {
        // We use an InheritedWidget-like pattern by passing the provider down
        // In a real app with many widgets, we'd use Provider package.
        return Scaffold(
          body: AnimatedBackground(
            isStormMode: _isStormActive,
            child: Stack(
              children: [
                if (_isStormActive) StormBackground(isActive: _isStormActive),
                
                SafeArea(
                  child: Column(
                    children: [
                      if (_isStormActive) const StormBanner(),
                      Expanded(
                        child: IndexedStack(
                          index: _navIndex,
                          children: [
                            _buildHomeTab(),
                            const HistoryScreen(),
                          ],
                        ),
                      ),
                      _buildBottomNav(),
                    ],
                  ),
                ),

                // Storm Flash
                if (_isFlashActive)
                  Positioned.fill(
                    child: Container(color: Colors.white.withValues(alpha: 0.6)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildHeader(),
          const SizedBox(height: 40),
          
          // Mood Orb with tilt
          AnimatedBuilder(
            animation: Listenable.merge([_controller, _stormShakeCtrl]),
            builder: (_, __) => Transform.translate(
              offset: _isStormActive 
                  ? Offset((Random().nextDouble() * 8 - 4) * _stormShakeCtrl.value, (Random().nextDouble() * 8 - 4) * _stormShakeCtrl.value)
                  : Offset.zero,
              child: MoodOrb(
                detectedMood: _isStormActive ? 'STORM MODE ACTIVE' : (_detectedMood ?? (_isDetectingMood ? 'scanning' : null)),
                textLength: _controller.text.length,
                tilt: _parallaxProvider.tilt,
                isStormMode: _isStormActive,
              ),
            ),
          ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.8, 0.8)),
          
          const SizedBox(height: 40),
          _buildInputCard(),
          const SizedBox(height: 30),
          _buildToneSection(),
          const SizedBox(height: 40),
          _buildSubmitButton(),
          const SizedBox(height: 40),
          
          if (_isLoading) _buildLoader(),
          if (_error != null) _buildError(),
          if (_result != null) _buildResults(),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgDark.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: AppTheme.primary.withValues(alpha: 0.1), width: 1)),
      ),
      child: Row(
        children: [
          _NavItem(
            icon: Icons.auto_awesome,
            label: 'Journal',
            isSelected: _navIndex == 0,
            color: AppTheme.primary,
            onTap: () => setState(() => _navIndex = 0),
          ),
          _NavItem(
            icon: Icons.history_edu,
            label: 'Chronicles',
            isSelected: _navIndex == 1,
            color: AppTheme.secondary,
            onTap: () => setState(() => _navIndex = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    // Layer 6: App title/header: move at 1.3x scroll
    final headerOffset = _parallaxProvider.scrollOffset * 0.3; // extra 0.3x for total 1.3x
    final headerOpacity = (1.0 - (_parallaxProvider.scrollOffset / 200)).clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(0, headerOffset),
      child: Opacity(
        opacity: headerOpacity,
        child: FadeTransition(
          opacity: _headerFade,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo integration
                  ClipOval(
                    child: Image.asset('assets/logo.png', width: 40, height: 40, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  AnimatedBuilder(
                    animation: _shimmerCtrl,
                    builder: (_, __) {
                      final offset = _shimmerCtrl.value;
                      return ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          begin: Alignment(offset * 3 - 1.5, 0),
                          end: Alignment(offset * 3, 0),
                          colors: const [
                            AppTheme.primary,
                            Colors.white,
                            AppTheme.secondary,
                            AppTheme.primary,
                          ],
                        ).createShader(bounds),
                        child: Text(
                          'MindFlow',
                          style: AppTheme.headerStyle.copyWith(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                      );
                    },
                  ),
                  if (_result != null) ...[
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: _reset,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.refresh, size: 16, color: AppTheme.primary),
                      ),
                    ).animate().fadeIn(),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'your thoughts, illuminated',
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.5,
                ),
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return MoodScanner(
      isScanning: _isDetectingMood,
      detectedMood: _detectedMood,
      detectedTone: _autoDetectedTone,
      isStormMode: _isStormActive,
      child: JournalCard(
        padding: const EdgeInsets.all(0),
        tilt: _parallaxProvider.tilt, // Pass tilt to card for specular highlight
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 6,
              minLines: 4,
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.textPrimary,
                fontSize: 16,
                height: 1.6,
              ),
              decoration: InputDecoration(
                hintText: _isStormActive 
                    ? 'Unleash everything. No filter. No limits...' 
                    : 'Write freely. The stars are listening...',
                hintStyle: AppTheme.bodyStyle.copyWith(
                  color: _isStormActive ? AppTheme.stormElectric : AppTheme.textDim,
                  fontSize: 15,
                  height: 1.6,
                  fontStyle: FontStyle.italic,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 1,
                color: AppTheme.primary.withValues(alpha: 0.3),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) => Text(
                      '${_controller.text.length} ink drops',
                      style: AppTheme.bodyStyle.copyWith(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const Spacer(),
                  VoiceInputButton(
                    onTranscribed: (text) {
                      setState(() {
                        _controller.text = text;
                        _controller.selection = TextSelection.fromPosition(
                          TextPosition(offset: text.length),
                        );
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.15);
  }

  Widget _buildToneSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Guide the constellation',
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.textMuted,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _isDetectingMood ? null : _predictTone,
              child: Icon(
                Icons.auto_awesome,
                size: 16,
                color: _isDetectingMood ? AppTheme.textDim : AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ToneSelector(
          selected: _tone,
          autoSelectedTone: _autoDetectedTone,
          isStormMode: _isStormActive,
          onChanged: (t) => setState(() {
            _tone = t;
            _autoDetectedTone = null;
          }),
        ),
        if (_isStormActive)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextButton.icon(
              onPressed: () => StormService().setStormMode(false),
              icon: const Icon(Icons.power_settings_new, size: 14, color: AppTheme.stormCrimson),
              label: Text("Turn Off Storm", style: TextStyle(color: AppTheme.stormCrimson, fontSize: 12)),
            ),
          ),
      ],
    ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1);
  }

  Widget _buildSubmitButton() {
    return Column(
      children: [
        _InkDropButton(
          label: _isStormActive ? '⚡ UNLEASH THE STORM' : '✦ Illuminate',
          isStorm: _isStormActive,
          onTap: (_isLoading || _isDetectingMood) ? null : _organizeThoughts,
        ),
      ],
    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1);
  }

  Widget _buildLoader() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: NeuralLoader(),
      ),
    ).animate().fadeIn();
  }

  Widget _buildError() {
    return JournalCard(
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFF87171), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error!,
              style: AppTheme.bodyStyle.copyWith(
                color: const Color(0xFFF87171),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().shake();
  }

  Widget _buildResults() {
    return ResultsView(
      result: _result!,
      tone: _tone,
      parallax: _parallaxProvider, // Pass parallax state to results
      onShare: () => SharePreviewScreen.show(
        context,
        result: _result!,
        tone: _tone,
      ),
    );
  }
}

// ─── Ink Drop Ripple Button ──────────────────────────────────────────────────

class _InkDropButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isStorm;

  const _InkDropButton({
    required this.label,
    required this.onTap,
    this.isStorm = false,
  });

  @override
  State<_InkDropButton> createState() => _InkDropButtonState();
}

class _InkDropButtonState extends State<_InkDropButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  Offset _tapPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.95), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 80),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap == null) return;
    setState(() => _tapPos = details.localPosition);
    _ctrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: (_) => widget.onTap?.call(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: widget.isStorm ? AppTheme.stormElectric : AppTheme.primary.withValues(alpha: 0.5), 
              width: 1.5,
            ),
            color: widget.onTap == null 
                ? AppTheme.bgDark 
                : widget.isStorm 
                    ? AppTheme.stormPurple.withValues(alpha: 0.2)
                    : AppTheme.primary.withValues(alpha: 0.1),
            boxShadow: widget.onTap != null
                ? [
                    BoxShadow(
                      color: widget.isStorm ? AppTheme.stormElectric.withValues(alpha: 0.3) : AppTheme.primary.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.isStorm)
                 Positioned.fill(
                   child: Container(
                     decoration: BoxDecoration(
                       gradient: LinearGradient(
                         colors: [
                           AppTheme.stormElectric.withValues(alpha: 0.2),
                           AppTheme.stormPurple.withValues(alpha: 0.2),
                           AppTheme.stormCrimson.withValues(alpha: 0.2),
                         ],
                       ),
                     ),
                   ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                 ),
              if (widget.onTap != null)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AnimatedBuilder(
                      animation: _ctrl,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _RipplePainter(
                            center: _tapPos,
                            progress: _ctrl.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                
              Center(
                child: Text(
                  widget.label,
                  style: AppTheme.headerStyle.copyWith(
                    color: widget.onTap != null ? AppTheme.primary : AppTheme.textMuted,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Offset center;
  final double progress;

  _RipplePainter({required this.center, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0 || progress == 1) return;
    
    final radius = size.width * progress;
    final opacity = 1.0 - progress;
    
    final paint = Paint()
      ..color = AppTheme.primary.withValues(alpha: opacity * 0.3)
      ..style = PaintingStyle.fill;
      
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.progress != progress;
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                padding: EdgeInsets.all(isSelected ? 8 : 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
                ),
                child: Icon(
                  icon,
                  color: isSelected ? color : AppTheme.textDim,
                  size: isSelected ? 22 : 20,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: AppTheme.bodyStyle.copyWith(
                  color: isSelected ? color : AppTheme.textDim,
                  fontSize: isSelected ? 11 : 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
