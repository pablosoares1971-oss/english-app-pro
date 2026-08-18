import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/daily_service.dart';

class DailyQuestsWidget extends StatefulWidget {
  const DailyQuestsWidget({super.key});

  static Future<void> updateQuestProgress(String type) async {
    await DailyService().updateQuestProgress(type);
  }

  @override
  State<DailyQuestsWidget> createState() => _DailyQuestsWidgetState();
}

class _DailyQuestsWidgetState extends State<DailyQuestsWidget> {
  final _user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    if (_user == null) return const SizedBox();

    // --- CORES FORÇADAS (NUCLEAR OPTION) ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Fundo do Card: Cinza Escuro no modo noturno, Branco no claro
    final bgColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    
    // Texto: Branco no noturno, Preto no claro
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);
    
    final primaryColor = Theme.of(context).primaryColor;
    
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: bgColor, // Usa a cor forçada
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30), bottom: Radius.circular(30)), 
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.assignment_turned_in, color: primaryColor, size: 24),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("TAREFAS DO DIA", style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  Text("Complete para ganhar recompensas.", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),

          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(_user!.uid).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: primaryColor));

              var data = snapshot.data!.data() as Map<String, dynamic>;
              var dailyQuests = data['daily_quests'] as Map<String, dynamic>? ?? {};
              
              final questConfig = {
                'login': {'title': 'Fazer Check-in', 'icon': Icons.login, 'target': 1},
                'arena': {'title': 'Completar 1 Batalha', 'icon': Icons.fitness_center, 'target': 1},
                'chest': {'title': 'Abrir 1 Baú', 'icon': Icons.inventory_2, 'target': 1},
                'lesson': {'title': 'Estudar 1 Lição', 'icon': Icons.school, 'target': 1},
              };

              List<Widget> questWidgets = [];
              bool allComplete = true;

              questConfig.forEach((key, config) {
                var qData = dailyQuests[key] as Map<String, dynamic>? ?? {'current': 0, 'claimed': false};
                int current = qData['current'] ?? 0;
                bool claimed = qData['claimed'] ?? false;
                int target = config['target'] as int;
                bool isDone = current >= target;
                
                if (!claimed) allComplete = false;

                questWidgets.add(_buildQuestTile(
                  title: config['title'] as String,
                  icon: config['icon'] as IconData,
                  current: current,
                  target: target,
                  isDone: isDone,
                  isClaimed: claimed,
                  questId: key,
                  isDark: isDark, // Passando o modo escuro
                  textColor: textColor,
                  primaryColor: primaryColor,
                ));
              });

              return Column(
                children: [
                  ...questWidgets,
                  if (allComplete)
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.green)
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.emoji_events, color: Colors.green),
                          SizedBox(width: 10),
                          Text("TUDO PRONTO! BOM TRABALHO.", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuestTile({
    required String title,
    required IconData icon,
    required int current,
    required int target,
    required bool isDone,
    required bool isClaimed,
    required String questId,
    required bool isDark,
    required Color textColor,
    required Color primaryColor,
  }) {
    // Fundo do Tile: Se for escuro, usa um cinza quase preto (0xFF111827). Se claro, cinza gelo.
    final tileBg = isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: tileBg, 
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDone ? (isClaimed ? Colors.grey.withOpacity(0.3) : Colors.green) : Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              // Fundo do ícone
              color: isDone ? (isClaimed ? Colors.grey : Colors.green) : (isDark ? Colors.black26 : Colors.white),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDone ? Icons.check : icon,
              color: isDone ? Colors.white : Colors.grey[400],
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isClaimed ? Colors.grey[500] : textColor,
                    fontWeight: FontWeight.bold,
                    decoration: isClaimed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: target > 0 ? (current / target).clamp(0.0, 1.0) : 0,
                    backgroundColor: Colors.grey[300],
                    color: isClaimed ? Colors.grey : primaryColor,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (isDone && !isClaimed)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () => _claimReward(questId),
              child: const Text("PEGAR", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            )
          else
            Text(
              "$current/$target",
              style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Future<void> _claimReward(String questId) async {
    if (_user == null) return;
    int rewardCoins = 50;
    int rewardXP = 20;

    await DailyService().claimDailyQuest(questId);
    
    await FirebaseFirestore.instance.collection('users').doc(_user!.uid).update({
      'coins': FieldValue.increment(rewardCoins),
      'xp': FieldValue.increment(rewardXP),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("RECOMPENSA: +$rewardCoins MOEDAS, +$rewardXP XP!"),
          backgroundColor: Colors.green,
        )
      );
    }
  }
}