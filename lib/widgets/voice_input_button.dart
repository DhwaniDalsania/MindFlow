import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/app_theme.dart';

class VoiceInputButton extends StatefulWidget {
  final Function(String text) onTranscribed;

  const VoiceInputButton({super.key, required this.onTranscribed});

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton>
    with TickerProviderStateMixin {
  final _speech = stt.SpeechToText();
  bool _isListening = false;
  String _interimText = '';

  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      _stopListening();
    } else {
      await _requestAndStart();
    }
  }

  Future<void> _requestAndStart() async {
    // Request permission explicitly
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Microphone permission is required to listen to the cosmos.'),
            backgroundColor: AppTheme.highlight,
          ),
        );
      }
      return;
    }

    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted && _isListening) _stopListening();
        }
      },
      onError: (e) {
        if (mounted) setState(() => _isListening = false);
      },
    );

    if (available && mounted) {
      _startListening();
    }
  }

  void _startListening() {
    setState(() {
      _isListening = true;
      _interimText = '';
    });
    _speech.listen(
      onResult: (result) {
        setState(() => _interimText = result.recognizedWords);
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          widget.onTranscribed(result.recognizedWords);
          _stopListening();
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      listenOptions: stt.SpeechListenOptions(
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
      _interimText = '';
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Interim result pill (Wispy)
        if (_interimText.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.bgDark.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  blurRadius: 10,
                )
              ],
            ),
            child: Text(
              _interimText,
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

        // Listening label
        if (_isListening && _interimText.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, right: 4),
            child: Text(
              'Listening to the cosmos...',
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.primary,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ).animate().fadeIn().shimmer(duration: 2000.ms, color: Colors.white),
          ),

        // Mic button
        GestureDetector(
          onTap: _toggleListening,
          child: _buildMicButton(),
        ),
      ],
    );
  }

  Widget _buildMicButton() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) {
        final scale = _isListening ? 1.0 + (_pulseCtrl.value * 0.15) : 1.0;
        
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isListening 
                  ? AppTheme.primary.withValues(alpha: 0.15) 
                  : AppTheme.cardBg,
              border: Border.all(
                color: _isListening 
                    ? AppTheme.primary.withValues(alpha: 0.8) 
                    : AppTheme.primary.withValues(alpha: 0.3),
                width: _isListening ? 2 : 1,
              ),
              boxShadow: _isListening ? [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.4),
                  blurRadius: 20 * _pulseCtrl.value,
                  spreadRadius: 2,
                ),
              ] : [],
            ),
            child: Icon(
              _isListening ? Icons.dark_mode : Icons.dark_mode_outlined,
              color: _isListening ? AppTheme.primary : AppTheme.secondary,
              size: 22,
            ),
          ),
        );
      },
    );
  }
}
