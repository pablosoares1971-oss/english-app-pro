import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:io';

class VoxAgentScreen extends StatefulWidget {
  const VoxAgentScreen({super.key});

  @override
  State<VoxAgentScreen> createState() => _VoxAgentScreenState();
}

class _VoxAgentScreenState extends State<VoxAgentScreen> {
  // ✅ SUA CHAVE (Mantenha a que está funcionando)
  final String _apiKey = 'AIzaSyCy-qXyZBdPaMFBy3IF3HA2uJPIa5bSDjE'; 

  GenerativeModel? _model;
  ChatSession? _chat;

  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  bool _isListening = false;
  bool _isSpeaking = false;

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  final List<Map<String, String>> _messages = [];

  @override
  void initState() {
    super.initState();
    _initVox();
    _initVoiceFeatures();
  }

  void _initVoiceFeatures() async {
    try {
      _speech = stt.SpeechToText();
      _flutterTts = FlutterTts();

      await _flutterTts.setLanguage("pt-BR");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);

      _flutterTts.setCompletionHandler(() {
        if(mounted) {
          setState(() {
            _isSpeaking = false;
          });
        }
      });
    } catch (e) {
      print("Erro voz: $e");
    }
  }

  void _initVox() {
    HttpOverrides.global = MyHttpOverrides();

    try {
      _model = GenerativeModel(
        model: 'gemini-flash-latest', 
        apiKey: _apiKey,
      );

      _chat = _model!.startChat(history: [
        Content.text("Você é o Agente Vox. Responda de forma curta, coloquial e falada. NÃO use formatação markdown."),
        Content.model([TextPart("Agente Vox na escuta!")]),
      ]);
    } catch (e) {
      debugPrint("Erro Vox: $e");
    }

    setState(() {
      _messages.add({
        'role': 'model',
        'text': 'Agente Vox online! 🌤️🌑\nEstou sincronizado com seu app.'
      });
    });
  }

  String _cleanText(String text) {
    return text.replaceAll('*', '').trim();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setState(() {
              _textController.text = val.recognizedWords;
            });
          },
          localeId: 'pt_BR',
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
      if (_textController.text.isNotEmpty) {
        _sendMessage();
      }
    }
  }

  Future<void> _speak(String text) async {
    String textToSpeak = _cleanText(text);
    if (textToSpeak.isNotEmpty) {
      setState(() => _isSpeaking = true);
      await _flutterTts.speak(textToSpeak);
    }
  }

  Future<void> _stopSpeaking() async {
    await _flutterTts.stop();
    setState(() => _isSpeaking = false);
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    await _stopSpeaking();

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
      _textController.clear();
    });
    _scrollToBottom();

    try {
      if (_chat == null) throw Exception("Chat offline.");
      final response = await _chat!.sendMessage(Content.text(text));
      final responseText = response.text ?? "...";

      if (mounted) {
        setState(() {
          _messages.add({'role': 'model', 'text': responseText});
          _isLoading = false;
        });
        _speak(responseText);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add({'role': 'model', 'text': '⚠️ Erro de conexão.'});
          _isLoading = false;
        });
      }
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 👇 A MUDANÇA MÁGICA ESTÁ AQUI:
    // Agora perguntamos ao TEMA DO APP se é escuro, não ao Android.
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Cores Dinâmicas (Obedecendo a variável isDark acima)
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final appBarColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final userBubbleColor = isDark ? const Color(0xFF4F46E5) : const Color(0xFF2563EB);
    final modelBubbleColor = isDark ? const Color(0xFF334155) : Colors.white;
    
    // Ícones e sombras
    final iconColor = isDark ? Colors.cyanAccent : Colors.blueAccent;
    final List<BoxShadow> bubbleShadow = isDark ? [] : [
       BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: isDark ? 0 : 2,
        title: Text("VOX AGENT", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
        actions: [
          if (_isSpeaking)
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined, color: Colors.redAccent),
              onPressed: _stopSpeaking,
            )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                final textoLimpo = _cleanText(msg['text']!);
                final isError = msg['text']!.contains('⚠️');

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(15),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.80),
                    decoration: BoxDecoration(
                      color: isError ? Colors.red.shade800 : (isUser ? userBubbleColor : modelBubbleColor),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: bubbleShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(textoLimpo, style: TextStyle(color: isUser || isDark ? Colors.white : Colors.black87, fontSize: 16)),
                        if (!isUser && !isError)
                          GestureDetector(
                            onTap: () => _speak(textoLimpo),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Icon(Icons.volume_up, color: iconColor, size: 20),
                            ),
                          )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(color: Colors.blueAccent),
          
          Container(
            padding: const EdgeInsets.all(15),
            color: appBarColor,
            child: Row(
              children: [
                GestureDetector(
                  onLongPress: _listen,
                  onTap: _listen,
                  child: CircleAvatar(
                    backgroundColor: _isListening ? Colors.redAccent : iconColor,
                    child: Icon(_isListening ? Icons.mic : Icons.mic_none, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: _textController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: "Digite ou fale...",
                        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.send, color: iconColor),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}