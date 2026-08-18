import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/game_data.dart';
import '../utils/audio_manager.dart';
import '../widgets/daily_quests_widget.dart';

class MissionScreen extends StatefulWidget {
  final String levelId;
  const MissionScreen({super.key, required this.levelId});

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  late GameLevel level;
  List<Question> questions = [];
  int currentQuestionIndex = 0;
  int lives = 3; 
  bool isGameOver = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _prepareMission();
  }

  int _findCorrectIndex(List<dynamic> options, String answer) {
    String cleanAnswer = answer.trim().toLowerCase();
    for (int i = 0; i < options.length; i++) {
      if (options[i].toString().trim().toLowerCase() == cleanAnswer) {
        return i;
      }
    }
    return 0; 
  }

  Future<void> _prepareMission() async {
    level = GameData.levels.firstWhere(
      (lvl) => lvl.id == widget.levelId, 
      orElse: () => GameData.levels[0]
    );

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser?.uid)
          .get();
      
      String classId = userDoc.data()?['class_id'] ?? 'geral';

      final customDoc = await FirebaseFirestore.instance
          .collection('classes')
          .doc(classId)
          .collection('custom_missions')
          .doc(widget.levelId)
          .get();

      if (customDoc.exists) {
        var custom = customDoc.data()!;
        if (custom['questions'] != null && (custom['questions'] as List).isNotEmpty) {
          List<dynamic> rawQuestions = custom['questions'];
          questions = rawQuestions.map((q) {
            List<String> opts = List<String>.from(q['options'] ?? ["Yes", "No"]);
            String ans = q['answer'] ?? opts[0];
            return Question(
              text: q['question'] ?? "...",
              options: opts,
              correctIndex: _findCorrectIndex(opts, ans),
              feedback: "Resposta: $ans",
            );
          }).toList();
        } else {
          List<String> opts = List<String>.from(custom['options'] ?? level.battleOptions);
          String ans = custom['answer'] ?? level.correctAnswer;
          questions = [
            Question(
              text: custom['question'] ?? level.battleQuestion,
              options: opts,
              correctIndex: _findCorrectIndex(opts, ans),
              feedback: "Incorreto!",
            )
          ];
        }
      } else {
        questions = GameData.getQuestionsForLevel(widget.levelId).map((q) {
            int safeIndex = q.correctIndex;
            if (safeIndex < 0 || safeIndex >= q.options.length) safeIndex = 0;
            return Question(text: q.text, options: q.options, correctIndex: safeIndex, feedback: q.feedback);
        }).toList();
      }
    } catch (e) {
      debugPrint("Erro ao carregar missão: $e");
      questions = GameData.getQuestionsForLevel(widget.levelId);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _handleAnswer(int selectedIndex) {
    if (isGameOver) return;

    bool isCorrect = selectedIndex == questions[currentQuestionIndex].correctIndex;

    if (isCorrect) {
      AudioManager.playCorrect();
      DailyQuestsWidget.updateQuestProgress('questions');

      if (currentQuestionIndex < questions.length - 1) {
        setState(() => currentQuestionIndex++);
      } else {
        _finishGame(true);
      }
    } else {
      AudioManager.playWrong();
      setState(() {
        lives--;
        if (lives <= 0) _finishGame(false);
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Errado! Tente novamente."),
        backgroundColor: Colors.redAccent,
        duration: Duration(milliseconds: 1000),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _finishGame(bool victory) async {
    isGameOver = true;
    bool alreadyClaimed = false;

    if (victory) {
      AudioManager.playWin();
      alreadyClaimed = await _updateUserProgress(); 
      DailyQuestsWidget.updateQuestProgress('lesson');
    }

    if (!mounted) return;

    // --- CORES FORÇADAS PARA O DIALOG ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1F2937) : Colors.white;
    final dialogText = isDark ? Colors.white : Colors.black;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: dialogBg,
        surfaceTintColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), 
        ),
        title: Column(
          children: [
            Icon(victory ? Icons.verified : Icons.error_outline, size: 60, color: victory ? Colors.green : Colors.red),
            const SizedBox(height: 10),
            Text(
              victory ? "MISSÃO CUMPRIDA!" : "FALHA NA MISSÃO", 
              textAlign: TextAlign.center, 
              style: TextStyle(color: victory ? Colors.green : Colors.red, fontWeight: FontWeight.w900, fontSize: 18)
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (victory) ...[
              if (!alreadyClaimed) ...[
                Text("Você dominou este conteúdo!", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.bolt, color: Colors.amber),
                    Text(" +${50 + (lives * 20)} XP", style: TextStyle(color: dialogText, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(width: 15),
                    const Icon(Icons.inventory_2, color: Colors.blue),
                    Text(" +1 BAÚ", style: TextStyle(color: dialogText, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ] else ...[
                Text("REVISÃO CONCLUÍDA", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text("Você já coletou os prêmios desta aula.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.bolt, color: Colors.amber, size: 16),
                    Text(" +10 XP (Treino)", style: TextStyle(color: dialogText, fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
              ]
            ] else 
              Text("Suas vidas acabaram.\nRevise o conteúdo e tente novamente.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500])),
          ],
        ),
        actions: [
          Center(
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: victory ? Theme.of(context).primaryColor : Colors.grey[800], 
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                onPressed: () {
                  Navigator.pop(context); 
                  Navigator.pop(context); 
                },
                child: const Text("CONTINUAR", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<bool> _updateUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    
    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    bool alreadyClaimed = false;

    try {
      final userData = (await userRef.get()).data() as Map<String, dynamic>;
      String classId = userData['class_id'] ?? 'geral';
      
      final missionDoc = await FirebaseFirestore.instance
          .collection('classes').doc(classId)
          .collection('custom_missions').doc(widget.levelId).get();

      String currentRewardVersion = missionDoc.data()?['reward_version'] ?? "1";
      Map claimedRewards = userData['claimed_mission_rewards'] ?? {};

      if (claimedRewards[widget.levelId] == currentRewardVersion) {
        alreadyClaimed = true;
      }

      int xpGained = alreadyClaimed ? 10 : 50 + (lives * 20);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userRef);
        if (snapshot.exists) {
          Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
          
          Map<String, dynamic> updates = {
            'xp': (data['xp'] ?? 0) + xpGained,
            'completed_units': FieldValue.arrayUnion([widget.levelId]),
          };

          if (!alreadyClaimed) {
            updates['coins'] = (data['coins'] ?? 0) + 20;
            updates['chests'] = (data['chests'] ?? 0) + 1;
            updates['wins'] = (data['wins'] ?? 0) + 1;
            updates['claimed_mission_rewards.${widget.levelId}'] = currentRewardVersion;
          }

          transaction.update(userRef, updates);
        }
      });
    } catch (e) {
      debugPrint("Erro ao salvar progresso: $e");
    }
    return alreadyClaimed;
  }

  @override
  Widget build(BuildContext context) {
    // --- CORES MANUALMENTE FORÇADAS (A SOLUÇÃO DEFINITIVA) ---
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Se for escuro, usa Cinza Quase Preto (0xFF111827). Se claro, Cinza Gelo (0xFFF0F2F5).
    final bgColor = isDark ? const Color(0xFF111827) : const Color(0xFFF0F2F5);
    
    // Se for escuro, o card é Cinza Chumbo (0xFF1F2937). Se claro, Branco.
    final cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    
    // Texto: Branco no escuro, Preto no claro.
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);
    
    final primaryColor = Theme.of(context).primaryColor;

    // CORRIGI AQUI: Antes estava Colors.white fixo no Scaffold de Loading
    if (isLoading) return Scaffold(backgroundColor: bgColor, body: Center(child: CircularProgressIndicator(color: primaryColor)));
    
    if (questions.isEmpty) return Scaffold(backgroundColor: bgColor, body: Center(child: Text("Erro ao carregar conteúdo.", style: TextStyle(color: textColor))));

    final question = questions[currentQuestionIndex];
    double progress = questions.isNotEmpty ? (currentQuestionIndex + 1) / questions.length : 0;

    return Scaffold(
      backgroundColor: bgColor, // Usa a cor forçada
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) => Icon(
            index < lives ? Icons.favorite : Icons.favorite_border, 
            color: Colors.redAccent, 
            size: 28
          )),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // BARRA DE PROGRESSO
            ClipRRect(
              borderRadius: BorderRadius.circular(10), 
              child: LinearProgressIndicator(
                value: progress, 
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300], 
                color: primaryColor, 
                minHeight: 8
              )
            ),
            const Spacer(),
            
            // CARD DA PERGUNTA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: cardColor, // Usa a cor forçada
                borderRadius: BorderRadius.circular(20), 
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))]
              ),
              child: Text(
                question.text, 
                style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold, height: 1.3), 
                textAlign: TextAlign.center
              ),
            ).animate(key: ValueKey(currentQuestionIndex)).fade(duration: 400.ms).slideY(begin: 0.1, end: 0),
            
            const Spacer(),
            
            // OPÇÕES
            ...List.generate(question.options.length, (index) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 15),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    // CORRIGIDO: Se escuro, usa cinza escuro no fundo do botão também
                    backgroundColor: isDark ? const Color(0xFF374151) : Colors.white, 
                    foregroundColor: textColor, 
                    padding: const EdgeInsets.symmetric(vertical: 20), 
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15), 
                        side: BorderSide(color: isDark ? Colors.transparent : Colors.grey[300]!)
                    ), 
                    elevation: 0
                  ),
                  onPressed: () => _handleAnswer(index),
                  child: Text(question.options[index], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              );
            }),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}