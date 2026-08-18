import 'package:flutter/material.dart';
import 'battle_screen.dart';

class FriendProfileScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const FriendProfileScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // 1. DADOS DO USUÁRIO
    String rawName = data['username'] ?? data['display_name'] ?? 'Aluno Voxly';
    String name = rawName;
    
    // Filtro para não exibir "Agente" no nome
    if (name.toUpperCase().contains('AGENTE')) {
      name = name.replaceAll(RegExp(r'(?i)agente'), '').trim();
      if (name.isEmpty) name = "Aluno";
    }

    int elo = data['ranking_points'] ?? 0;
    int avatarId = data['avatar_id'] ?? 0;
    
    // 2. CONTADOR DE AMIGOS (NOVO)
    int friendsCount = 0;
    if (data['friends'] != null) {
      if (data['friends'] is List) {
        friendsCount = (data['friends'] as List).length;
      } else if (data['friends'] is int) {
        friendsCount = data['friends'];
      }
    }

    // 3. ÍCONES (Mesma lista da Home)
    List<IconData> icons = [
      Icons.person, Icons.face, Icons.sentiment_very_satisfied, Icons.pets, 
      Icons.rocket_launch, Icons.smart_toy, Icons.security, Icons.vpn_key, 
      Icons.military_tech, Icons.visibility_off, Icons.school, Icons.science, 
      Icons.auto_stories, Icons.sports_esports, Icons.language,
      Icons.face_retouching_natural, Icons.local_florist, Icons.favorite, 
      Icons.auto_awesome, Icons.stars
    ]; 
    IconData avatarIcon = (avatarId < icons.length) ? icons[avatarId] : Icons.person;

    // 4. HIERARQUIA ACADÊMICA (Sincronizada com a Home)
    Color rankColor = Colors.grey;
    String rankName = "CALOURO";
    IconData rankIcon = Icons.backpack;

    if (elo >= 5000) { 
      rankColor = Colors.redAccent; rankName = "REITOR"; rankIcon = Icons.account_balance;
    } else if (elo >= 3000) { 
      rankColor = Colors.amber; rankName = "MESTRE"; rankIcon = Icons.school;
    } else if (elo >= 1500) { 
      rankColor = Colors.purple; rankName = "VETERANO"; rankIcon = Icons.article; // Pergaminho
    } else if (elo >= 500) { 
      rankColor = Colors.blueAccent; rankName = "MONITOR"; rankIcon = Icons.menu_book;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Fundo Dark Blue
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white), 
          onPressed: () => Navigator.pop(context)
        )
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, 
            children: [
               // AVATAR COM GLOW DA HIERARQUIA
               Container(
                 padding: const EdgeInsets.all(10), 
                 decoration: BoxDecoration(
                   shape: BoxShape.circle, 
                   border: Border.all(color: rankColor, width: 4), 
                   boxShadow: [BoxShadow(color: rankColor.withOpacity(0.4), blurRadius: 40, spreadRadius: 5)]
                 ), 
                 child: CircleAvatar(
                   radius: 70, 
                   backgroundColor: const Color(0xFF1E293B), 
                   child: Icon(avatarIcon, size: 70, color: rankColor)
                 )
               ),
               const SizedBox(height: 25),
               
               // NOME
               Text(
                 name.toUpperCase(), 
                 textAlign: TextAlign.center,
                 style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.5)
               ), 
               const SizedBox(height: 8),
               
               // CARGO / HIERARQUIA
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), 
                 decoration: BoxDecoration(
                   color: rankColor.withOpacity(0.2), 
                   borderRadius: BorderRadius.circular(20),
                   border: Border.all(color: rankColor.withOpacity(0.5))
                 ), 
                 child: Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     Icon(rankIcon, size: 14, color: rankColor),
                     const SizedBox(width: 8),
                     Text(
                       rankName, 
                       style: TextStyle(color: rankColor, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)
                     ),
                   ],
                 )
               ),
               const SizedBox(height: 40),
               
               // STATS CARD (Elo | Amigos)
               Container(
                 margin: const EdgeInsets.symmetric(horizontal: 30), 
                 padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10), 
                 decoration: BoxDecoration(
                   color: const Color(0xFF1E293B), 
                   borderRadius: BorderRadius.circular(20), 
                   border: Border.all(color: Colors.white10),
                   boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)]
                 ), 
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceEvenly, 
                   children: [
                     _buildStat("ELO", "$elo", Icons.bolt, rankColor), 
                     Container(width: 1, height: 40, color: Colors.white10), // Divisor
                     _buildStat("AMIGOS", "$friendsCount", Icons.groups, Colors.white),
                   ]
                 )
               ),
               const SizedBox(height: 50),
               
               // BOTÃO DESAFIAR
               ElevatedButton.icon(
                 style: ElevatedButton.styleFrom(
                   backgroundColor: rankColor, 
                   foregroundColor: (elo >= 3000) ? Colors.black : Colors.white, // Contraste para Mestre/Reitor
                   padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18), 
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
                   elevation: 10, 
                   shadowColor: rankColor.withOpacity(0.5)
                 ),
                 onPressed: () { 
                   Navigator.pushReplacement(
                     context, 
                     MaterialPageRoute(builder: (context) => BattleScreen(userLevel: 'basic', rivalName: name, rivalAvatarId: avatarId))
                   ); 
                 },
                 icon: const Icon(Icons.flash_on, size: 24), 
                 label: const Text("DESAFIAR ALUNO", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
               ),
               
               const SizedBox(height: 15), 
               const Text("Simulação de batalha contra este perfil", style: TextStyle(color: Colors.white30, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22), 
        const SizedBox(height: 8), 
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), 
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold))
      ]
    );
  }
}