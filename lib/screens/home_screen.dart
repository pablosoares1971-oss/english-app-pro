import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'dart:async'; 
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart'; 

// IMPORTS DAS TELAS
import 'lesson_intro_screen.dart';
import 'battle_screen.dart';
import 'settings_screen.dart';
import 'friends_screen.dart';
import 'shop_screen.dart';
import 'league_info_screen.dart';
import 'voice_lab_screen.dart'; 
import 'online_battle_screen.dart'; 
import 'vox_agent_screen.dart'; 
import 'training_screen.dart';    

// SERVICES & DATA
import '../services/matchmaking_service.dart'; 
import '../services/daily_service.dart'; 
import '../widgets/daily_quests_widget.dart';
import '../data/game_data.dart';
import '../utils/audio_manager.dart';

class HomeScreen extends StatefulWidget {
  final String userLevel;
  const HomeScreen({super.key, this.userLevel = 'basic'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  int _selectedIndex = 0;
  final user = FirebaseAuth.instance.currentUser;
  late Stream<DocumentSnapshot> _userStream;
  StreamSubscription? _inviteStream;
  
  bool _isAnnouncementExpanded = false;
  String _lastAnnouncementId = ""; 
  bool _manuallyClosed = false; 
  
  bool _showClassRanking = false; 

  // ÍCONES DISPONÍVEIS
  final List<Map<String, dynamic>> _availableIcons = [
    {'id': 0, 'icon': Icons.person, 'color': Colors.blueAccent}, 
    {'id': 2, 'icon': Icons.pets, 'color': Colors.orangeAccent},
    {'id': 8, 'icon': Icons.diamond, 'color': Colors.blue}, 
    {'id': 10, 'icon': Icons.vpn_key, 'color': Colors.teal},
    {'id': 3, 'icon': Icons.menu_book, 'color': Colors.indigo},
    {'id': 6, 'icon': Icons.security, 'color': Colors.blueGrey},
    {'id': 17, 'icon': Icons.favorite, 'color': Colors.redAccent},
    {'id': 15, 'icon': Icons.face, 'color': Colors.pinkAccent}, 
    {'id': 5, 'icon': Icons.smart_toy, 'color': Colors.purpleAccent},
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
    {'id': 20, 'icon': Icons.biotech, 'color': Colors.lightGreenAccent}, 
    {'id': 21, 'icon': Icons.calculate, 'color': Colors.redAccent}, 
    {'id': 22, 'icon': Icons.architecture, 'color': Colors.blueGrey}, 
    {'id': 23, 'icon': Icons.balance, 'color': Colors.indigo}, 
    {'id': 24, 'icon': Icons.emoji_objects, 'color': Colors.yellowAccent}, 
    {'id': 25, 'icon': Icons.public, 'color': Colors.blueAccent}, 
    {'id': 26, 'icon': Icons.terminal, 'color': Colors.greenAccent}, 
    {'id': 27, 'icon': Icons.history_edu, 'color': Colors.brown}, 
    {'id': 28, 'icon': Icons.music_note, 'color': Colors.deepPurpleAccent}, 
    {'id': 29, 'icon': Icons.theater_comedy, 'color': Colors.pink}, 
    {'id': 30, 'icon': Icons.auto_stories, 'color': Colors.blue}, 
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AudioManager.playBackgroundMusic();
    
    if (user != null) {
      _userStream = FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots();
      DailyService().checkDailyLogin(); 
      _listenForInvites(); 
      _setUserOnlineStatus(true);

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
           DailyQuestsWidget.updateQuestProgress('login'); 
           DailyQuestsWidget.updateQuestProgress('daily_login'); 
           DailyQuestsWidget.updateQuestProgress('check_in'); 
           DailyQuestsWidget.updateQuestProgress('visit_hq');
           DailyQuestsWidget.updateQuestProgress('open_app');
        }
      });
    }
  }

  @override
  void dispose() {
    _setUserOnlineStatus(false);
    WidgetsBinding.instance.removeObserver(this);
    _inviteStream?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _setUserOnlineStatus(true);
      AudioManager.playBackgroundMusic();
      DailyQuestsWidget.updateQuestProgress('login');
      DailyQuestsWidget.updateQuestProgress('check_in');
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _setUserOnlineStatus(false);
    }
  }

  void _setUserOnlineStatus(bool isOnline) {
    if (user == null) return;
    FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
      'is_online': isOnline,
      'last_active': FieldValue.serverTimestamp(),
    }).catchError((e) => print("Erro status: $e"));
  }

  void _listenForInvites() {
    if (user == null) return;
    _inviteStream = FirebaseFirestore.instance.collection('battles').where('invited_id', isEqualTo: user!.uid).snapshots().listen((snapshot) {
      var inviteDocs = snapshot.docs.where((doc) => doc['status'] == 'pending_invite').toList();
      if (inviteDocs.isNotEmpty) {
        var invite = inviteDocs.first;
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Future.delayed(Duration.zero, () { _showInviteDialog(invite['player1_name'], invite.id); });
        }
      }
    });
  }

  void _showInviteDialog(String name, String roomId) {
    AudioManager.playWin(); 
    showGeneralDialog(
      context: context, barrierDismissible: false, barrierColor: Colors.black54, transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (ctx, anim1, anim2) => Container(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        return Transform.scale(scale: Curves.elasticOut.transform(anim1.value), child: AlertDialog(
            backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Column(children: [Icon(Icons.sports_kabaddi, color: Colors.redAccent, size: 50), SizedBox(height: 10), Text("DESAFIO!", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900))]),
            content: Text("O Aluno $name te desafiou para um duelo x1 valendo Rank!", textAlign: TextAlign.center, style: const TextStyle(color: Colors.black)),
            actions: [
              TextButton(onPressed: () async { Navigator.pop(ctx); await MatchmakingService().rejectChallenge(roomId); }, child: const Text("RECUSAR", style: TextStyle(color: Colors.grey))),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white), onPressed: () async { Navigator.pop(ctx); await MatchmakingService().acceptChallenge(roomId); if (mounted) { Navigator.push(context, MaterialPageRoute(builder: (context) => OnlineBattleScreen(roomId: roomId))); } }, child: const Text("ACEITAR", style: TextStyle(fontWeight: FontWeight.bold)))
            ],
        ));
      }
    );
  }
  
  Map<String, dynamic> _getIconDataById(int id) => _availableIcons.firstWhere((e) => e['id'] == id, orElse: () => _availableIcons[0]);

  Map<String, dynamic> _getLevelInfo(int totalXp) {
    const int xpPerLevel = 1000;
    int level = (totalXp / xpPerLevel).floor() + 1;
    return { 'level': level, 'currentXP': totalXp % xpPerLevel, 'requiredXP': xpPerLevel, 'progress': (totalXp % xpPerLevel) / xpPerLevel };
  }

  String _getJoinDate() {
    final date = user?.metadata.creationTime ?? DateTime.now();
    return "${date.day}/${date.month}/${date.year}";
  }

  Map<String, dynamic> _getLeagueInfo(int elo) {
    if (elo < 500) return {'name': 'CALOURO', 'color': Colors.grey, 'icon': Icons.backpack};
    if (elo < 1500) return {'name': 'MONITOR', 'color': Colors.blueAccent, 'icon': Icons.menu_book};
    if (elo < 3000) return {'name': 'VETERANO', 'color': Colors.purple, 'icon': Icons.article};
    if (elo < 5000) return {'name': 'MESTRE', 'color': Colors.amber, 'icon': Icons.school};
    return {'name': 'REITOR', 'color': Colors.redAccent, 'icon': Icons.account_balance};
  }

  Future<void> _claimLevelReward(int currentLevel) async {
    if (user == null) return;
    final userRef = FirebaseFirestore.instance.collection('users').doc(user!.uid);
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userRef);
        if (!snapshot.exists) return;
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        int lastClaimed = data['last_claimed_level'] ?? 1;
        if (currentLevel > lastClaimed) {
          int diff = currentLevel - lastClaimed;
          transaction.update(userRef, {
            'last_claimed_level': currentLevel,
            'chests': (data['chests'] ?? 0) + diff,
            'coins': (data['coins'] ?? 0) + (diff * 300),
          });
        }
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("RECOMPENSAS RESGATADAS!"), backgroundColor: Colors.green));
    } catch (e) { print(e); }
  }

  void _openChestDialog(int currentChests, List unlockedTitles, List unlockedAvatars) {
    if (currentChests <= 0) return;
    final random = Random();
    int winCoins = 150 + random.nextInt(200); 
    int winXP = 50 + random.nextInt(100);     
    final List<String> rareTitles = [
      "Magnífico Reitor", "Summa Cum Laude", "PhD de Voxly", "Notório Saber", 
      "Gênio Silencioso", "Calculadora Humana", "Cientista de Dados", "Poliglota",
      "Mestre das Letras", "Cérebro de Titânio", "Estrategista Alpha", "O Orador",
      "Enciclopédia Viva", "Doutor Honóris Causa", "Lenda da Academy", "Sniper de Questões"
    ];
    final List<int> rareAvatars = [14, 18, 19, 20, 21, 24, 26]; 
    dynamic rareReward;
    String rareRewardName = "";
    bool gotRare = random.nextInt(100) < 30; 

    if (gotRare) {
      List possibleTitles = rareTitles.where((t) => !unlockedTitles.contains(t)).toList();
      List possibleAvatars = rareAvatars.where((id) => !unlockedAvatars.contains(id)).toList();
      if (possibleTitles.isNotEmpty || possibleAvatars.isNotEmpty) {
        if (random.nextBool() && possibleTitles.isNotEmpty) {
          rareReward = possibleTitles[random.nextInt(possibleTitles.length)];
          rareRewardName = "TÍTULO RARO: ${rareReward.toString().toUpperCase()}";
        } else if (possibleAvatars.isNotEmpty) {
          rareReward = possibleAvatars[random.nextInt(possibleAvatars.length)];
          rareRewardName = "ÍCONE LENDÁRIO!";
        }
      }
    }

    showDialog(
      context: context, barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("BAÚ DE SUPRIMENTOS", textAlign: TextAlign.center, style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.inventory_2, size: 80, color: Colors.amber).animate().shake(duration: 500.ms),
            const SizedBox(height: 20),
            _buildRewardRow(Icons.generating_tokens, "$winCoins MOEDAS", Colors.blue),
            _buildRewardRow(Icons.bolt, "$winXP XP", Colors.orange),
            if (gotRare && rareRewardName.isNotEmpty) ...[const Divider(height: 20), Text(rareRewardName, textAlign: TextAlign.center, style: const TextStyle(color: Colors.pinkAccent, fontSize: 14, fontWeight: FontWeight.bold))]
        ]),
        actions: [
          Center(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white), onPressed: () async {
              Navigator.pop(ctx); DailyQuestsWidget.updateQuestProgress('chest');
              final ref = FirebaseFirestore.instance.collection('users').doc(user!.uid);
              Map<String, dynamic> updates = {'coins': FieldValue.increment(winCoins), 'xp': FieldValue.increment(winXP), 'chests': FieldValue.increment(-1)};
              if (rareReward != null) { if (rareReward is String) { updates['unlocked_titles'] = FieldValue.arrayUnion([rareReward]); } else { updates['unlocked_avatars'] = FieldValue.arrayUnion([rareReward]); } }
              await ref.update(updates);
            }, child: const Text("RESGATAR")))
        ],
      )
    );
  }

  Widget _buildRewardRow(IconData icon, String text, Color color) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: color, size: 20), const SizedBox(width: 10), Text(text, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16))]));
  }

  void _showMissionBoard(String classId) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.75,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                Text("ORDENS DA DIREÇÃO", style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 18, fontWeight: FontWeight.w900)),
                Text("Atividades prioritárias da sua turma.", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                const Divider(height: 30),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('missions').orderBy('created_at', descending: true).snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                      
                      var myMissions = snapshot.data!.docs.where((doc) {
                        var mData = doc.data() as Map<String, dynamic>;
                        return mData['target_class'] == classId || mData['target_class'] == 'todas';
                      }).toList();

                      if (myMissions.isEmpty) {
                        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.verified_user, size: 60, color: Colors.grey[300]),
                          const SizedBox(height: 10),
                          Text("Nenhuma ordem pendente.", style: TextStyle(color: Colors.grey[400]))
                        ]));
                      }

                      return ListView.builder(
                        itemCount: myMissions.length,
                        itemBuilder: (context, index) {
                          var doc = myMissions[index];
                          var data = doc.data() as Map<String, dynamic>;
                          List completedBy = data['completed_by'] ?? [];
                          bool isDone = completedBy.contains(user!.uid);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: isDone ? Colors.green.withOpacity(0.1) : theme.cardColor,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: isDone ? Colors.green : Colors.grey.withOpacity(0.3)),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Expanded(child: Text(data['title'] ?? "Atividade", style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 16))),
                                if (isDone) const Icon(Icons.check_circle, color: Colors.green)
                              ]),
                              const SizedBox(height: 5),
                              Text(data['description'] ?? "", style: TextStyle(color: Colors.grey[600])),
                              
                              if (data['file_url'] != null && data['file_url'].toString().isNotEmpty) 
                                Padding(
                                  padding: const EdgeInsets.only(top: 15, bottom: 5),
                                  child: InkWell(
                                    onTap: () async {
                                      final Uri url = Uri.parse(data['file_url']);
                                      try { await launchUrl(url, mode: LaunchMode.externalApplication); } catch (e) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erro ao abrir link."), backgroundColor: Colors.red)); }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(color: theme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                          Icon(Icons.link, color: theme.primaryColor, size: 20),
                                          const SizedBox(width: 8),
                                          Flexible(child: Text("ACESSAR MATERIAL", style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 12), overflow: TextOverflow.ellipsis)),
                                          const SizedBox(width: 8),
                                          Icon(Icons.open_in_new, color: theme.primaryColor, size: 14),
                                      ]),
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 15),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Row(children: [
                                  const Icon(Icons.bolt, color: Colors.amber, size: 16),
                                  Text(" ${data['reward_xp']} XP", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 10),
                                  Icon(Icons.savings, color: theme.primaryColor, size: 16),
                                  Text(" ${data['reward_coins']}", style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                                ]),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: isDone ? Colors.green : Colors.grey[300], borderRadius: BorderRadius.circular(20)),
                                  child: Row(children: [
                                      Icon(isDone ? Icons.check : Icons.hourglass_empty, size: 14, color: isDone ? Colors.white : Colors.grey[600]),
                                      const SizedBox(width: 5),
                                      Text(isDone ? "CUMPRIDA" : "PENDENTE", style: TextStyle(color: isDone ? Colors.white : Colors.grey[600], fontSize: 10, fontWeight: FontWeight.bold)),
                                  ]),
                                )
                              ])
                            ]),
                          );
                        },
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        );
      }
    );
  }

  void _showQuestsModal() { showModalBottomSheet(context: context, backgroundColor: Colors.transparent, isScrollControlled: true, builder: (context) => Container(height: 550, decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(25))), child: const DailyQuestsWidget())); }

  void _showProfileEditor(Map<String, dynamic> currentData) {
    List unlockedTitles = List.from(currentData['unlocked_titles'] ?? ["Novato"]);
    List unlockedAvatars = List.from(currentData['unlocked_avatars'] ?? [0]);
    String selectedTitle = currentData['active_title'] ?? "Novato";
    int selectedAvatarId = currentData['avatar_id'] ?? 0;
    final primaryColor = Theme.of(context).primaryColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    showModalBottomSheet(context: context, backgroundColor: cardColor, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))), builder: (ctx) => StatefulBuilder(builder: (context, setST) => Container(padding: const EdgeInsets.all(25), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text("EDITAR PERFIL", style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 30),
              Align(alignment: Alignment.centerLeft, child: Text("TÍTULOS", style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold))), const SizedBox(height: 15),
              Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.start, children: unlockedTitles.map((t) { bool isSel = selectedTitle == t; return GestureDetector(onTap: () => setST(() => selectedTitle = t.toString()), child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), decoration: BoxDecoration(color: isSel ? primaryColor : Colors.grey[100], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[300]!)), child: Text(t.toString().toUpperCase(), style: TextStyle(color: isSel ? Colors.white : Colors.grey[600], fontSize: 10, fontWeight: FontWeight.bold)))); }).toList()),
              const SizedBox(height: 30),
              Align(alignment: Alignment.centerLeft, child: Text("AVATAR", style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold))), const SizedBox(height: 15),
              SizedBox(height: 70, child: ListView(scrollDirection: Axis.horizontal, children: unlockedAvatars.map((id) { var iconData = _getIconDataById(id as int); bool isSel = selectedAvatarId == id; return GestureDetector(onTap: () => setST(() => selectedAvatarId = id), child: Container(margin: const EdgeInsets.only(right: 15), width: 60, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: isSel ? primaryColor : Colors.grey[200]!, width: 3)), child: Icon(iconData['icon'], color: iconData['color'], size: 30))); }).toList())),
              const SizedBox(height: 40),
              SizedBox(width: double.infinity, height: 60, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), onPressed: () async { await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({'active_title': selectedTitle, 'avatar_id': selectedAvatarId}); Navigator.pop(context); }, child: const Text("SALVAR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))))
            ]))));
  }

  Widget _buildActionButton(IconData icon, String label, {required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return GestureDetector(onTap: onTap, child: Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]), child: ListTile(leading: Icon(icon, color: theme.primaryColor), title: Text(label, style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontWeight: FontWeight.bold)), trailing: Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]))));
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]), child: Column(children: [Icon(icon, color: color), const SizedBox(height: 5), Text(value, style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 18, fontWeight: FontWeight.bold)), Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10))]));
  }

  Widget _buildCompactMenuBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return BouncingButton(onTap: onTap, child: Column(mainAxisSize: MainAxisSize.min, children: [Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]), child: Icon(icon, color: color, size: 22)), const SizedBox(height: 6), Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 9, fontWeight: FontWeight.bold))]));
  }

  Widget _buildHQAnnouncement(String classId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('classes').doc(classId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox();
        var data = snapshot.data!.data() as Map<String, dynamic>;
        
        if (data['announcement'] == null) return const SizedBox();
        
        var announcement = data['announcement'] as Map<String, dynamic>;
        bool isActive = announcement['active'] ?? false;
        
        if (_lastAnnouncementId != announcement['timestamp']?.toString()) { 
          _lastAnnouncementId = announcement['timestamp']?.toString() ?? ""; 
          _manuallyClosed = false; 
        }
        if (!isActive || _manuallyClosed) return const SizedBox();

        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).textTheme.bodyLarge?.color;
        const accentColor = Color(0xFFF59E0B);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          height: _isAnnouncementExpanded ? 165 : 55,
          width: double.infinity,
          decoration: BoxDecoration(color: cardColor, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)], border: const Border(bottom: BorderSide(color: accentColor, width: 3))),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: Row(children: [
                      const Icon(Icons.campaign, color: accentColor, size: 28),
                      const SizedBox(width: 12),
                      Expanded(child: GestureDetector(onTap: () => setState(() => _isAnnouncementExpanded = !_isAnnouncementExpanded), child: Text("MENSAGEM DO PROFESSOR", style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 13)))),
                      IconButton(icon: Icon(_isAnnouncementExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey), onPressed: () => setState(() => _isAnnouncementExpanded = !_isAnnouncementExpanded)),
                      IconButton(icon: const Icon(Icons.close, color: Colors.grey, size: 20), onPressed: () => setState(() => _manuallyClosed = true)),
                ])),
                if (_isAnnouncementExpanded) Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Divider(color: Colors.grey, thickness: 0.5, height: 5),
                      const SizedBox(height: 10),
                      Text("AVISO DA TURMA $classId", style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold, fontSize: 10)),
                      const SizedBox(height: 10),
                      Text("${announcement['text']}", style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 15),
                ])),
            ]),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryBrandColor = theme.primaryColor;
    final scaffoldColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color;

    return StreamBuilder<DocumentSnapshot>(
      stream: _userStream,
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) return Scaffold(backgroundColor: scaffoldColor, body: const Center(child: CircularProgressIndicator()));

        final userData = userSnapshot.data!.data() as Map<String, dynamic>;
        final String userClassId = userData['class_id'] ?? 'geral';
        int coins = userData['coins'] ?? 0;

        return Scaffold(
          backgroundColor: scaffoldColor,
          appBar: AppBar(title: Text("VOXLY ACADEMY", style: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 1, color: primaryBrandColor)), centerTitle: true, automaticallyImplyLeading: false, backgroundColor: cardColor, elevation: 0, actions: [GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ShopScreen())), child: Container(margin: const EdgeInsets.only(right: 16), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: scaffoldColor, borderRadius: BorderRadius.circular(20)), child: Row(children: [Icon(Icons.generating_tokens, color: primaryBrandColor, size: 20), const SizedBox(width: 8), Text("$coins", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: textColor))]) )) ]),
          
          floatingActionButton: FloatingActionButton(
            backgroundColor: primaryBrandColor,
            elevation: 5,
            child: const Icon(Icons.smart_toy, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const VoxAgentScreen())),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

          body: Column(children: [
              _buildHQAnnouncement(userClassId),
              Expanded(child: IndexedStack(index: _selectedIndex, children: [
                _buildMapTab(userClassId, userData),
                _buildArenaTab(userData), 
                _buildRankingTab(), 
                _buildProfileTab(userData) 
              ])),
          ]),
          bottomNavigationBar: Container(decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]), child: BottomAppBar(shape: const CircularNotchedRectangle(), notchMargin: 8, color: cardColor, surfaceTintColor: cardColor, child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _buildNavIcon(Icons.map_outlined, Icons.map, "Mapa", 0),
            _buildNavIcon(Icons.flash_on_outlined, Icons.flash_on, "Arena", 1),
            const SizedBox(width: 40), 
            _buildNavIcon(Icons.leaderboard_outlined, Icons.leaderboard, "Rank", 2),
            _buildNavIcon(Icons.person_outline, Icons.person, "Perfil", 3),
          ]))),
        );
      }
    );
  }

  Widget _buildNavIcon(IconData icon, IconData activeIcon, String label, int index) {
    bool isSel = _selectedIndex == index;
    final primaryColor = Theme.of(context).primaryColor;
    return IconButton(
      icon: Column(mainAxisSize: MainAxisSize.min, children: [Icon(isSel ? activeIcon : icon, color: isSel ? primaryColor : Colors.grey[400]), Text(label, style: TextStyle(fontSize: 10, color: isSel ? primaryColor : Colors.grey[400], fontWeight: isSel ? FontWeight.bold : FontWeight.normal))]),
      onPressed: () {
        setState(() => _selectedIndex = index);
        if (index == 3) {
           DailyQuestsWidget.updateQuestProgress('login'); 
           DailyQuestsWidget.updateQuestProgress('check_in'); 
        }
      },
    );
  }

  Widget _buildMapTab(String classId, Map<String, dynamic> userData) {
    final levelsConfig = GameData.levels; 
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('classes').doc(classId).snapshots(),
      builder: (context, mapControlSnapshot) {
        Map<String, dynamic> classData = mapControlSnapshot.hasData && mapControlSnapshot.data!.exists ? mapControlSnapshot.data!.data() as Map<String, dynamic> : {};
        Map<String, dynamic> mapControl = classData['map_control'] ?? {};
        Map<String, dynamic> missionHeaders = classData['mission_headers'] ?? {};

        List completedUnits = userData['completed_units'] ?? []; 
        int currentXp = userData['xp'] ?? 0; 
        int chests = userData['chests'] ?? 0;
        
        final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).textTheme.bodyLarge?.color;
        
        return Stack(children: [
          Container(color: scaffoldColor), 
          ListView(padding: const EdgeInsets.only(top: 100, bottom: 120), children: [
            for (int i = 0; i < levelsConfig.length; i++) 
              _buildZigZagItem(i, levelsConfig[i], completedUnits, i == levelsConfig.length - 1, mapControl[levelsConfig[i].id] ?? true, missionHeaders[levelsConfig[i].id])
          ]),
          Positioned(top: 0, left: 0, right: 0, child: Container(padding: const EdgeInsets.symmetric(vertical: 10), color: scaffoldColor.withOpacity(0.9), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _buildCompactMenuBtn(Icons.assignment, "MISSÕES", const Color(0xFFF59E0B), _showQuestsModal),
                _buildCompactMenuBtn(Icons.assignment_late, "ORDENS", Colors.redAccent, () => _showMissionBoard(classId)),
                _buildCompactMenuBtn(Icons.fitness_center, "TREINO", Colors.blueAccent, () { Navigator.push(context, MaterialPageRoute(builder: (context) => const TrainingScreen())); }),
                _buildCompactMenuBtn(Icons.mic, "VOICE", Colors.purpleAccent, () { Navigator.push(context, MaterialPageRoute(builder: (context) => const VoiceLabScreen())); }),
          ]))),
          Positioned(left: 20, bottom: 20, child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]), child: Row(children: [const Icon(Icons.bolt, color: Colors.amber, size: 24), const SizedBox(width: 8), Text("$currentXp XP", style: TextStyle(color: textColor, fontWeight: FontWeight.bold))]))),
          Positioned(right: 20, bottom: 20, child: BouncingButton(onTap: chests > 0 ? () => _openChestDialog(chests, userData['unlocked_titles'] ?? [], userData['unlocked_avatars'] ?? []) : () {}, child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), decoration: BoxDecoration(gradient: LinearGradient(colors: chests > 0 ? [Colors.amber, Colors.orange] : [Colors.grey[300]!, Colors.grey[400]!]), borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)]), child: Row(children: [const Icon(Icons.inventory_2, color: Colors.white), const SizedBox(width: 8), Text("BAÚS ($chests)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))])))),
        ]);
      }
    );
  }

  Widget _buildZigZagItem(int index, GameLevel level, List completedUnits, bool isLast, bool isReleasedByTeacher, dynamic overrideData) {
    bool isDone = completedUnits.contains(level.id); 
    bool isUnlockedByProgression = index == 0; 
    if (index > 0) { String prevId = GameData.levels[index - 1].id; if (completedUnits.contains(prevId)) isUnlockedByProgression = true; }
    bool canPlay = isUnlockedByProgression && isReleasedByTeacher;
    double offsetX = 0; if (index % 4 == 1) offsetX = -60; if (index % 4 == 2) offsetX = 60; if (index % 4 == 3) offsetX = 0;
    String displayTitle = level.title; IconData displayIcon = level.icon;
    if (overrideData != null) { if (overrideData['title'] != null) displayTitle = overrideData['title']; if (overrideData['icon_code'] != null) displayIcon = IconData(overrideData['icon_code'], fontFamily: 'MaterialIcons'); }
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    return Column(children: [Transform.translate(offset: Offset(offsetX, 0), child: BouncingButton(onTap: canPlay ? () async { await Future.delayed(const Duration(milliseconds: 150)); if (context.mounted) { Navigator.push(context, MaterialPageRoute(builder: (context) => LessonIntroScreen(levelId: level.id))); } } : () { String msg = !isReleasedByTeacher ? "Missão bloqueada pelo Professor!" : "Complete a missão anterior!"; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent)); }, child: Column(children: [_buildLevelCircle(icon: displayIcon, color: level.color, isLocked: !canPlay, isDone: isDone), const SizedBox(height: 8), Text(displayTitle, style: TextStyle(color: canPlay ? textColor : Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold))]))), if (!isLast) Transform.translate(offset: Offset(offsetX / 1.5, 0), child: Container(margin: const EdgeInsets.symmetric(vertical: 5), width: 4, height: 40, decoration: BoxDecoration(color: isDone ? level.color.withOpacity(0.5) : Colors.grey[300], borderRadius: BorderRadius.circular(2))))]);
  }

  Widget _buildLevelCircle({required IconData icon, required Color color, required bool isLocked, required bool isDone}) {
    final cardColor = Theme.of(context).cardColor;
    return Container(width: 75, height: 75, decoration: BoxDecoration(color: isLocked ? Colors.grey[200] : (isDone ? Colors.green[50] : cardColor), shape: BoxShape.circle, border: Border.all(color: isLocked ? Colors.grey[300]! : (isDone ? Colors.green : color), width: 3), boxShadow: isLocked ? [] : [BoxShadow(color: (isDone ? Colors.green : color).withOpacity(0.2), blurRadius: 10, spreadRadius: 1)]), child: Icon(isLocked ? Icons.lock : (isDone ? Icons.check : icon), color: isLocked ? Colors.grey[400] : (isDone ? Colors.green : color), size: 30));
  }

  Widget _buildArenaTab(Map<String, dynamic> data) { 
    int myElo = data['ranking_points'] ?? 1000; int wins = data['wins'] ?? 0; var league = _getLeagueInfo(myElo);
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;

    return Container(color: scaffoldColor, child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Stack(alignment: Alignment.center, children: [
        PulsingWidget(child: Container(width: 380, height: 380, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [league['color'].withOpacity(0.5), league['color'].withOpacity(0.0)], stops: const [0.2, 1.0])))), 
        Container(width: 320, padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const SizedBox(width: 24), Text("ARENA COMPETITIVA", style: TextStyle(color: Colors.grey[400], fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold)), GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LeagueInfoScreen())), child: Icon(Icons.info_outline, color: Colors.grey[400], size: 20))]), const SizedBox(height: 20), Container(height: 180, width: 180, padding: const EdgeInsets.all(15), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: league['color'].withOpacity(0.5), width: 4)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(league['icon'], color: league['color'], size: 45), const SizedBox(height: 5), Text("$myElo", style: TextStyle(color: textColor, fontSize: 32, fontWeight: FontWeight.w900, height: 1)), const SizedBox(height: 5), Text(league['name'], style: TextStyle(color: league['color'], fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1))])), const SizedBox(height: 20), Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_buildArenaStat("ELO POINTS", "$myElo", Icons.flash_on, color: textColor ?? Colors.black), Container(width: 1, height: 40, color: Colors.grey[200]), _buildArenaStat("VITÓRIAS", "$wins", Icons.emoji_events, color: Colors.amber)])]))]), const SizedBox(height: 40), BouncingButton(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BattleScreen(userLevel: widget.userLevel))), child: Container(width: 280, height: 55, decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.grey[300]!)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.smart_toy, color: Colors.grey[600]), const SizedBox(width: 15), Text("TREINAR COM BOTS", style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.bold))]))), const SizedBox(height: 15), BouncingButton(onTap: () async { showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator(color: Colors.white))); try { String roomId = await MatchmakingService().findOrCreateMatch(); if (context.mounted) { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => OnlineBattleScreen(roomId: roomId))); } } catch (e) { if (context.mounted) { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erro ao conectar: $e"), backgroundColor: Colors.red)); } } }, child: Container(width: 280, height: 60, decoration: BoxDecoration(gradient: LinearGradient(colors: [primaryColor, Colors.indigoAccent]), borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.public, color: Colors.white, size: 28), SizedBox(width: 15), Text("RANKED ONLINE", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1))])))])));
  }

  Widget _buildArenaStat(String l, String v, IconData i, {Color color = Colors.black}) {
      final primaryColor = Theme.of(context).primaryColor;
      return Column(children: [Icon(i, color: primaryColor, size: 20), const SizedBox(height: 5), Text(v, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)), Text(l, style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold))]);
  }
  
  Widget _buildRankingTab() { 
    final cardColor = Theme.of(context).cardColor;
    final primaryColor = Theme.of(context).primaryColor;
    const accentColor = Color(0xFFF59E0B);
    return Column(children: [const SizedBox(height: 20), Container(margin: const EdgeInsets.symmetric(horizontal: 40), padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]), child: Row(children: [Expanded(child: GestureDetector(onTap: () => setState(() => _showClassRanking = false), child: AnimatedContainer(duration: 200.ms, padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: !_showClassRanking ? primaryColor : null, borderRadius: BorderRadius.circular(20)), child: Text("ALUNOS", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: !_showClassRanking ? Colors.white : Colors.grey[400], fontSize: 12))))), Expanded(child: GestureDetector(onTap: () => setState(() => _showClassRanking = true), child: AnimatedContainer(duration: 200.ms, padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: _showClassRanking ? accentColor : null, borderRadius: BorderRadius.circular(20)), child: Text("TURMAS", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: _showClassRanking ? Colors.white : Colors.grey[400], fontSize: 12)))))])), const SizedBox(height: 20), Expanded(child: _showClassRanking ? _buildClassRankingList() : _buildAgentRankingList())]); 
  }

  Widget _buildAgentRankingList() {
    return StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').orderBy('ranking_points', descending: true).limit(50).snapshots(), builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).textTheme.bodyLarge?.color;
        final primaryColor = Theme.of(context).primaryColor;
        return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), itemCount: docs.length, itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final bool isMe = user?.uid == docs[index].id;
            int avatarId = data['avatar_id'] ?? 0; int points = data['ranking_points'] ?? 1000; String classId = data['class_id'] ?? ""; var userIconData = _getIconDataById(avatarId); var league = _getLeagueInfo(points); Color rankColor; if (index == 0) rankColor = const Color(0xFFFFD700); else if (index == 1) rankColor = const Color(0xFFC0C0C0); else if (index == 2) rankColor = const Color(0xFFCD7F32); else rankColor = Colors.grey[400]!;
            Widget rankingItem = Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isMe ? primaryColor.withOpacity(0.1) : cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: isMe ? primaryColor : Colors.transparent), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)]), child: Row(children: [SizedBox(width: 40, child: Text("#${index + 1}", style: TextStyle(color: rankColor, fontWeight: FontWeight.w900, fontSize: 18))), CircleAvatar(radius: 20, backgroundColor: userIconData['color'].withOpacity(0.1), child: Icon(userIconData['icon'], color: userIconData['color'])), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Text((data['display_name'] ?? 'ALUNO').toUpperCase(), style: TextStyle(color: textColor, fontWeight: FontWeight.bold)), if(classId.isNotEmpty) Container(margin: const EdgeInsets.only(left: 8), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)), child: Text(classId.toUpperCase(), style: TextStyle(color: Colors.grey[600], fontSize: 8, fontWeight: FontWeight.bold)))],), Text(league['name'], style: TextStyle(color: Colors.grey[500], fontSize: 11, fontWeight: FontWeight.bold))])), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(league['name'], style: TextStyle(color: league['color'], fontSize: 9, fontWeight: FontWeight.bold)), Text("$points PTS", style: TextStyle(color: textColor, fontWeight: FontWeight.bold))])]));
            if (index == 0) return PulsingWidget(child: rankingItem); return rankingItem;
        });
    });
  }

  Widget _buildClassRankingList() {
    return StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').snapshots(), builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        Map<String, int> classScores = {};
        for (var doc in snapshot.data!.docs) {
          var data = doc.data() as Map<String, dynamic>;
          String cId = (data['class_id'] ?? '').toString().trim();
          int xp = data['xp'] ?? 0;
          if (cId.isEmpty || cId.toUpperCase() == 'SEM TURMA' || cId.toUpperCase() == 'GERAL' || cId == 'null') continue;
          classScores[cId] = (classScores[cId] ?? 0) + xp;
        }
        List<MapEntry<String, int>> sortedClasses = classScores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).textTheme.bodyLarge?.color;
        const accentColor = Color(0xFFF59E0B);
        return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: sortedClasses.length, itemBuilder: (context, index) {
            String className = sortedClasses[index].key.toUpperCase(); int score = sortedClasses[index].value; bool isFirst = index == 0;
            return Container(margin: const EdgeInsets.only(bottom: 15), padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20), decoration: BoxDecoration(color: isFirst ? accentColor : cardColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]), child: Row(children: [Text("#${index + 1}", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: isFirst ? Colors.white : Colors.grey[300])), const SizedBox(width: 20), Icon(isFirst ? Icons.emoji_events : Icons.shield, color: isFirst ? Colors.white : Colors.grey[300], size: 32), const SizedBox(width: 20), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("TURMA $className", style: TextStyle(color: isFirst ? Colors.white : textColor, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)), Text("Poder de Combate Total", style: TextStyle(color: isFirst ? Colors.white70 : Colors.grey[400], fontSize: 10))])), Text("$score XP", style: TextStyle(color: isFirst ? Colors.white : textColor, fontWeight: FontWeight.bold, fontSize: 18))]));
        });
      },
    );
  }

  Widget _buildProfileTab(Map<String, dynamic> data) { 
    int myXP = data['xp'] ?? 0; int myElo = data['ranking_points'] ?? 1000;
    int dbLastClaimedLevel = data['last_claimed_level'] ?? 1;
    String dbDisplayName = data['display_name'] ?? "ALUNO";
    var levelInfo = _getLevelInfo(myXP);
    int currentLevel = levelInfo['level']; double progress = levelInfo['progress'];
    int xpCurrent = levelInfo['currentXP']; int xpRequired = levelInfo['requiredXP'];
    bool canClaim = currentLevel > dbLastClaimedLevel;
    int wins = data['wins'] ?? 0; int streak = data['streak'] ?? 0;
    var leagueInfo = _getLeagueInfo(myElo);
    String displayTitle = leagueInfo['name']; Color titleColor = leagueInfo['color'];
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    var currentIconData = _getIconDataById(data['avatar_id'] ?? 0);

    return SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 40), 
          Row(children: [GestureDetector(onTap: () => _showProfileEditor(data), child: Stack(children: [Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: currentIconData['color'], width: 2)), child: CircleAvatar(radius: 40, backgroundColor: currentIconData['color'].withOpacity(0.1), child: Icon(currentIconData['icon'], size: 45, color: currentIconData['color']))), const Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 14, backgroundColor: Colors.white, child: Icon(Icons.edit, size: 16, color: Colors.black)))])), const SizedBox(width: 20), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(dbDisplayName, style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: titleColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)), child: Text(displayTitle, style: TextStyle(color: titleColor, fontSize: 10, fontWeight: FontWeight.bold))), const SizedBox(height: 5), Text("Entrou em ${_getJoinDate()}", style: TextStyle(color: Colors.grey[500], fontSize: 12))]))]), 
          const SizedBox(height: 30), 
          _buildActionButton(Icons.assignment, "Missões Diárias", onTap: _showQuestsModal), 
          const SizedBox(height: 20), 
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Nível $currentLevel", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)), Text("$xpCurrent / $xpRequired XP", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))]), const SizedBox(height: 10), LinearProgressIndicator(value: progress, backgroundColor: scaffoldColor, color: primaryColor, minHeight: 8, borderRadius: BorderRadius.circular(5))])), 
          if (canClaim) ...[const SizedBox(height: 15), SizedBox(width: double.infinity, child: ElevatedButton.icon(icon: const Icon(Icons.stars, color: Colors.black), label: const Text("RESGATAR RECOMPENSA", style: TextStyle(fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 12)), onPressed: () => _claimLevelReward(currentLevel)))], 
          const SizedBox(height: 30), 
          Row(children: [Expanded(child: _buildStatCard("DIAS SEGUIDOS", "$streak", Icons.local_fire_department, Colors.orange)), const SizedBox(width: 15), Expanded(child: _buildStatCard("VITÓRIAS", "$wins", Icons.emoji_events, Colors.amber))]), 
          const SizedBox(height: 15), 
          Row(children: [Expanded(child: _buildStatCard("ELO RATING", "$myElo", Icons.flash_on, Colors.blue)), const SizedBox(width: 15), Expanded(child: _buildStatCard("RANK ATUAL", displayTitle, leagueInfo['icon'], leagueInfo['color']))]), 
          const SizedBox(height: 35), 
          _buildActionButton(Icons.group, "Buscar Alunos", onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => FriendsScreen(userLevel: widget.userLevel))); }), 
          const SizedBox(height: 10), 
          _buildActionButton(Icons.settings, "Configurações", onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()))), 
          const SizedBox(height: 40), 
          SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.red[50], foregroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0), onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout), label: const Text("SAIR DA CONTA", style: TextStyle(fontWeight: FontWeight.bold)))), 
          const SizedBox(height: 50)
        ])); 
  }
}

