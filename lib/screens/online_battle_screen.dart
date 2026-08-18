import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import 'dart:async';
import 'package:flutter_animate/flutter_animate.dart'; 
import 'package:avatar_glow/avatar_glow.dart'; 

import '../data/game_data.dart'; 
import '../data/battle_questions.dart'; 
import '../utils/audio_manager.dart'; 

class OnlineBattleScreen extends StatefulWidget {
  final String roomId;
  const OnlineBattleScreen({super.key, required this.roomId});

  @override
  State<OnlineBattleScreen> createState() => _OnlineBattleScreenState();
}

class _OnlineBattleScreenState extends State<OnlineBattleScreen> with TickerProviderStateMixin {
  final user = FirebaseAuth.instance.currentUser;
  
  bool _isGameOverProcessed = false;
  bool _isExiting = false;
  bool _showPresentation = true;
  late List<Question> _battleQuestions; 

  // --- LISTA DE ÍCONES ---
  final List<Map<String, dynamic>> _iconsList = [
    {'id': 0, 'icon': Icons.person, 'color': Colors.blue}, 
    {'id': 2, 'icon': Icons.pets, 'color': Colors.orange},
    {'id': 8, 'icon': Icons.diamond, 'color': Colors.blue}, 
    {'id': 10, 'icon': Icons.vpn_key, 'color': Colors.teal},
    {'id': 3, 'icon': Icons.menu_book, 'color': Colors.indigo},
    {'id': 6, 'icon': Icons.security, 'color': Colors.blueGrey},
    {'id': 17, 'icon': Icons.favorite, 'color': Colors.redAccent},
    {'id': 15, 'icon': Icons.face, 'color': Colors.pink}, 
    {'id': 5, 'icon': Icons.smart_toy, 'color': Colors.purple},
    {'id': 7, 'icon': Icons.psychology, 'color': Colors.deepPurple},
    {'id': 12, 'icon': Icons.visibility_off, 'color': Colors.brown},
    {'id': 14, 'icon': Icons.workspace_premium, 'color': Colors.amber},
    {'id': 16, 'icon': Icons.local_florist, 'color': Colors.green},
    {'id': 18, 'icon': Icons.auto_awesome, 'color': Colors.cyan},
    {'id': 19, 'icon': Icons.stars, 'color': Colors.yellow[800]},
    {'id': 1, 'icon': Icons.sentiment_very_satisfied, 'color': Colors.amber}, 
    {'id': 4, 'icon': Icons.rocket_launch, 'color': Colors.orange},
    {'id': 9, 'icon': Icons.whatshot, 'color': Colors.deepOrange},
    {'id': 11, 'icon': Icons.military_tech, 'color': Colors.grey},
    {'id': 13, 'icon': Icons.emoji_events, 'color': Colors.amber}, 
  ];

  @override
  void initState() {
    super.initState();
    _loadAndShuffleQuestions();
  }

  Color _getColor(int id) => _iconsList.firstWhere((e) => e['id'] == id, orElse: () => _iconsList[0])['color'];
  IconData _getIcon(int id) => _iconsList.firstWhere((e) => e['id'] == id, orElse: () => _iconsList[0])['icon'];

  void _loadAndShuffleQuestions() {
    int seed = widget.roomId.hashCode;
    Random rnd = Random(seed);

    _battleQuestions = allBattleQuestions.map((data) {
      List<String> options = List<String>.from(data['opts']);
      String answer = data['a'];
      options.shuffle(rnd); 
      int correctIndex = options.indexOf(answer);
      if (correctIndex == -1) { options[0] = answer; correctIndex = 0; }
      return Question(text: data['q'], options: options, correctIndex: correctIndex, feedback: "Dificuldade: ${data['d']}");
    }).toList();

    _battleQuestions.shuffle(rnd);
    if (_battleQuestions.isEmpty) {
      _battleQuestions.add(Question(text: "Carregando sistema...", options: ["Ok"], correctIndex: 0, feedback: "Sistema"));
    }
  }

