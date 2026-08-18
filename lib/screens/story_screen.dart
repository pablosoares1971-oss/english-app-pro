import 'package:flutter/material.dart';
import '../utils/audio_manager.dart';
import '../data/lesson_data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StoryScreen extends StatefulWidget {
  final String userLevel;
  final String unitId;

  const StoryScreen({super.key, required this.userLevel, required this.unitId});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int _currentSceneIndex = 1; // Começa no 1 para pular a Intro
  int _wrongAttemptsInCurrentScene = 0;
  int _totalXpEarned = 0;

  late Map<String, dynamic> _unitData;
  late List<Map<String, dynamic>> _scenes;

  @override
  void initState() {
    super.initState();
    _loadUnitData();
  }

  void _loadUnitData() {
    _unitData = allUnitsData.firstWhere(
      (element) => element['id'] == widget.unitId,
      orElse: () => allUnitsData[0],
    );
    _scenes = List<Map<String, dynamic>>.from(_unitData['scenes']);
    
    if (_scenes.length <= 1) {
      _finishLesson();
    }
  }

  void _handleChoice(bool isCorrect) {
    if (isCorrect) {
      AudioManager.playCorrect();
      int xpGain = (50 - (_wrongAttemptsInCurrentScene * 10)).clamp(10, 50);
      _totalXpEarned += xpGain;

      showModalBottomSheet(
        context: context,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          padding: const EdgeInsets.all(25),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            border: Border(top: BorderSide(color: Colors.greenAccent, width: 3)),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("EXCELENTE!", style: TextStyle(color: Colors.greenAccent, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("Resposta correta. Continue assim, agente.", style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 15)),
                onPressed: () {
                  Navigator.pop(context);
                  _nextScene();
                },
                child: const Text("CONTINUAR", style: TextStyle(fontWeight: FontWeight.bold))
              )
            ],
          ),
        )
      );
    } else {
      AudioManager.playWrong();
      setState(() => _wrongAttemptsInCurrentScene++);
      
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          padding: const EdgeInsets.all(25),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            border: Border(top: BorderSide(color: Colors.redAccent, width: 3)),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("RESPOSTA INCORRETA", style: TextStyle(color: Colors.redAccent, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("Não desista. Tente novamente.", style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                onPressed: () => Navigator.pop(context),
                child: const Text("TENTAR NOVAMENTE", style: TextStyle(fontWeight: FontWeight.bold))
              )
            ],
          ),
        )
      );
    }
  }

  void _nextScene() {
    setState(() {
      _currentSceneIndex++;
      _wrongAttemptsInCurrentScene = 0;
    });

    if (_currentSceneIndex >= _scenes.length) {
      _finishLesson();
    }
  }

  Future<void> _finishLesson() async {
    AudioManager.playWin();
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userRef);
        if (snapshot.exists) {
          Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
          int currentXp = data['xp'] ?? 0;
          List completedUnits = data['completed_units'] ?? [];
          
          if (!completedUnits.contains(widget.unitId)) {
            completedUnits.add(widget.unitId);
            transaction.update(userRef, {
              'xp': currentXp + _totalXpEarned,
              'completed_units': completedUnits
            });
          } else {
             transaction.update(userRef, {
              'xp': currentXp + (_totalXpEarned ~/ 10),
            });
          }
        }
      });
    }

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.cyanAccent, width: 2)),
        title: const Column(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber, size: 50),
            SizedBox(height: 10),
            Text("MISSÃO CUMPRIDA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text("Você ganhou $_totalXpEarned XP!", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("VOLTAR À BASE", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  // --- COMPONENTES VISUAIS COM ANIMAÇÃO ---

  Widget _buildLearnView(Map<String, dynamic> scene) {
    return Container(
      key: ValueKey(_currentSceneIndex), // Importante para a animação saber que mudou
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      color: const Color(0xFF0F172A),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
            child: const Text("NOVA INFORMAÇÃO", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(height: 20),
          Text(
            scene['title'],
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 4, height: 60, color: Colors.cyanAccent),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    scene['content'],
                    style: const TextStyle(color: Colors.white70, fontSize: 18, height: 1.6),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
              onPressed: _nextScene,
              child: const Text("ENTENDIDO", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildQuizView(Map<String, dynamic> scene) {
    // Calcula o progresso alvo (ex: 0.1, 0.2...)
    double targetProgress = (_currentSceneIndex) / _scenes.length;

    return Container(
      key: ValueKey(_currentSceneIndex), // Importante para a animação
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0F172A), Color(0xFF1E293B)])
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // BARRA DE PROGRESSO ANIMADA (TweenAnimationBuilder)
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            tween: Tween<double>(begin: 0, end: targetProgress),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.white10,
              color: Colors.cyanAccent,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 40),
          const Text("PERGUNTA", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 10),
          Text(scene['q'], style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const Spacer(),
          ...scene['opts'].map<Widget>((opt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                ),
                onPressed: () => _handleChoice(opt == scene['a']),
                child: Text(opt, style: const TextStyle(fontSize: 16)),
              ),
            );
          }).toList(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentSceneIndex >= _scenes.length) return const Scaffold(backgroundColor: Color(0xFF0F172A));

    final scene = _scenes[_currentSceneIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Text(widget.unitId.toUpperCase().replaceAll('_', ' '), style: const TextStyle(color: Colors.white54, fontSize: 12)),
        centerTitle: true,
      ),
      // --- AQUI ESTÁ A MÁGICA DA TRANSIÇÃO (AnimatedSwitcher) ---
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (Widget child, Animation<double> animation) {
          // Animação de Slide + Fade
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.0, 0.1), // Começa um pouco para baixo
            end: Offset.zero,
          ).animate(animation);
          
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
        child: scene['type'] == 'learn' 
            ? _buildLearnView(scene) 
            : _buildQuizView(scene),
      ),
    );
  }
}