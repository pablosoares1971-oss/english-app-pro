import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/audio_manager.dart';
import '../data/battle_questions.dart'; 
import '../widgets/daily_quests_widget.dart';

class BattleScreen extends StatefulWidget {
  final String userLevel;
  final String? rivalName;
  final int? rivalAvatarId;

  // Construtor flexível: Se não passar rival, ele cria um Bot
  const BattleScreen({
    super.key, 
    this.userLevel = "1", // Valor padrão para evitar erro
    this.rivalName, 
    this.rivalAvatarId
  });

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

enum BattleState { searching, found, fighting, victory, defeat }

class _BattleScreenState extends State<BattleScreen> with TickerProviderStateMixin {
  BattleState _currentState = BattleState.searching;
  
  double _userHealth = 100;
  double _enemyHealth = 100;
  final int _maxHealth = 100;
  
  Timer? _gameTimer;
  int _timeLeft = 15;
  final int _maxTime = 15;

  List<Map<String, dynamic>> _matchQuestions = [];
  int _currentQuestionIndex = 0;
  
  int _initialElo = 1000;
  final int _xpGained = 20;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  late String _displayRivalName;
  late IconData _displayRivalIcon;

  // --- PALETA DE CORES (Pega do Tema Global) ---
  Color _enemyColor = const Color(0xFFEF4444); // Vermelho para o Inimigo

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    
    _displayRivalName = widget.rivalName ?? "BOT DE TREINO";
    
    // Lista de avatares possíveis
    List<IconData> icons = [
      Icons.person, Icons.face, Icons.sentiment_very_satisfied, Icons.pets, 
      Icons.rocket_launch, Icons.smart_toy, Icons.security, Icons.vpn_key, 
      Icons.military_tech, Icons.visibility_off
    ]; 
    
    if (widget.rivalAvatarId != null && widget.rivalAvatarId! < icons.length) {
      _displayRivalIcon = icons[widget.rivalAvatarId!];
    } else {
      _displayRivalIcon = Icons.smart_toy; // Ícone de robô se for Bot
    }