  Future<void> _handleAnswer(bool isCorrect, bool amIPlayer1, int currentQIndex) async {
    if (_isExiting) return;

    final battleRef = FirebaseFirestore.instance.collection('battles').doc(widget.roomId);
    int damageToEnemy = 15;
    int selfDamage = 10;
    int nextQuestionIndex = currentQIndex + 1;
    if (nextQuestionIndex >= _battleQuestions.length) nextQuestionIndex = 0; 

    if (isCorrect) {
      AudioManager.playWin(); 
      await battleRef.update({
        amIPlayer1 ? 'p2_hp' : 'p1_hp': FieldValue.increment(-damageToEnemy),
        'current_question_index': nextQuestionIndex 
      });
    } else {
      AudioManager.playWrong();
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ERROU! -10 HP"), backgroundColor: Colors.red, duration: Duration(milliseconds: 600)));
      await battleRef.update({
        amIPlayer1 ? 'p1_hp' : 'p2_hp': FieldValue.increment(-selfDamage),
        'current_question_index': nextQuestionIndex 
      });
    }
  }

  Future<void> _processEndGame(bool iWon, bool isRanked) async {
    if (_isGameOverProcessed || _isExiting) return;
    setState(() { _isGameOverProcessed = true; });

    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user!.uid);
      
      if (isRanked) {
        if (iWon) {
          AudioManager.playWin();
          await userRef.set({
            'xp': FieldValue.increment(100), 
            'coins': FieldValue.increment(50), 
            'ranking_points': FieldValue.increment(25), 
            'wins': FieldValue.increment(1), 
            'last_battle_date': FieldValue.serverTimestamp()
          }, SetOptions(merge: true));
        } else {
          AudioManager.playWrong();
          await userRef.set({
            'xp': FieldValue.increment(20), 
            'ranking_points': FieldValue.increment(-15), 
            'last_battle_date': FieldValue.serverTimestamp()
          }, SetOptions(merge: true));
        }
      } else {
        if (iWon) { AudioManager.playWin(); } else { AudioManager.playWrong(); }
      }

