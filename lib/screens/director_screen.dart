import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signup_screen.dart';
import 'login_screen.dart'; 

class DirectorScreen extends StatefulWidget {
  const DirectorScreen({super.key});

  @override
  State<DirectorScreen> createState() => _DirectorScreenState();
}

class _DirectorScreenState extends State<DirectorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- PALETA DE CORES ACADEMY ---
  final Color _primaryBrandColor = const Color(0xFF4F46E5); // Azul da Marca
  final Color _textColor = const Color(0xFF1F2937);         // Texto Escuro
  final Color _bgColor = const Color(0xFFF3F4F6);           // Fundo da Tela
  final Color _cardColor = Colors.white;                    // Fundo dos Cards
  
  // --- CORES DE ACENTO ---
  final Color _cyanAccent = Colors.cyan;
  final Color _greenAccent = const Color(0xFF10B981);
  final Color _amberAccent = Colors.amber;
  final Color _purpleAccent = Colors.purpleAccent;
  final Color _blueAccent = Colors.blueAccent;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- LOGOUT SEGURO ---
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false, 
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("GESTÃO ACADÊMICA", style: TextStyle(color: _primaryBrandColor, fontSize: 20, fontWeight: FontWeight.w900)),
            Text("PAINEL DA DIREÇÃO", style: TextStyle(color: Colors.grey[500], fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _logout 
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: _primaryBrandColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: _primaryBrandColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
          tabs: const [
            Tab(icon: Icon(Icons.analytics_outlined), text: "DADOS GERAIS"),
            Tab(icon: Icon(Icons.school_outlined), text: "PELOTÕES"),
            Tab(icon: Icon(Icons.notifications_active_outlined), text: "REPORTES"),
          ],
        ),
      ),
      
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGeneralDataTab(),
          _buildPlatoonsTab(),
          _buildRealReportsTab(),
        ],
      ),

      // --- BOTÃO DE RECRUTAR CORRIGIDO ---
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _greenAccent,
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
        label: const Text("RECRUTAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => Navigator.push(
          context, 
          MaterialPageRoute(
            // AQUI ESTÁ A MÁGICA: Passamos TRUE para ativar o modo Diretor
            builder: (context) => const SignupScreen(isDirectorMode: true) 
          )
        ),
      ),
    );
  }

  // --- ABA 1: DADOS GERAIS ---
  Widget _buildGeneralDataTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
        builder: (context, userSnap) {
          if (!userSnap.hasData) return const Center(child: CircularProgressIndicator());
          
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('missions').snapshots(),
            builder: (context, missionSnap) {
              if (!missionSnap.hasData) return const SizedBox();

              var students = userSnap.data!.docs;
              var missions = missionSnap.data!.docs;

              int totalAgents = students.length;
              int totalXP = 0;
              int totalCoins = 0;
              int totalElo = 0;
              int activeNow = 0;
              int activeWeekly = 0;

              for (var doc in students) {
                var data = doc.data() as Map<String, dynamic>;
                totalXP += (data['xp'] as num? ?? 0).toInt();
                totalCoins += (data['coins'] as num? ?? 0).toInt();
                totalElo += (data['ranking_points'] as num? ?? 1000).toInt();
                if (data['is_online'] == true) activeNow++;
                
                Timestamp? lastActive = data['last_active'];
                if (lastActive != null) {
                  if (DateTime.now().difference(lastActive.toDate()).inDays <= 7) {
                    activeWeekly++;
                  }
                }
              }

              int totalMissionsDone = 0;
              for (var m in missions) {
                totalMissionsDone += (m.data() as Map<String, dynamic>)['completed_by']?.length as int? ?? 0;
              }

              double avgCoins = totalAgents > 0 ? totalCoins / totalAgents : 0;
              int avgElo = totalAgents > 0 ? (totalElo / totalAgents).round() : 0;
              double activePct = totalAgents > 0 ? activeNow / totalAgents : 0;
              double retentionPct = totalAgents > 0 ? activeWeekly / totalAgents : 0;
              double engagementRate = (retentionPct * 0.6) + (activePct * 0.4);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.25, 
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildDetailedCard(Icons.groups, _cyanAccent, "$totalAgents", "TOTAL DE ALUNOS", "Matriculados"),
                      _buildDetailedCard(Icons.check_circle, _greenAccent, "$totalMissionsDone", "ATIVIDADES ENTREGUES", "Total Geral"),
                      _buildDetailedCard(Icons.bolt, _amberAccent, "${(totalXP/1000).toStringAsFixed(1)}k", "XP GERADO", "Conhecimento"),
                      _buildDetailedCard(Icons.savings, _purpleAccent, "${(avgCoins/1000).toStringAsFixed(1)}k", "ECONOMIA (COINS)", "Média: ${avgCoins.toInt()}/aluno"),
                    ],
                  ),
                  const SizedBox(height: 30),
                  _buildSectionTitle("QUALIDADE & HÁBITO"),
                  Row(
                    children: [
                      Expanded(child: _buildDetailedCard(Icons.school, _amberAccent, "$avgElo", "NÍVEL MÉDIO (ELO)", "Desempenho Acadêmico")),
                      const SizedBox(width: 15),
                      Expanded(child: _buildDetailedCard(Icons.place, _blueAccent, "$activeNow", "PRESENTES HOJE", "${(activePct * 100).toInt()}% da Escola")),
                    ],
                  ),
                  const SizedBox(height: 30),
                  _buildSectionTitle("RETENÇÃO SEMANAL"),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                    child: Column(
                      children: [
                        _buildProgressBarRow("Alunos Ativos (Últimos 7 dias)", retentionPct, _greenAccent),
                        const SizedBox(height: 20),
                        _buildProgressBarRow("Taxa de Engajamento Global", engagementRate, _cyanAccent),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              );
            }
          );
        }
      ),
    );
  }

  // --- ABA 2: PELOTÕES ---
  Widget _buildPlatoonsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        Map<String, Map<String, dynamic>> classStats = {};
        String leaderClassId = "";
        int maxXP = -1;

        for (var doc in snapshot.data!.docs) {
          var data = doc.data() as Map<String, dynamic>;
          String classId = data['class_id'] ?? 'sem_turma';
          
          if (!classStats.containsKey(classId)) {
            classStats[classId] = {'count': 0, 'totalXP': 0, 'totalElo': 0};
          }
          
          classStats[classId]!['count'] += 1;
          classStats[classId]!['totalXP'] += (data['xp'] as num? ?? 0).toInt();
          classStats[classId]!['totalElo'] += (data['ranking_points'] as num? ?? 1000).toInt();
        }

        classStats.forEach((classId, stats) {
          if (stats['count'] > 0) {
            stats['avgElo'] = (stats['totalElo'] / stats['count']).round();
          } else {
            stats['avgElo'] = 0;
          }

          if (stats['totalXP'] > maxXP) {
            maxXP = stats['totalXP'];
            leaderClassId = classId;
          }
        });

        if (classStats.isEmpty) return const Center(child: Text("Nenhuma turma formada.", style: TextStyle(color: Colors.grey)));

        return ListView(
          padding: const EdgeInsets.all(20),
          children: classStats.entries.map((entry) {
            String classId = entry.key;
            Map<String, dynamic> stats = entry.value;
            bool isLeader = classId == leaderClassId && maxXP > 0;
            
            return _buildPlatoonCard(
              className: classId.toUpperCase(),
              count: stats['count'],
              totalXP: stats['totalXP'],
              avgElo: stats['avgElo'],
              isLeader: isLeader
            );
          }).toList(),
        );
      }
    );
  }

  Widget _buildPlatoonCard({required String className, required int count, required int totalXP, required int avgElo, required bool isLeader}) {
    Color borderColor = isLeader ? _amberAccent : Colors.grey[200]!;
    Color statusColor = isLeader ? _greenAccent : Colors.grey;
    String statusText = isLeader ? "LÍDER" : "NORMAL";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: borderColor, width: isLeader ? 2 : 1), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)]),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (isLeader) ...[Icon(Icons.emoji_events, color: _amberAccent, size: 20), const SizedBox(width: 10)],
                  Text("TURMA $className", style: TextStyle(color: _textColor, fontWeight: FontWeight.w900, fontSize: 16)),
                ],
              ),
              Text("$count Alunos", style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPlatoonStatColumn("${(totalXP/1000).toStringAsFixed(1)}k XP", "PODER TOTAL", _textColor),
              _buildPlatoonStatColumn("$avgElo", "ELO MÉDIO", _amberAccent),
              _buildPlatoonStatColumn(statusText, "STATUS", statusColor),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPlatoonStatColumn(String value, String label, Color valueColor) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // --- ABA 3: REPORTES ---
  Widget _buildRealReportsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('reports').orderBy('date', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        var reports = snapshot.data!.docs;

        if (reports.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 15),
                Text("Tudo tranquilo por aqui.", style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold)),
                Text("Nenhum reporte pendente.", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: reports.length,
          itemBuilder: (context, index) {
            var doc = reports[index];
            var data = doc.data() as Map<String, dynamic>;
            
            String message = data['message'] ?? 'Sem descrição';
            IconData icon = Icons.report_problem;
            Color color = Colors.redAccent;
            
            if (message.toLowerCase().contains('bug') || message.toLowerCase().contains('erro')) {
               icon = Icons.bug_report;
               color = Colors.orange;
            } else if (message.toLowerCase().contains('aluno') || message.toLowerCase().contains('ofensa')) {
               icon = Icons.person_remove;
               color = Colors.purpleAccent;
            }

            String dateStr = "Data desc.";
            if (data['date'] != null) {
              DateTime date = (data['date'] as Timestamp).toDate();
              dateStr = "${date.day}/${date.month} às ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
            }

            return Dismissible(
              key: Key(doc.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.green, 
                  borderRadius: BorderRadius.circular(12)
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text("MARCAR COMO RESOLVIDO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    SizedBox(width: 10),
                    Icon(Icons.check, color: Colors.white),
                  ],
                ),
              ),
              onDismissed: (direction) async {
                await FirebaseFirestore.instance.collection('reports').doc(doc.id).delete();
                if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reporte marcado como resolvido!")));
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 3)]
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  title: Text("Nova Denúncia/Report", style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text(message, style: TextStyle(color: _textColor, fontSize: 14)),
                      const SizedBox(height: 8),
                      FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance.collection('users').doc(data['user_id']).get(),
                        builder: (context, userSnap) {
                          String senderName = "Carregando...";
                          if (userSnap.hasData && userSnap.data!.exists) {
                             senderName = userSnap.data!['display_name'] ?? 'Aluno';
                          }
                          return Text("Enviado por: $senderName • $dateStr", style: TextStyle(color: Colors.grey[400], fontSize: 10));
                        }
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              ),
            );
          },
        );
      }
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }

  Widget _buildDetailedCard(IconData icon, Color color, String value, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(color: _textColor, fontSize: 24, fontWeight: FontWeight.w900)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 10, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildProgressBarRow(String title, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 12)),
            Text("${(value * 100).toInt()}%", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(value: value, backgroundColor: _bgColor, color: color, minHeight: 10),
        ),
      ],
    );
  }
}