    // Configura a animação de tremor
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _shakeAnimation = Tween<double>(begin: 0, end: 10).chain(CurveTween(curve: Curves.elasticIn)).animate(_shakeController);
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          _initialElo = doc.data()?['elo'] ?? 1000;
        });
      }
    }
    _loadQuestionsBasedOnElo();
    _startMatchmaking();
  }

  void _loadQuestionsBasedOnElo() {
    // Carrega perguntas. Se não tiver lista global, usa uma de fallback segura
    List<Map<String, dynamic>> pool = [];
    try {
        pool = List.from(allBattleQuestions); // Tenta carregar do arquivo externo
    } catch (e) {
        // Fallback se o arquivo battle_questions.dart estiver vazio ou com erro
        pool = [
            {'q': 'Hello', 'a': 'Olá', 'opts': ['Olá', 'Tchau', 'Sim', 'Não'], 'd': 1},
            {'q': 'Red', 'a': 'Vermelho', 'opts': ['Azul', 'Vermelho', 'Verde', 'Preto'], 'd': 1},
        ];
    }

    pool.shuffle();
    
    // Prepara as perguntas embaralhando as opções
    List<Map<String, dynamic>> shuffledQuestions = pool.take(20).map((q) {
      var questionCopy = Map<String, dynamic>.from(q);
      List<String> options = List<String>.from(questionCopy['opts']);
      options.shuffle(); 
      questionCopy['opts'] = options;
      return questionCopy;
    }).toList();

    setState(() {
      _matchQuestions = shuffledQuestions;
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _startMatchmaking() async {
    // Simula tempo de busca
    int waitTime = widget.rivalName != null ? 1 : 3;
    await Future.delayed(Duration(seconds: waitTime)); 
    if (!mounted) return;
    setState(() => _currentState = BattleState.found);
    
    // Mostra o VS por 2 segundos
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _currentState = BattleState.fighting);
    _startTimer();
  }

  void _startTimer() {
    _timeLeft = _maxTime;
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        // Tempo acabou: Dano no usuário
        _takeDamage(isUser: true);
        _nextQuestion();
      }
    });
  }

  void _handleAnswer(String answer) {
    if (_matchQuestions.isEmpty) return;
    bool isCorrect = answer == _matchQuestions[_currentQuestionIndex]['a'];
    
    if (isCorrect) {
      AudioManager.playCorrect();
      _takeDamage(isUser: false); // Dano no inimigo
    } else {
      AudioManager.playWrong();
      _takeDamage(isUser: true); // Dano no usuário
    }
    _nextQuestion();
  }

  void _takeDamage({required bool isUser}) {
    setState(() {
      if (isUser) {
        _userHealth -= 20;
        _shakeController.forward(from: 0); // Treme a tela
      } else {
        _enemyHealth -= 20;
      }
    });

    if (_userHealth <= 0) _endBattle(false);
    else if (_enemyHealth <= 0) _endBattle(true);
  }

  void _nextQuestion() {
    if (_currentState != BattleState.fighting) return;
    setState(() {
      _currentQuestionIndex = (_currentQuestionIndex + 1) % _matchQuestions.length;
      _timeLeft = _maxTime;
    });
  }

  // --- HIERARQUIA ACADEMY ---
  Map<String, dynamic> _getLeagueInfo(int elo) {
    if (elo < 500) return {'name': 'CALOURO', 'color': Colors.grey};
    if (elo < 1500) return {'name': 'MONITOR', 'color': Colors.blue};
    if (elo < 3000) return {'name': 'VETERANO', 'color': Colors.purple};
    if (elo < 5000) return {'name': 'MESTRE', 'color': Colors.amber};
    return {'name': 'REITOR', 'color': Colors.red};
  }

  Future<void> _endBattle(bool victory) async {
    _gameTimer?.cancel();
    if (victory) AudioManager.playWin();
    
    setState(() {
      _currentState = victory ? BattleState.victory : BattleState.defeat;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      if (victory) {
        // Atualiza estatísticas
        await userRef.update({
          'xp': FieldValue.increment(_xpGained),
          'wins': FieldValue.increment(1),
          // Se for online (tem rivalName), ganha Elo. Se for bot, não ganha.
          if (widget.rivalName != null) 'elo': FieldValue.increment(25)
        });
        // Atualiza missão diária de Arena
        DailyQuestsWidget.updateQuestProgress('arena');
      }
    }
  }

  // --- WIDGETS DE VISUALIZAÇÃO ---

  Widget _buildSearchingView() {
    final primaryColor = Theme.of(context).primaryColor;
    String statusText = widget.rivalName != null 
        ? "CONECTANDO AO ALUNO..." 
        : "BUSCANDO OPONENTE...";

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(width: 80, height: 80, child: CircularProgressIndicator(color: primaryColor, strokeWidth: 6)),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(statusText, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildFoundView() {
    final primaryColor = Theme.of(context).primaryColor;
    return Stack(
      children: [
        // Avatar do Jogador
        AnimatedPositioned(
          duration: const Duration(milliseconds: 800), curve: Curves.easeOutBack, left: 20, top: 150,
          child: _buildAvatarBig(Icons.face, primaryColor, "VOCÊ"),
        ),
        // Avatar do Inimigo
        AnimatedPositioned(
          duration: const Duration(milliseconds: 800), curve: Curves.easeOutBack, right: 20, bottom: 150,
          child: _buildAvatarBig(_displayRivalIcon, _enemyColor, _displayRivalName.toUpperCase()),
        ),
        // Texto VS
        Center(
          child: TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1), duration: const Duration(milliseconds: 1000), curve: Curves.bounceOut,
            builder: (context, val, child) => Transform.scale(scale: val, child: Text("VS", style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 80, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic))),
          ),
        )
      ],
    );
  }

  Widget _buildAvatarBig(IconData icon, Color color, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              shape: BoxShape.circle, 
              border: Border.all(color: color, width: 4), 
              color: Theme.of(context).cardColor, 
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 20)] // Correção: withValues
          ),
          child: CircleAvatar(radius: 50, backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, size: 50, color: color)),
        ),
        const SizedBox(height: 15),
        Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 20, fontWeight: FontWeight.bold))
      ],
    );
  }

  Widget _buildFightingView() {
    if (_matchQuestions.isEmpty) return const Center(child: CircularProgressIndicator());
    
    final question = _matchQuestions[_currentQuestionIndex];
    final primaryColor = Theme.of(context).primaryColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final cardColor = Theme.of(context).cardColor;
    
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        // Efeito de tremor
        double dx = sin(_shakeController.value * pi * 4) * _shakeAnimation.value;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Column(
            children: [
              // HEADER DO INIMIGO
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40), 
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)]
                ),
                child: Row(children: [
                  CircleAvatar(backgroundColor: _enemyColor.withValues(alpha: 0.1), child: Icon(_displayRivalIcon, color: _enemyColor)),
                  const SizedBox(width: 15),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_displayRivalName.toUpperCase(), style: TextStyle(color: _enemyColor, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildHealthBar(_enemyHealth, _enemyColor)
                  ]))
                ]),
              ),
              
              // ÁREA CENTRAL (TIMER E PERGUNTA)
              Expanded(child: Container(
                width: double.infinity, padding: const EdgeInsets.all(20),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Stack(alignment: Alignment.center, children: [
                    CircularProgressIndicator(value: _timeLeft / _maxTime, strokeWidth: 6, backgroundColor: Colors.grey[200], color: _timeLeft < 5 ? Colors.red : primaryColor),
                    Text("$_timeLeft", style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold))
                  ]),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(25), 
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)]), 
                    child: Text(question['q'], textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold))
                  )
                ]),
              )),

              // ÁREA DO JOGADOR (BOTÕES DE RESPOSTA)
              Container(
                padding: const EdgeInsets.all(20), 
                decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
                child: Column(children: [
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text("VOCÊ", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)), 
                      const SizedBox(height: 5), 
                      _buildHealthBar(_userHealth, primaryColor)
                    ])), 
                    const SizedBox(width: 15), 
                    CircleAvatar(backgroundColor: primaryColor.withValues(alpha: 0.1), child: Icon(Icons.face, color: primaryColor))
                  ]),
                  const SizedBox(height: 25),
                  GridView.count(
                    crossAxisCount: 2, 
                    shrinkWrap: true, 
                    childAspectRatio: 2.2, 
                    mainAxisSpacing: 10, 
                    crossAxisSpacing: 10, 
                    children: (question['opts'] as List).map<Widget>((opt) => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
                        foregroundColor: primaryColor,
                        side: BorderSide(color: primaryColor.withValues(alpha: 0.5), width: 1.5), 
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                      ), 
                      onPressed: () => _handleAnswer(opt), 
                      child: Text(opt, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13))
                    )).toList()
                  )
                ])
              )
            ],
          ),
        );
      }
    );
  }

  Widget _buildHealthBar(double currentHealth, Color color) {
    return Container(
      height: 8, width: double.infinity, 
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)), 
      child: Stack(children: [
        AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 500), curve: Curves.easeOut, widthFactor: max(currentHealth / _maxHealth, 0), 
          child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)))
        )
      ])
    );
  }

  Widget _buildEndGameView() {
    bool isVictory = _currentState == BattleState.victory;
    Color resultColor = isVictory ? Colors.green : Colors.red;
    var league = _getLeagueInfo(_initialElo);
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20)]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center, 
          children: [
            Icon(isVictory ? Icons.emoji_events : Icons.sentiment_dissatisfied, size: 80, color: resultColor), 
            const SizedBox(height: 20), 
            Text(isVictory ? "VITÓRIA!" : "DERROTA", style: TextStyle(color: resultColor, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2)), 
            const SizedBox(height: 10), 
            Text(isVictory ? "+$_xpGained XP Adquirido" : "Continue treinando.", style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)), 
            const SizedBox(height: 20),
            Text(
              "Jogue partidas Online para subir de Patente.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const SizedBox(height: 10), 
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)), child: Text("Patente Atual: ${league['name']}", style: TextStyle(color: league['color'], fontSize: 12, fontWeight: FontWeight.bold))), 
            const SizedBox(height: 30), 
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: resultColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), 
                onPressed: () => Navigator.pop(context), 
                child: const Text("VOLTAR À BASE", style: TextStyle(fontWeight: FontWeight.bold))
              ),
            )
          ]
        ),
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
        body: SafeArea(
            child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500), 
                child: _chooseView()
            )
        )
    );
  }

  Widget _chooseView() {
    switch (_currentState) {
      case BattleState.searching: return _buildSearchingView();
      case BattleState.found: return _buildFoundView();
      case BattleState.fighting: return _buildFightingView();
      case BattleState.victory:
      case BattleState.defeat: return _buildEndGameView();
    }
  }
}