      await FirebaseFirestore.instance.collection('battles').doc(widget.roomId).update({'winner_id': iWon ? user!.uid : 'opponent', 'status': 'finished'});
    } catch (e) {
      debugPrint("ERRO: $e");
    }
  }

  Future<void> _cancelAndExit() async {
    setState(() { _isExiting = true; });
    try { await FirebaseFirestore.instance.collection('battles').doc(widget.roomId).delete(); } catch (e) { debugPrint(e.toString()); }
    if(mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // --- DETECÇÃO DE TEMA ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Cores Adaptativas
    final bgColor = isDark ? Colors.black : const Color(0xFFF1F5F9);
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final secondaryTextColor = isDark ? Colors.white70 : Colors.grey[600];
    final techFrameColor = isDark ? Colors.black26 : Colors.white.withOpacity(0.8);
    
    if (_isExiting) return Scaffold(backgroundColor: bgColor, body: const Center(child: CircularProgressIndicator()));

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('battles').doc(widget.roomId).snapshots(),
      builder: (context, snapshot) {
        
        if (snapshot.connectionState == ConnectionState.waiting) return _TechBackground(isDark: isDark, child: const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)));

        if (!snapshot.hasData || !snapshot.data!.exists) {
           WidgetsBinding.instance.addPostFrameCallback((_) { if(mounted && !_isExiting) { Navigator.of(context).pop(); } });
           return Scaffold(backgroundColor: bgColor);
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;
        String status = data['status'];
        bool isRanked = data['is_ranked'] ?? true; 

        bool amIPlayer1 = (user!.uid == data['player1_id']);
        
        // DADOS
        int myHp = amIPlayer1 ? (data['p1_hp'] ?? 100) : (data['p2_hp'] ?? 100);
        String myName = amIPlayer1 ? (data['player1_name'] ?? 'Eu') : (data['player2_name'] ?? 'Eu');
        int myAvatarId = amIPlayer1 ? (data['player1_avatar'] ?? 0) : (data['player2_avatar'] ?? 0);
        String myTitle = amIPlayer1 ? (data['player1_title'] ?? 'Iniciado') : (data['player2_title'] ?? 'Iniciado');
        String myGrade = amIPlayer1 ? (data['player1_grade'] ?? 'Turma A') : (data['player2_grade'] ?? 'Turma A');

        String enemyName = amIPlayer1 ? (data['player2_name'] ?? 'Rival') : (data['player1_name'] ?? 'Rival');
        int enemyAvatarId = amIPlayer1 ? (data['player2_avatar'] ?? 0) : (data['player1_avatar'] ?? 0);
        int enemyHp = amIPlayer1 ? (data['p2_hp'] ?? 100) : (data['p1_hp'] ?? 100);
        String enemyTitle = amIPlayer1 ? (data['player2_title'] ?? 'Desafiante') : (data['player1_title'] ?? 'Desafiante');
        String enemyGrade = amIPlayer1 ? (data['player2_grade'] ?? 'Turma B') : (data['player1_grade'] ?? 'Turma B');

        // --- TELA DE ESPERA ---
        if (status == 'waiting' || status == 'pending_invite') {
          Color mainColor = isRanked ? (isDark ? Colors.cyanAccent : Colors.cyan[700]!) : (isDark ? Colors.greenAccent : Colors.green[700]!);
          String statusText = isRanked ? "BUSCANDO RIVAL..." : "AGUARDANDO AMIGO...";
          
          return Scaffold(
            body: _TechBackground(
              isDark: isDark,
              child: Stack(
                alignment: Alignment.center,
                children: [
                   Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(statusText, style: TextStyle(color: mainColor, fontSize: 16, letterSpacing: 3, fontWeight: FontWeight.bold)).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1500.ms, color: isDark ? Colors.white : Colors.grey[400]),
                        const SizedBox(height: 40),
                        
                        AvatarGlow(
                          glowColor: mainColor, 
                          duration: const Duration(seconds: 2), 
                          repeat: true, 
                          child: Material(
                            elevation: 8.0, 
                            shape: const CircleBorder(), 
                            child: CircleAvatar(
                              backgroundColor: isDark ? Colors.grey[900] : Colors.white, 
                              radius: 50.0, 
                              child: Icon(_getIcon(myAvatarId), size: 50, color: _getColor(myAvatarId))
                            )
                          )
                        ),
                        
                        const SizedBox(height: 40),
                        
                        _TechHudFrame(
                          color: mainColor, 
                          bgColor: techFrameColor,
                          child: Column(
                            children: [
                                Text(myName.toUpperCase(), style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 1.5)), 
                                const SizedBox(height: 8), 
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), 
                                  decoration: BoxDecoration(
                                    color: mainColor.withOpacity(0.2), 
                                    borderRadius: BorderRadius.circular(10), 
                                    border: Border.all(color: mainColor.withOpacity(0.5))
                                  ), 
                                  child: Text(myTitle.toUpperCase(), style: TextStyle(color: mainColor, fontSize: 10, fontWeight: FontWeight.bold))
                                )
                            ]
                          )
                        ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: -5, end: 5, duration: 2000.ms, curve: Curves.easeInOut),
                        
                        const SizedBox(height: 30),
                        Text(isRanked ? "Varrendo setor..." : "Esperando conexão...", style: TextStyle(color: secondaryTextColor, fontSize: 12, fontStyle: FontStyle.italic)),
                      ],
                    ),
                   ),
                   Positioned(bottom: 30, left: 30, right: 30, child: _TechButton(label: "ABORTAR MISSÃO", color: Colors.redAccent, onPressed: _cancelAndExit, icon: Icons.close))
                ],
              ),
            ),
          );
        }

        // --- APRESENTAÇÃO VS ---
        if (_showPresentation) {
             WidgetsBinding.instance.addPostFrameCallback((_) {
                 Future.delayed(const Duration(seconds: 4), () {
                    if (mounted && _showPresentation) setState(() { _showPresentation = false; });
                 });
             });

             return Scaffold(
               backgroundColor: isDark ? Colors.black : Colors.grey[200],
               body: Stack(
                 fit: StackFit.expand,
                 children: [
                   Container(
                     decoration: BoxDecoration(
                       gradient: LinearGradient(
                         begin: Alignment.topLeft, 
                         end: Alignment.bottomRight, 
                         colors: isDark 
                           ? [const Color(0xFF0F172A), const Color(0xFF2E1065)] 
                           : [const Color(0xFFF1F5F9), const Color(0xFFCBD5E1)]
                       )
                     )
                   ),
                   Center(child: Container(width: 2, height: double.infinity, color: (isDark ? Colors.white : Colors.black).withOpacity(0.1)).animate().shimmer()),
                   Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceAround,
                         children: [
                           _buildVsPlayerCard(
                             avatarId: myAvatarId,
                             name: myName,
                             title: myTitle,
                             grade: myGrade,
                             color: Colors.cyanAccent,
                             iconsList: _iconsList,
                             isDark: isDark
                           ).animate().slideX(begin: -1.2, end: 0, duration: 800.ms, curve: Curves.easeOutBack),

                           _buildVsPlayerCard(
                             avatarId: enemyAvatarId,
                             name: enemyName,
                             title: enemyTitle,
                             grade: enemyGrade,
                             color: Colors.redAccent,
                             iconsList: _iconsList,
                             isDark: isDark
                           ).animate().slideX(begin: 1.2, end: 0, duration: 800.ms, curve: Curves.easeOutBack),
                         ],
                       ),
                     ],
                   ),

                   Center(
                     child: Text("VS", 
                       style: TextStyle(
                         color: isDark ? Colors.white : Colors.black87, 
                         fontSize: 100, 
                         fontWeight: FontWeight.w900, 
                         fontStyle: FontStyle.italic,
                         shadows: [
                           Shadow(color: Colors.cyanAccent.withOpacity(0.8), blurRadius: 20, offset: const Offset(-2, 2)),
                           Shadow(color: Colors.redAccent.withOpacity(0.8), blurRadius: 20, offset: const Offset(2, -2))
                         ]
                       )
                     )
                     .animate(onPlay: (c) => c.repeat(reverse: true))
                     .scale(begin: const Offset(1.0, 1.0), end: const Offset(1.15, 1.15), duration: 600.ms) 
                     .then()
                     .shimmer(duration: 1200.ms, color: isDark ? Colors.white : Colors.grey[400]),
                   ),
                   
                   Positioned(
                     bottom: 50, left: 0, right: 0,
                     child: Center(
                       child: Text("PREPARE-SE PARA O DUELO!", style: TextStyle(color: secondaryTextColor, letterSpacing: 3, fontWeight: FontWeight.bold))
                        .animate().fadeIn(delay: 1.seconds)
                     ),
                   )
                 ],
               ),
             );
        }

        // --- FIM DE JOGO ---
        if (myHp <= 0 || enemyHp <= 0) {
           bool iWon = myHp > 0;
          if (!_isGameOverProcessed) { WidgetsBinding.instance.addPostFrameCallback((_) { _processEndGame(iWon, isRanked); }); }
          Color resultColor = iWon ? Colors.amber : Colors.redAccent;
          return Scaffold(
            body: _TechBackground(
              isDark: isDark,
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20), padding: const EdgeInsets.all(30), 
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black.withOpacity(0.9) : Colors.white.withOpacity(0.9), 
                    borderRadius: BorderRadius.circular(20), 
                    border: Border.all(color: resultColor, width: 2), 
                    boxShadow: [BoxShadow(color: resultColor.withOpacity(0.4), blurRadius: 30)]
                  ), 
                  child: Column(
                    mainAxisSize: MainAxisSize.min, 
                    children: [
                      Icon(iWon ? Icons.emoji_events : Icons.sports_esports, size: 80, color: resultColor).animate().scale(duration: 500.ms, curve: Curves.elasticOut), 
                      const SizedBox(height: 20), 
                      Text(iWon ? "VITÓRIA!" : "FIM DE JOGO", style: TextStyle(color: resultColor, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2)).animate().fadeIn(delay: 200.ms), 
                      const SizedBox(height: 10), 
                      Text(isRanked ? (iWon ? "Recompensas obtidas:" : "Recompensas parciais:") : "Partida Amistosa (Sem Rank)", style: TextStyle(color: secondaryTextColor)), 
                      const SizedBox(height: 30), 
                      if (isRanked) 
                        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildStatBox("XP", iWon ? "+100" : "+20", Icons.flash_on, Colors.cyanAccent, isDark), _buildStatBox("COINS", iWon ? "+50" : "+0", Icons.monetization_on, Colors.amberAccent, isDark), _buildStatBox("RANK", iWon ? "+25" : "-15", Icons.military_tech, iWon ? Colors.greenAccent : Colors.redAccent, isDark)]).animate().slideY(begin: 0.2, end: 0, delay: 300.ms, curve: Curves.easeOut) 
                      else 
                        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.black12, borderRadius: BorderRadius.circular(10)), child: Text("Treino concluído! Nenhum ponto foi alterado.", style: TextStyle(color: secondaryTextColor))), 
                      const SizedBox(height: 40), 
                      _TechButton(label: "CONTINUAR", color: resultColor, onPressed: () => Navigator.pop(context), textColor: Colors.black)
                    ]
                  )
                )
              )
            )
          );
        }

        // --- ARENA ---
        int qIndex = data['current_question_index'] ?? 0;
        if (qIndex >= _battleQuestions.length) qIndex = 0;
        Question currentQuestion = _battleQuestions[qIndex];
        
        return Scaffold(
          body: _TechBackground(
            isDark: isDark,
            child: Padding(
              padding: const EdgeInsets.all(20), 
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: isDark ? Colors.black54 : Colors.white70, borderRadius: BorderRadius.circular(20)), child: Row(children: [Icon(Icons.circle, color: isRanked ? Colors.red : Colors.green, size: 10), const SizedBox(width: 5), Text(isRanked ? "RANKED" : "AMISTOSO", style: TextStyle(color: textColor, fontSize: 10))])), Text("QUESTÃO ${qIndex + 1}", style: TextStyle(color: secondaryTextColor, fontWeight: FontWeight.bold))]), 
                  const SizedBox(height: 20), 
                  _AnimatedHealthBar(label: "VOCÊ", hp: myHp, isMe: true, isDark: isDark), 
                  const SizedBox(height: 10), 
                  _AnimatedHealthBar(label: enemyName.toUpperCase(), hp: enemyHp, isMe: false, isDark: isDark), 
                  const Spacer(), 
                  Container(width: double.infinity, padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B).withOpacity(0.9) : Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20), border: Border.all(color: (isDark ? Colors.cyanAccent : Colors.blueAccent).withOpacity(0.3)), boxShadow: [BoxShadow(color: (isDark ? Colors.cyanAccent : Colors.blueAccent).withOpacity(0.1), blurRadius: 15)]), child: Column(children: [Text(currentQuestion.text, textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold, height: 1.3))])).animate(key: ValueKey(qIndex)).fadeIn().slideY(begin: 0.1, end: 0), 
                  const Spacer(), 
                  ...List.generate(currentQuestion.options.length, (index) { return Padding(padding: const EdgeInsets.only(bottom: 12), child: SizedBox(width: double.infinity, height: 60, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white, foregroundColor: textColor, elevation: 0, side: BorderSide(color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: () { bool isCorrect = (index == currentQuestion.correctIndex); _handleAnswer(isCorrect, amIPlayer1, qIndex); }, child: Text(currentQuestion.options[index], style: const TextStyle(fontSize: 16))))).animate().slideX(delay: (100 * index).ms); }), 
                  const SizedBox(height: 10), 
                  TextButton(onPressed: () => Navigator.pop(context), child: Text("ABORTAR MISSÃO", style: TextStyle(color: secondaryTextColor, fontSize: 12)))
                ]
              )
            ),
          )
        );
      },
    );
  }
}

