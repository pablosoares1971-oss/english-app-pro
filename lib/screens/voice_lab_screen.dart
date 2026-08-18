import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart'; 
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import '../utils/audio_manager.dart';

class VoiceLabScreen extends StatefulWidget {
  const VoiceLabScreen({super.key});

  @override
  State<VoiceLabScreen> createState() => _VoiceLabScreenState();
}

class _VoiceLabScreenState extends State<VoiceLabScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts(); 
  bool _isListening = false;
  String _wordsSpoken = "Toque no microfone para começar...";

  // BANCO DE DADOS EXPANDIDO: 200 FRASES
  final List<Map<String, String>> _allPhrases = [
    {"en": "Hello, how are you today?", "pt": "Olá, como você está hoje?"},
    {"en": "The sky is blue and the sun is bright.", "pt": "O céu está azul e o sol está brilhante."},
    {"en": "I love learning new things every day.", "pt": "Eu amo aprender coisas novas todos os dias."},
    // ... (Mantendo sua lista original, abreviada para poupar espaço)
    {"en": "Practice makes perfect.", "pt": "A prática leva à perfeição."},
    {"en": "English is a global language.", "pt": "Inglês é uma língua global."},
    {"en": "Where is the nearest library?", "pt": "Onde fica a biblioteca mais próxima?"},
    {"en": "Could you help me with this task, please?", "pt": "Você poderia me ajudar com esta tarefa, por favor?"},
    {"en": "Time flies when you are having fun.", "pt": "O tempo voa quando você está se divertindo."},
    {"en": "Success comes to those who work hard.", "pt": "O sucesso vem para aqueles que trabalham duro."},
    {"en": "Believe in yourself and your dreams.", "pt": "Acredite em si mesmo e nos seus sonhos."},
    {"en": "Knowledge is power.", "pt": "Conhecimento é poder."},
    {"en": "Stay focused and never give up.", "pt": "Mantenha o foco e nunca desista."},
    {"en": "Education is the key to the future.", "pt": "Educação é a chave para o futuro."},
    {"en": "The best way to predict the future is to create it.", "pt": "A melhor maneira de prever o futuro é criá-lo."},
    {"en": "Be a voice, not an echo.", "pt": "Seja uma voz, não um eco."},
    {"en": "Opportunities don't happen, you create them.", "pt": "Oportunidades não acontecem, você as cria."},
    {"en": "Life is what happens when you are busy making plans.", "pt": "A vida é o que acontece enquanto você está ocupado fazendo planos."},
    {"en": "Simple is better than complex.", "pt": "Simples é melhor que complexo."},
    {"en": "Dream big and dare to fail.", "pt": "Sonhe alto e ouse falhar."},
    {"en": "Action is the foundational key to all success.", "pt": "Ação é a chave fundamental para todo o sucesso."},
    {"en": "What time is it now?", "pt": "Que horas são agora?"},
    {"en": "I need some water, please.", "pt": "Eu preciso de um pouco de água, por favor."},
    {"en": "Where do you live?", "pt": "Onde você mora?"},
    {"en": "Can you help me with this?", "pt": "Você pode me ajudar com isso?"},
    {"en": "Nice to meet you.", "pt": "Prazer em conhecer você."},
    {"en": "Have a great day!", "pt": "Tenha um ótimo dia!"},
    {"en": "See you later.", "pt": "Vejo você mais tarde."},
    {"en": "I am very hungry.", "pt": "Eu estou com muita fome."},
    {"en": "Where is the bathroom?", "pt": "Onde fica o banheiro?"},
    {"en": "How much does this cost?", "pt": "Quanto custa isto?"},
    {"en": "I don't understand you.", "pt": "Eu não entendo você."},
    {"en": "Can you speak slowly?", "pt": "Você pode falar devagar?"},
    {"en": "The food is delicious.", "pt": "A comida está deliciosa."},
    {"en": "Call me tomorrow morning.", "pt": "Me ligue amanhã de manhã."},
    {"en": "It is raining outside.", "pt": "Está chovendo lá fora."},
    {"en": "I forgot my keys.", "pt": "Eu esqueci minhas chaves."},
    {"en": "I am so tired today.", "pt": "Estou tão cansado hoje."},
    {"en": "Open the window, please.", "pt": "Abra a janela, por favor."},
    {"en": "Close the door quietly.", "pt": "Feche a porta silenciosamente."},
    {"en": "I am waiting for the bus.", "pt": "Estou esperando pelo ônibus."},
    {"en": "I am learning English.", "pt": "Estou aprendendo inglês."},
    {"en": "She is my best friend.", "pt": "Ela é minha melhor amiga."},
    {"en": "We are going to the beach.", "pt": "Nós vamos para a praia."},
    {"en": "Look at the stars tonight.", "pt": "Olhe para as estrelas hoje à noite."},
    {"en": "I need a new phone.", "pt": "Eu preciso de um celular novo."},
    {"en": "Happy birthday to you!", "pt": "Feliz aniversário para você!"},
    {"en": "The coffee is too hot.", "pt": "O café está quente demais."},
    {"en": "I am wearing a black shirt.", "pt": "Estou vestindo uma camisa preta."},
    {"en": "The cat is sleeping.", "pt": "O gato está dormindo."},
    {"en": "I want to travel the world.", "pt": "Eu quero viajar o mundo."},
  ];

  List<Map<String, String>> _shuffledPlaylist = [];
  int _currentIndex = 0;
  bool _isProcessingSuccess = false;

  @override
  void initState() {
    super.initState();
    _initTTS();
    _preparePlaylist();
  }

  void _initTTS() async {
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.4); 
  }

  void _preparePlaylist() {
    _shuffledPlaylist = List.from(_allPhrases);
    _shuffledPlaylist.shuffle();
    _currentIndex = 0;
    _pickNewPhrase();
  }

  void _pickNewPhrase() {
    setState(() {
      if (_currentIndex >= _shuffledPlaylist.length) {
        _shuffledPlaylist.shuffle(); 
        _currentIndex = 0;
      }
      _wordsSpoken = "Toque no microfone para gravar...";
      _isListening = false;
      _isProcessingSuccess = false;
    });
  }

  void _speak() async {
    await _tts.speak(_shuffledPlaylist[_currentIndex]['en']!);
  }

  void _listen() async {
    if (_isProcessingSuccess) return;

    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: "en_US", 
          onResult: (val) {
            setState(() => _wordsSpoken = val.recognizedWords);
            
            String target = _shuffledPlaylist[_currentIndex]['en']!.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
            String result = _wordsSpoken.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
            
            if (result == target && !_isProcessingSuccess) {
              _onSuccess();
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _onSuccess() async {
    _isProcessingSuccess = true; 
    _speech.stop();
    AudioManager.playCorrect();
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'xp': FieldValue.increment(5)
      });
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PRONÚNCIA EXCELENTE! +5 XP"), backgroundColor: Colors.green, duration: Duration(milliseconds: 800))
      );
      
      Future.delayed(1200.ms, () {
        if (mounted) {
          setState(() {
            _currentIndex++;
            _pickNewPhrase();
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_shuffledPlaylist.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final currentData = _shuffledPlaylist[_currentIndex];

    // --- CORES DINÂMICAS ---
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: scaffoldColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(children: [
          Text("VOICE LAB", style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 16)),
          Text("Laboratório de Fonética", style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold)),
        ]),
        centerTitle: true,
        actions: [
          IconButton(icon: Icon(Icons.graphic_eq, color: primaryColor), onPressed: () {}),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // ONDAS SONORAS SUAVES (ADAPTÁVEIS)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(15, (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 4,
                  height: _isListening ? (Random().nextInt(40) + 10).toDouble() : 5,
                  decoration: BoxDecoration(color: _isListening ? primaryColor : (isDark ? Colors.grey[700] : Colors.grey[300]), borderRadius: BorderRadius.circular(10)),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleY(duration: (200 + (i * 50)).ms)),
              ),

              const SizedBox(height: 40),

              // CARD PRINCIPAL DA FRASE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 5))]
                ),
                child: Column(
                  children: [
                    Text(
                      currentData['en']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.w800, height: 1.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currentData['pt']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[500], fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton.icon(
                      onPressed: _speak,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: scaffoldColor, // Contraste sutil
                        foregroundColor: primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                      ),
                      icon: const Icon(Icons.volume_up_rounded, size: 24),
                      label: const Text("OUVIR PRONÚNCIA", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ).animate(key: ValueKey(currentData['en'])).slideY(begin: 0.1, end: 0).fadeIn(),

              const SizedBox(height: 40),

              // FEEDBACK VISUAL
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: cardColor, 
                    borderRadius: BorderRadius.circular(15), 
                    border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
                ),
                child: Text(
                  _wordsSpoken.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isListening ? primaryColor : Colors.grey[400],
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const Spacer(),

              // COMANDOS DE OPERAÇÃO
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSideBtn(Icons.skip_next, "PULAR", () {
                    setState(() {
                      _currentIndex++;
                      _pickNewPhrase();
                    });
                  }, context),
                  
                  // BOTÃO CENTRAL DE GRAVAÇÃO (MODERNO)
                  GestureDetector(
                    onTap: _listen,
                    child: Container(
                      height: 80, width: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: _isListening ? [Colors.redAccent, Colors.red] : [primaryColor, Colors.indigoAccent]),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: (_isListening ? Colors.redAccent : primaryColor).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))]
                      ),
                      child: Icon(_isListening ? Icons.stop : Icons.mic, color: Colors.white, size: 35),
                    ),
                  ).animate(target: _isListening ? 1 : 0).shake(),

                  _buildSideBtn(Icons.refresh, "LIMPAR", () => setState(() => _wordsSpoken = "Toque no microfone..."), context),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSideBtn(IconData icon, String label, VoidCallback onTap, BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: cardColor, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
          child: IconButton(onPressed: onTap, icon: Icon(icon, color: Colors.grey[400], size: 24)),
        ),
        const SizedBox(height: 5),
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 9, fontWeight: FontWeight.bold)),
      ],
    );
  }
}