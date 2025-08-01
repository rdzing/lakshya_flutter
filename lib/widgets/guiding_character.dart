import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_ll_up/services/ai_service.dart';

class GuidingCharacter extends StatefulWidget {
  final String initialMessage;

  const GuidingCharacter({super.key, required this.initialMessage});

  @override
  State<GuidingCharacter> createState() => GuidingCharacterState();
}

class GuidingCharacterState extends State<GuidingCharacter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  final AIService _aiService = AIService();
  String _currentMessage = '';
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _currentMessage = widget.initialMessage;
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _initializeTts();
    _speakMessage(widget.initialMessage);
  }

  void _initializeTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    
    _flutterTts.setStartHandler(() {
      setState(() {
        _isSpeaking = true;
      });
    });

    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isSpeaking = false;
      });
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() {
        _isSpeaking = false;
      });
      print("TTS Error: $msg");
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  void _speakMessage(String message) async {
    try {
      // Stop any current speech
      await _flutterTts.stop();
      
      // Use flutter_tts for immediate speech
      await _flutterTts.speak(message);
      
      // Also try to generate AI speech for better quality (optional)
      try {
        final result = await _aiService.generateSpeech(textToSpeak: message);
        if (result["audioDataUri"] != null) {
          // Could play AI-generated audio here if preferred over TTS
          print("AI audio generated for: $message");
        }
      } catch (e) {
        print("AI speech generation failed, using TTS: $e");
      }
    } catch (e) {
      print("Error with TTS: $e");
    }
  }

  void updateMessage(String newMessage) {
    setState(() {
      _currentMessage = newMessage;
    });
    _speakMessage(newMessage);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            ScaleTransition(
              scale: _animation,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: _isSpeaking 
                    ? Border.all(color: Colors.green, width: 3)
                    : null,
                ),
                child: Image.asset(
                  'assets/images/elephant_bot.png', // Placeholder image
                  height: 100,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade200,
                      ),
                      child: const Icon(
                        Icons.pets,
                        size: 50,
                        color: Colors.blue,
                      ),
                    );
                  },
                ),
              ),
            ),
            if (_isSpeaking)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.volume_up,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Text(
              _currentMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.blue.shade800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