// --- WIDGETS VISUAIS ADAPTATIVOS ---

class _TechBackground extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _TechBackground({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark 
            ? [const Color(0xFF0F172A), const Color(0xFF1E1B4B), const Color(0xFF312E81)]
            : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0), const Color(0xFFCBD5E1)],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}

Widget _buildVsPlayerCard({
  required int avatarId,
  required String name,
  required String title,
  required String grade,
  required Color color,
  required List<Map<String, dynamic>> iconsList,
  required bool isDark,
}) {
  var iconData = iconsList.firstWhere((e) => e['id'] == avatarId, orElse: () => iconsList[0]);
  IconData icon = iconData['icon'];
  
  // Cores ajustadas para modo claro
  Color textColor = isDark ? color : (color == Colors.cyanAccent ? Colors.blue[700]! : Colors.red[700]!);
  Color glowColor = isDark ? color : (color == Colors.cyanAccent ? Colors.cyan : Colors.redAccent);
  
  return Column(
    children: [
      AvatarGlow(
        glowColor: glowColor,
        duration: const Duration(seconds: 2),
        repeat: true,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: textColor, width: 3),
            boxShadow: [BoxShadow(color: glowColor.withOpacity(0.5), blurRadius: 20, spreadRadius: 2)]
          ),
          child: CircleAvatar(
            radius: 50,
            backgroundColor: isDark ? Colors.black : Colors.white,
            child: Icon(icon, size: 60, color: textColor),
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text(name.toUpperCase(), style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.2, shadows: [Shadow(color: glowColor.withOpacity(0.5), blurRadius: 10)])),
      const SizedBox(height: 10),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _VsBadge(text: title, color: textColor, icon: Icons.military_tech),
          const SizedBox(width: 5),
          _VsBadge(text: grade, color: isDark ? Colors.white : Colors.black87, backgroundColor: isDark ? Colors.white10 : Colors.black12, icon: Icons.school),
        ],
      )
    ],
  );
}

