import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DailyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Verifica se é um novo dia e reseta as missões se necessário
  Future<void> checkDailyLogin() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";

    try {
      final doc = await userRef.get();
      if (!doc.exists) return;

      final data = doc.data() as Map<String, dynamic>;
      final lastLogin = data['last_daily_login_date'] as String? ?? "";

      if (lastLogin != todayStr) {
        await userRef.update({
          'last_daily_login_date': todayStr,
          'daily_quests': {
            'login': {'current': 0, 'claimed': false},
            'arena': {'current': 0, 'claimed': false},
            'chest': {'current': 0, 'claimed': false},
            'lesson': {'current': 0, 'claimed': false},
          }
        });
      }
    } catch (e) {
      print("Erro ao verificar login diário: $e");
    }
  }

  /// Atualiza o progresso de uma missão específica
  Future<void> updateQuestProgress(String type) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);

    try {
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userRef);
        if (!snapshot.exists) return;

        final data = snapshot.data() as Map<String, dynamic>;
        var dailyQuests = Map<String, dynamic>.from(data['daily_quests'] ?? {});
        
        if (!dailyQuests.containsKey(type)) {
             dailyQuests[type] = {'current': 0, 'claimed': false};
        }

        var questData = Map<String, dynamic>.from(dailyQuests[type] ?? {});
        int current = questData['current'] ?? 0;
        
        // Trava o login em 1
        if (type == 'login' && current >= 1) return;

        questData['current'] = current + 1;
        dailyQuests[type] = questData;

        transaction.update(userRef, {'daily_quests': dailyQuests});
      });
    } catch (e) {
      print("Erro ao atualizar missão $type: $e");
    }
  }

  /// Marca a missão como resgatada
  Future<void> claimDailyQuest(String questId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);

    try {
        await _firestore.runTransaction((transaction) async {
            final snapshot = await transaction.get(userRef);
             if (!snapshot.exists) return;

             final data = snapshot.data() as Map<String, dynamic>;
             var dailyQuests = Map<String, dynamic>.from(data['daily_quests'] ?? {});

             if (dailyQuests.containsKey(questId)) {
                 var qData = Map<String, dynamic>.from(dailyQuests[questId]);
                 qData['claimed'] = true;
                 dailyQuests[questId] = qData;

                 transaction.update(userRef, {'daily_quests': dailyQuests});
             }
        });
    } catch (e) {
        print("Erro ao reclamar recompensa: $e");
    }
  }
}