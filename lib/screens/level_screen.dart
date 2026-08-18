import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/lesson_data.dart'; 
import '../data/exercise_data.dart'; 

class LessonIntroScreen extends StatefulWidget {
  final String userLevel;
  final String unitId;

  const LessonIntroScreen({super.key, required this.userLevel, required this.unitId});

  @override
  State<LessonIntroScreen> createState() => _LessonIntroScreenState();
}

class _LessonIntroScreenState extends State<LessonIntroScreen> {
  // Dados
  Map<String, dynamic>? unitData;
  List<Map<String, dynamic>> exercises = []; 
  String theoryText = ""; // Texto da aula
  
  // Estado da Tela
  bool showTheory = true; // <--- Começa mostrando a teoria
  int currentStep = 0; 
  int correctAnswers = 0;
  bool isLessonFinished = false;

  @override
  void initState() {
    super.initState();
    _loadUnitData();
  }

  void _loadUnitData() {
    // 1. Visuais
    try {
      unitData = allUnitsData.firstWhere((element) => element['id'] == widget.unitId);
    } catch (e) {
      unitData = {'title': 'Treino Básico', 'icon': Icons.book, 'color': Colors.cyanAccent};
    }

    // 2. Carrega Teoria e Exercícios
    theoryText = getTheoryForUnit(widget.unitId);
    exercises = getExercisesForUnit(widget.unitId);
    
    setState(() {});
  }

  void _checkAnswer(String selected) {
    bool isCorrect = selected == exercises[currentStep]['answer'];
    
    if (isCorrect) correctAnswers++;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isCorrect ? "CORRETO! +10 XP" : "ERRADO! A resposta era ${exercises[currentStep]['answer']}"),
      backgroundColor: isCorrect ? Colors.green : Colors.red,
      duration: const Duration(milliseconds: 600),
      behavior: SnackBarBehavior.floating,
    ));

    Future.delayed(const Duration(milliseconds: 700), () {
      if (currentStep < exercises.length - 1) {
        setState(() => currentStep++);
      } else {
        _finishLesson();
      }
    });
  }

  Future<void> _finishLesson() async {
    setState(() => isLessonFinished = true);
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      int xpGained = correctAnswers * 10; 
      int coinsGained = correctAnswers * 5;
      
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'xp': FieldValue.increment(xpGained),
        'coins': FieldValue.increment(coinsGained),
        'completed_units': FieldValue.arrayUnion([widget.unitId])
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (unitData == null || exercises.isEmpty) {
      return const Scaffold(backgroundColor: Color(0xFF0F172A), body: Center(child: CircularProgressIndicator(color: Colors.cyanAccent)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Text(showTheory ? "BRIEFING" : unitData!['title'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        actions: [
          if (!showTheory && !isLessonFinished)
            Center(child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text("${currentStep + 1}/${exercises.length}", style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
            ))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        // DECIDE QUAL TELA MOSTRAR: TEORIA -> EXERCÍCIO -> RESULTADO
        child: showTheory 
          ? _buildTheoryScreen() 
          : (isLessonFinished ? _buildResultScreen() : _buildExerciseScreen()),
      ),
    );
  }

  // --- TELA 1: AULA TEÓRICA (BRIEFING) ---
  Widget _buildTheoryScreen() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.auto_stories, size: 50, color: Colors.cyanAccent), // Ícone de Livro/Estudo
          ),
        ),
        const SizedBox(height: 20),
        const Text("DADOS DA MISSÃO:", style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10)
            ),
            child: SingleChildScrollView(
              child: Text(
                theoryText,
                style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5, fontFamily: 'Roboto'),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text("INICIAR MISSÃO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            onPressed: () => setState(() => showTheory = false),
          ),
        ),
      ],
    );
  }

  // --- TELA 2: EXERCÍCIOS (PRÁTICA) ---
  Widget _buildExerciseScreen() {
    final exercise = exercises[currentStep];
    double progress = (currentStep + 1) / exercises.length;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(value: progress, backgroundColor: Colors.white10, color: Colors.cyanAccent, minHeight: 8),
        ),
        const SizedBox(height: 40),
        
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.cyanAccent.withOpacity(0.3))),
          child: Column(
            children: [
              // TROQUEI O ÍCONE AQUI (Icons.translate -> Icons.help_outline)
              const Icon(Icons.help_outline, size: 40, color: Colors.white54), 
              const SizedBox(height: 15),
              Text(exercise['question'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        const Spacer(),
        
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            child: Column(
              children: (exercise['options'] as List<String>).map((opt) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.05),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.white10)),
                    ),
                    onPressed: () => _checkAnswer(opt),
                    child: Text(opt, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // --- TELA 3: RESULTADO ---
  Widget _buildResultScreen() {
    int stars = 0;
    double percentage = correctAnswers / exercises.length;
    if (percentage > 0.3) stars = 1;
    if (percentage > 0.6) stars = 2;
    if (percentage == 1.0) stars = 3;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(stars >= 1 ? Icons.star : Icons.star_border, size: 50, color: Colors.amber),
              Padding(padding: const EdgeInsets.only(bottom: 30), child: Icon(stars >= 3 ? Icons.star : Icons.star_border, size: 70, color: Colors.amber)),
              Icon(stars >= 2 ? Icons.star : Icons.star_border, size: 50, color: Colors.amber),
            ],
          ),
          const SizedBox(height: 20),
          const Text("MISSÃO CUMPRIDA!", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text("Precisão: ${(percentage * 100).toInt()}%", style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRewardCard(Icons.bolt, "+${correctAnswers * 10} XP", Colors.amber),
              const SizedBox(width: 20),
              _buildRewardCard(Icons.generating_tokens, "+${correctAnswers * 5} ₢", Colors.cyanAccent),
            ],
          ),
          const SizedBox(height: 60),
          SizedBox(
            width: 200,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
              onPressed: () => Navigator.pop(context),
              child: const Text("VOLTAR À BASE", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRewardCard(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withOpacity(0.5))),
      child: Row(children: [Icon(icon, color: color), const SizedBox(width: 10), Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18))]),
    );
  }
}