class _VsBadge extends StatelessWidget {
  final String text; final Color color; final Color? backgroundColor; final IconData icon;
  const _VsBadge({required this.text, required this.color, required this.icon, this.backgroundColor});
  @override Widget build(BuildContext context) { return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: backgroundColor ?? color.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.6), width: 1)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 12, color: color), const SizedBox(width: 5), Text(text.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold))])); }
}

class _TechHudFrame extends StatelessWidget {
  final Widget child; final Color color; final Color bgColor;
  const _TechHudFrame({required this.child, required this.color, required this.bgColor});
  
  @override 
  Widget build(BuildContext context) { 
    return Container(
      padding: const EdgeInsets.all(25), 
      decoration: BoxDecoration(
        color: bgColor, 
        border: Border.symmetric(horizontal: BorderSide(color: color.withOpacity(0.5), width: 2))
      ), 
      child: Stack(
        alignment: Alignment.center, 
        children: [
          Positioned(top: -5, left: -5, child: Icon(Icons.crop_free, color: color)), 
          Positioned(bottom: -5, right: -5, child: Transform.rotate(angle: pi, child: Icon(Icons.crop_free, color: color))), 
          child
        ]
      )
    ); 
  }
}

class _TechButton extends StatelessWidget {
  final String label; final Color color; final VoidCallback onPressed; final IconData? icon; final Color textColor;
  const _TechButton({required this.label, required this.color, required this.onPressed, this.icon, this.textColor = Colors.white});
  @override Widget build(BuildContext context) { return SizedBox(width: double.infinity, height: 55, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: color.withOpacity(0.2), foregroundColor: textColor, side: BorderSide(color: color, width: 2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 10, shadowColor: color.withOpacity(0.4)), onPressed: onPressed, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [if (icon != null) Icon(icon, color: textColor), if (icon != null) const SizedBox(width: 10), Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor, letterSpacing: 1.2))]))); }
}

