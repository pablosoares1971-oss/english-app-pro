import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BossBattleScreen extends StatefulWidget {
  final int bossLevel; // Ex: 10, 20, 30
  final VoidCallback onWin;

  const BossBattleScreen({super.key, required this.bossLevel, required this.onWin});

  @override
  State<BossBattleScreen> createState() => _BossBattleScreenState();
}

class _BossBattleScreenState extends State<BossBattleScreen> with TickerProviderStateMixin {
  // Configurações do Boss
  late int maxBossHP;
  late int currentBossHP;
  int playerHP = 3;
  
  // Estado do Jogo
  bool inDialogue = true;
  int dialogueIndex = 0;
  String currentQuestion = "";
  List<String> options = [];
  String correctAnswer = "";
  bool isWrong = false;
  bool isCorrect = false;

  // Dados do Boss (Mockup - ideal seria vir de um arquivo de dados)
  final Map<int, Map<String, dynamic>> bosses = {
    10: {'name': 'O GUARDIÃO DO PORTÃO', 'color': Colors.redAccent, 'dialogues': ["Quem ousa perturbar meu descanso?", "Você acha que sabe inglês básico?", "Prove seu valor ou suma daqui!"]},
    20: {'name': 'GENERAL GRAMÁTICA', 'color': Colors.orangeAccent, 'dialogues': ["Sua sintaxe é fraca!", "Eu vou corrigir sua existência!", "Prepare-se para a conjugação final!"]},
    30: {'name': 'SATORU, O HONRADO', 'color': Colors.purpleAccent, 'dialogues': ["Entre o céu e a terra...", "Eu sou o único que sabe o verbo To Be.", "Expansão de Domínio: Vazio Infinito!"]},
  };

  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    maxBossHP = widget.bossLevel * 5; // Boss lv 10 tem 50 HP
    currentBossHP = maxBossHP;
    _shakeController = AnimationController(duration: const Duration(milliseconds: 100), vsync: this);
    _generateQuestion();
  }

  void _generateQuestion() {
    // Gerador simples de matemática/inglês para teste (Substitua por suas perguntas reais)
    final r = Random();
    int a = r.nextInt(10);
    int b = r.nextInt(10);
    currentQuestion = "Quanto é $a + $b em inglês?"; // Exemplo simples
    
    // Resposta correta em inglês (mapa simples de 0 a 20)
    List<String> nums = ['Zero','One','Two','Three','Four','Five','Six','Seven','Eight','Nine','Ten','Eleven','Twelve','Thirteen','Fourteen','Fifteen','Sixteen','Seventeen','Eighteen','Nineteen','Twenty'];
    correctAnswer = nums[a+b];
    
    options = [correctAnswer];
    while(options.length < 4) {
      String wrong = nums[r.nextInt(20)];
      if(!options.contains(wrong)) options.add(wrong);
    }
    options.shuffle();
    setState(() {});
  }

  void _handleAnswer(String answer) async {
    if (answer == correctAnswer) {
      // Dano no Boss
      setState(() {
        isCorrect = true;
        currentBossHP -= 10; // Dano fixo
        _shakeController.forward().then((_) => _shakeController.reset()); // Efeito visual
      });
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (currentBossHP <= 0) {
        _winBattle();
      } else {
        setState(() { isCorrect = false; _generateQuestion(); });
      }
    } else {
      // Dano no Player
      setState(() {
        isWrong = true;
        playerHP--;
      });
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (playerHP <= 0) {
        Navigator.pop(context); // Game Over
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("VOCÊ FOI DERROTADO!"), backgroundColor: Colors.red));
      } else {
        setState(() { isWrong = false; _generateQuestion(); });
      }
    }
  }

  void _winBattle() {
    widget.onWin(); // Callback para desbloquear no mapa
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text("BOSS DERROTADO!", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
            const SizedBox(height: 20),
            Text("Você venceu ${bosses[widget.bossLevel]!['name']}!"),
            const SizedBox(height: 10),
            const Text("+500 XP  |  +1000 Moedas", style: TextStyle(color: Colors.white70)),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
            onPressed: () {
              Navigator.pop(ctx); // Fecha Dialog
              Navigator.pop(context); // Fecha Tela de Boss
            },
            child: const Text("CONTINUAR", style: TextStyle(color: Colors.black)),
          )
        ],
      )
    );
  }

  void _nextDialogue() {
    var bossData = bosses[widget.bossLevel] ?? bosses[10]!;
    List<String> lines = bossData['dialogues'];
    if (dialogueIndex < lines.length - 1) {
      setState(() => dialogueIndex++);
    } else {
      setState(() => inDialogue = false); // Começa a luta
    }
  }

  @override
  Widget build(BuildContext context) {
    var bossData = bosses[widget.bossLevel] ?? bosses[10]!;
    
    // TELA DE DIÁLOGO
    if (inDialogue) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Fundo do Boss
            Center(child: Icon(Icons.sentiment_very_dissatisfied, size: 300, color: (bossData['color'] as Color).withOpacity(0.2))),
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: GestureDetector(
                onTap: _nextDialogue,
                child: Container(
                  height: 200,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.9),
                    border: const Border(top: BorderSide(color: Colors.white, width: 2))
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bossData['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 10),
                      Text(
                        (bossData['dialogues'] as List<String>)[dialogueIndex],
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontFamily: 'Courier'), // Fonte estilo RPG
                      ),
                      const Spacer(),
                      const Align(alignment: Alignment.bottomRight, child: Text("Toque para continuar...", style: TextStyle(color: Colors.white54, fontSize: 12)))
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      );
    }

    // TELA DE BATALHA
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: List.generate(3, (i) => Icon(Icons.favorite, color: i < playerHP ? Colors.red : Colors.grey))),
            Text("VS ${bossData['name']}", style: const TextStyle(fontSize: 12, color: Colors.white)),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // BARRA DE VIDA DO BOSS GIGANTE
            AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(sin(_shakeController.value * pi * 4) * 10, 0), // Efeito de tremor
                  child: child,
                );
              },
              child: Column(
                children: [
                  Icon(Icons.sentiment_very_dissatisfied, size: 100, color: bossData['color']),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: currentBossHP / maxBossHP,
                      minHeight: 20,
                      backgroundColor: Colors.white10,
                      color: bossData['color'],
                    ),
                  ),
                  Text("$currentBossHP / $maxBossHP", style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const Spacer(),
            // PERGUNTA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
              child: Text(currentQuestion, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 20),
            // OPÇÕES
            ...options.map((opt) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCorrect && opt == correctAnswer ? Colors.green : (isWrong && opt != correctAnswer ? Colors.red : Colors.cyanAccent),
                    foregroundColor: Colors.black
                  ),
                  onPressed: () => _handleAnswer(opt),
                  child: Text(opt, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
            )),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}