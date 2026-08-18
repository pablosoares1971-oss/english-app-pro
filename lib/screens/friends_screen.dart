import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// IMPORTS NECESSÁRIOS
import 'friend_profile_screen.dart'; 
import 'online_battle_screen.dart'; 
import '../services/matchmaking_service.dart'; 

class FriendsScreen extends StatefulWidget {
  final String userLevel;
  const FriendsScreen({super.key, required this.userLevel});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final currentUser = FirebaseAuth.instance.currentUser;
  
  String _searchText = "";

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

  Color _getUserColor(int avatarId) => _iconsList.firstWhere((e) => e['id'] == avatarId, orElse: () => _iconsList[0])['color'];
  IconData _getUserIcon(int avatarId) => _iconsList.firstWhere((e) => e['id'] == avatarId, orElse: () => _iconsList[0])['icon'];

  Widget _buildAvatar(int id, {double radius = 25}) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: _getUserColor(id).withOpacity(0.2),
      child: Icon(_getUserIcon(id), size: radius * 1.2, color: _getUserColor(id)),
    );
  }

  // --- ADIÇÃO DIRETA ---
  Future<void> _addFriendDirectly(String targetUid, String targetName) async {
    if (currentUser == null) return;

    try {
      // 1. Adiciona na MINHA lista
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .collection('friends')
          .doc(targetUid)
          .set({
        'uid': targetUid,
        'added_at': FieldValue.serverTimestamp(),
      });

      // 2. Adiciona EU na lista DELE (Recíproco)
      await FirebaseFirestore.instance
          .collection('users')
          .doc(targetUid)
          .collection('friends')
          .doc(currentUser!.uid)
          .set({
        'uid': currentUser!.uid,
        'added_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$targetName adicionado!"), backgroundColor: Colors.green));
        _searchController.clear();
        setState(() => _searchText = "");
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red));
    }
  }

  // --- DESAFIAR ---
  Future<void> _challengeFriend(String friendId, String friendName) async {
    showDialog(
      context: context, 
      barrierDismissible: false, 
      builder: (c) => const Center(child: CircularProgressIndicator(color: Colors.redAccent))
    );
    
    try {
      String roomId = await MatchmakingService().startFriendlyMatch(friendId, friendName);
      if (mounted) {
        Navigator.pop(context); 
        Navigator.push(context, MaterialPageRoute(builder: (context) => OnlineBattleScreen(roomId: roomId)));
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: scaffoldColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: textColor), onPressed: () => Navigator.pop(context)),
        title: Text("REDE DE COLEGAS", style: TextStyle(color: primaryColor, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // BARRA DE PESQUISA
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: textColor),
                onChanged: (val) {
                  setState(() {
                    _searchText = val.trim();
                  });
                },
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: Colors.grey[400]), 
                  border: InputBorder.none, 
                  hintText: "Buscar nome ou email...", 
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  suffixIcon: _searchText.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchText = "");
                        },
                      )
                    : null
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // CONTEÚDO
            Expanded(
              // Verifica se o texto não é vazio para decidir qual widget mostrar
              child: _searchText.isNotEmpty 
                  ? _buildGlobalSearch() 
                  : _buildFriendsList(), 
            ),
          ],
        ),
      ),
    );
  }

  // 1. BUSCA GLOBAL (Blindada contra erros de nulo)
  Widget _buildGlobalSearch() {
    final primaryColor = Theme.of(context).primaryColor;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').limit(50).snapshots(),
      builder: (context, snapshot) {
        // BLINDAGEM 1: Se não tem dados ou está carregando, mostra loading sem erro
        if (!snapshot.hasData || snapshot.data == null) {
          return Center(child: CircularProgressIndicator(color: primaryColor));
        }

        final searchLower = _searchText.toLowerCase();
        
        final results = snapshot.data!.docs.where((doc) {
          // BLINDAGEM 2: Garante que os dados existem antes de ler
          final data = doc.data() as Map<String, dynamic>?;
          if (data == null) return false;

          final uid = doc.id;
          if (uid == currentUser?.uid) return false;

          final name = (data['display_name'] ?? '').toString().toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();

          return name.contains(searchLower) || email.contains(searchLower);
        }).toList();

        if (results.isEmpty) {
          return Center(child: Text("Nenhum usuário encontrado.", style: TextStyle(color: Colors.grey[400])));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("RESULTADOS DA BUSCA", style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  var data = results[index].data() as Map<String, dynamic>;
                  String uid = results[index].id;
                  
                  return _buildAgentCard(
                    data: data,
                    isFriend: false, 
                    onAction: () => _addFriendDirectly(uid, data['display_name'] ?? 'Usuário'),
                    onTap: () {
                       Navigator.push(context, MaterialPageRoute(builder: (context) => FriendProfileScreen(data: data)));
                    }
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // 2. LISTA DE AMIGOS (Blindada contra 'Bad State')
  Widget _buildFriendsList() {
    final primaryColor = Theme.of(context).primaryColor;
    
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(currentUser?.uid).collection('friends').snapshots(),
      builder: (context, snapshot) {
        // BLINDAGEM 3: Verifica se snapshot.data é nulo
        if (!snapshot.hasData || snapshot.data == null) {
          return Center(child: CircularProgressIndicator(color: primaryColor));
        }
        
        if (snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 50, color: Colors.grey[300]),
                const SizedBox(height: 10),
                Text("Nenhum colega adicionado.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[400])),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            // BLINDAGEM 4: Verifica se o documento do amigo tem o campo 'uid' corretamente
            var friendDocData = snapshot.data!.docs[index].data() as Map<String, dynamic>?;
            if (friendDocData == null || !friendDocData.containsKey('uid')) {
              return const SizedBox(); // Pula amigos bugados
            }

            String friendUid = friendDocData['uid'];

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(friendUid).get(),
              builder: (context, friendSnapshot) {
                // BLINDAGEM 5: Loading silencioso para não piscar erro
                if (friendSnapshot.connectionState == ConnectionState.waiting) return const SizedBox();
                
                if (!friendSnapshot.hasData || !friendSnapshot.data!.exists) {
                   return const SizedBox(); // Se o amigo foi deletado, não mostra erro
                }
                
                var data = friendSnapshot.data!.data() as Map<String, dynamic>;
                
                return _buildAgentCard(
                  data: data,
                  isFriend: true, 
                  onAction: () => _challengeFriend(friendUid, data['display_name'] ?? 'Rival'),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => FriendProfileScreen(data: data)));
                  }
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildAgentCard({required Map<String, dynamic> data, required bool isFriend, required VoidCallback onAction, required VoidCallback onTap}) {
    String name = data['display_name'] ?? 'ALUNO';
    String title = data['active_title'] ?? 'Novato'; 
    int elo = data['ranking_points'] ?? 0;
    int avatarId = data['avatar_id'] ?? 0;

    final primaryColor = Theme.of(context).primaryColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return GestureDetector(
      onTap: onTap, 
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            _buildAvatar(avatarId, radius: 25),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(title.toUpperCase(), style: TextStyle(color: Colors.grey[500], fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.flash_on, color: Colors.amber, size: 14),
                      Text(" $elo XP", style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isFriend ? Colors.red.withOpacity(0.1) : primaryColor,
                foregroundColor: isFriend ? Colors.red : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              onPressed: onAction,
              child: Text(
                isFriend ? "DESAFIAR" : "ADICIONAR", 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)
              ),
            )
          ],
        ),
      ),
    );
  }
}