Widget _buildStatBox(String label, String value, IconData icon, Color color, bool isDark) {
  Color finalColor = isDark ? color : (color == Colors.cyanAccent ? Colors.blue[800]! : (color == Colors.greenAccent ? Colors.green[800]! : (color == Colors.amberAccent ? Colors.orange[800]! : color)));
  
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
    decoration: BoxDecoration(
      color: isDark ? Colors.black38 : Colors.white70,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: finalColor.withOpacity(0.3))
    ),
    child: Column(
      children: [
        Icon(icon, color: finalColor, size: 24),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 10)),
      ],
    ),
  );
}

class _AnimatedHealthBar extends StatelessWidget {
  final String label; final int hp; final bool isMe; final bool isDark;
  const _AnimatedHealthBar({required this.label, required this.hp, required this.isMe, required this.isDark});
  @override Widget build(BuildContext context) { 
    Color barColor = hp > 50 ? (isMe ? (isDark ? Colors.greenAccent : Colors.green) : (isDark ? Colors.orangeAccent : Colors.orange)) : Colors.redAccent; 
    double percent = (hp / 100).clamp(0.0, 1.0); 
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [Icon(isMe ? Icons.shield : Icons.gavel, color: barColor, size: 14), const SizedBox(width: 5), Text(label, style: TextStyle(color: isDark ? Colors.white.withOpacity(0.9) : Colors.black87, fontWeight: FontWeight.bold, fontSize: 12))]),
        Text("$hp%", style: TextStyle(color: barColor, fontWeight: FontWeight.w900, fontSize: 14))
      ]), 
      const SizedBox(height: 5), 
      Container(height: 12, width: double.infinity, decoration: BoxDecoration(color: isDark ? Colors.black54 : Colors.grey[300], borderRadius: BorderRadius.circular(6), border: Border.all(color: isDark ? Colors.white10 : Colors.grey[400]!)), child: Stack(children: [AnimatedFractionallySizedBox(duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic, widthFactor: percent, child: Container(decoration: BoxDecoration(color: barColor, borderRadius: BorderRadius.circular(5), boxShadow: [BoxShadow(color: barColor, blurRadius: 5)]))) ]))
    ]); 
  }
}