class PulsingWidget extends StatefulWidget { final Widget child; const PulsingWidget({super.key, required this.child}); @override State<PulsingWidget> createState() => _PulsingWidgetState(); }
class _PulsingWidgetState extends State<PulsingWidget> with SingleTickerProviderStateMixin { late AnimationController _controller; late Animation<double> _scaleAnimation; @override void initState() { super.initState(); _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true); _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)); } @override void dispose() { _controller.dispose(); super.dispose(); } @override Widget build(BuildContext context) { return ScaleTransition(scale: _scaleAnimation, child: widget.child); } }
class BouncingButton extends StatefulWidget { final Widget child; final VoidCallback onTap; const BouncingButton({super.key, required this.child, required this.onTap}); @override State<BouncingButton> createState() => _BouncingButtonState(); }
class _BouncingButtonState extends State<BouncingButton> with SingleTickerProviderStateMixin { late AnimationController _controller; late Animation<double> _scaleAnimation; @override void initState() { super.initState(); _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 100)); _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(_controller); } @override Widget build(BuildContext context) { return GestureDetector(onTapDown: (_) => _controller.forward(), onTapUp: (_) { _controller.reverse(); widget.onTap(); }, onTapCancel: () => _controller.reverse(), child: ScaleTransition(scale: _scaleAnimation, child: widget.child)); } @override void dispose() { _controller.dispose(); super.dispose(); } }