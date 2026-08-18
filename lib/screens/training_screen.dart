import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/fixed_content.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final _userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    // --- CORES DINÂMICAS (NUCLEAR OPTION) ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBrandColor = Theme.of(context).primaryColor;
    
    // Fundo: Escuro ou Claro
    final bgColor = isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6);
    // Cards: Cinza Chumbo ou Branco
    final cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    // Texto: Branco ou Preto
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryBrandColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("ACADEMIA DE TREINO", style: TextStyle(color: primaryBrandColor, fontWeight: FontWeight.w900, letterSpacing: 1)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: FixedContent.modules.length,
        itemBuilder: (context, index) {
          final module = FixedContent.modules[index];
          return _buildModuleCard(module, cardColor, textColor, bgColor, primaryBrandColor);
        },
      ),
    );
  }

  Widget _buildModuleCard(TrainingModule module, Color cardColor, Color textColor, Color bgColor, Color primaryColor) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(_userId).collection('training_stats').doc(module.id).snapshots(),
      builder: (context, snapshot) {
        double accuracy = 0;
        int attempts = 0;

        if (snapshot.hasData && snapshot.data!.exists) {
          var data = snapshot.data!.data() as Map<String, dynamic>;
          accuracy = (data['best_accuracy'] ?? 0.0).toDouble(); 
          attempts = data['attempts'] ?? 0;
        }

        // Definir cor baseada na performance
        Color statusColor = accuracy > 0.7 ? Colors.green : (accuracy > 0.4 ? Colors.amber : Colors.grey);
        if (attempts == 0) statusColor = primaryColor;

        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TrainingSession(module: module))),
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
              border: Border.all(color: accuracy >= 1.0 ? Colors.green.withOpacity(0.5) : Colors.transparent, width: 2)
            ),
            child: Row(
              children: [
                // Ícone Grande
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(color: module.color.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(module.icon, color: module.color, size: 30),
                ),
                const SizedBox(width: 20),
                // Textos
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(module.title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 5),
                      Text("Tentativas: $attempts", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      const SizedBox(height: 10),
                      // Barra de Proficiência
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: accuracy,
                          backgroundColor: bgColor, // Usa cor de fundo para contraste
                          color: statusColor,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text("${(accuracy * 100).toInt()}% DOMINADO", style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_fill, color: Colors.grey[300], size: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- TELA DA SESSÃO DE TREINO (QUIZ) ---
class TrainingSession extends StatefulWidget {
  final TrainingModule module;
  const TrainingSession({super.key, required this.module});

  @override
  State<TrainingSession> createState() => _TrainingSessionState();
}

class _TrainingSessionState extends State<TrainingSession> {
  int _currentIdx = 0;
  int _score = 0;
  bool _answered = false;
  
  String? _selectedOption;
  bool _isCorrect = false;

  final List<Map<String, dynamic>> _mistakes = []; 
  
  void _checkAnswer(String selected) async {
    if (_answered) return;
    
    bool hit = selected == widget.module.questions[_currentIdx]['a'];
    
    setState(() {
      _answered = true;
      _selectedOption = selected;
      _isCorrect = hit;
      if (hit) {
        _score++;
      } else {
        _mistakes.add({
          'question': widget.module.questions[_currentIdx]['q'],
          'wrong_answer': selected,
          'correct_answer': widget.module.questions[_currentIdx]['a'],
        });
      }
    });

    await Future.delayed(const Duration(milliseconds: 1200));

    if (_currentIdx < widget.module.questions.length - 1) {
      setState(() {
        _currentIdx++;
        _answered = false;
        _selectedOption = null;
      });
    } else {
      _finishTraining();
    }
  }

  void _finishTraining() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBrandColor = Theme.of(context).primaryColor;
    final dialogBg = isDark ? const Color(0xFF1F2937) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

    double accuracy = _score / widget.module.questions.length;

    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('training_stats').doc(widget.module.id);
    final docSnap = await docRef.get();
    
    Map<String, dynamic> updateData = {
      'title': widget.module.title,
      'attempts': FieldValue.increment(1),
      'last_accuracy': accuracy, 
      'last_trained': FieldValue.serverTimestamp(),
      'recent_mistakes': _mistakes, 
    };

    if (docSnap.exists) {
      double oldBest = (docSnap.data()?['best_accuracy'] ?? 0.0).toDouble();
      updateData['best_accuracy'] = accuracy > oldBest ? accuracy : oldBest;
    } else {
      updateData['first_accuracy'] = accuracy;
      updateData['best_accuracy'] = accuracy;
    }

    await docRef.set(updateData, SetOptions(merge: true));

    if (_score > 0) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'xp': FieldValue.increment(_score * 5),
        'coins': FieldValue.increment(_score * 2),
      });
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("TREINO CONCLUÍDO", textAlign: TextAlign.center, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(accuracy > 0.7 ? Icons.emoji_events : Icons.fitness_center, size: 60, color: accuracy > 0.7 ? Colors.amber : primaryBrandColor),
            const SizedBox(height: 20),
            Text("Acertos: $_score de ${widget.module.questions.length}", style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 10),
            Text("${(accuracy * 100).toInt()}%", style: TextStyle(color: primaryBrandColor, fontSize: 32, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(
              docSnap.exists ? "Revisão completada!" : "Primeira nota registrada!", 
              style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold)
            ),
            if (_mistakes.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text("${_mistakes.length} Erros salvos para análise.", style: const TextStyle(color: Colors.redAccent, fontSize: 10)),
            ]
          ]),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryBrandColor, foregroundColor: Colors.white),
                onPressed: () { Navigator.pop(ctx); Navigator.pop(context); },
                child: const Text("VOLTAR PARA ACADEMIA", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- CORES DINÂMICAS DA SESSÃO ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBrandColor = Theme.of(context).primaryColor;
    
    final bgColor = isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6);
    final cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

    final q = widget.module.questions[_currentIdx];
    
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        title: Text("Questão ${_currentIdx + 1}/${widget.module.questions.length}", style: TextStyle(color: Colors.grey[500], fontSize: 14)), 
        centerTitle: true, 
        automaticallyImplyLeading: false
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(value: (_currentIdx + 1) / widget.module.questions.length, color: widget.module.color, backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300], minHeight: 8),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
              child: Text(q['q'], textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const Spacer(),
            ... (q['options'] as List).map((opt) {
              
              // Lógica de cores dos botões
              Color btnColor = isDark ? const Color(0xFF374151) : Colors.white; // Botão padrão escuro ou branco
              Color txtColor = textColor;
              Color borderColor = isDark ? Colors.transparent : Colors.grey[300]!;
              
              if (_answered) {
                if (opt == q['a']) {
                  btnColor = Colors.green; 
                  txtColor = Colors.white;
                  borderColor = Colors.green;
                } else if (opt == _selectedOption) {
                  btnColor = Colors.redAccent; 
                  txtColor = Colors.white;
                  borderColor = Colors.redAccent;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: btnColor, 
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: borderColor, width: 2))
                    ),
                    onPressed: () => _checkAnswer(opt),
                    child: Text(opt, style: TextStyle(color: txtColor, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}