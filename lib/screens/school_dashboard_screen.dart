import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart'; // Garante a fonte bonita

class SchoolDashboardScreen extends StatefulWidget {
  const SchoolDashboardScreen({super.key});

  @override
  State<SchoolDashboardScreen> createState() => _SchoolDashboardScreenState();
}

class _SchoolDashboardScreenState extends State<SchoolDashboardScreen> {
  final _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF4F46E5); // Indigo da Voxly
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF3F4F6);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(_auth.currentUser?.uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(backgroundColor: bgColor, body: Center(child: CircularProgressIndicator(color: primaryColor)));
        }

        var userData = snapshot.data!.data() as Map<String, dynamic>;
        String role = userData['role'] ?? 'teacher';
        String name = userData['username'] ?? 'Educador';
        bool isDirector = role == 'director';

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: primaryColor, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDirector ? "DIRETORIA" : "SALA DOS PROFESSORES",
                  style: GoogleFonts.poppins(color: textColor, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Olá, $name",
                  style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 10),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- CARD DE DESTAQUE ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDirector 
                          ? [const Color(0xFF7C3AED), const Color(0xFF6D28D9)] // Roxo Diretor
                          : [const Color(0xFF4F46E5), const Color(0xFF4338CA)], // Indigo Professor
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDirector ? "Gestão Estratégica" : "Minhas Turmas",
                              style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "Acompanhe o engajamento e a evolução do XP em tempo real.",
                              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.analytics_outlined, color: Colors.white, size: 30),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 25),

                // --- ESTATÍSTICAS EM TEMPO REAL ---
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
                  builder: (context, studentSnap) {
                    if (!studentSnap.hasData) return const SizedBox();

                    var students = studentSnap.data!.docs;
                    int totalStudents = students.length;
                    
                    // Calcula média de XP
                    double totalXP = 0;
                    for (var doc in students) {
                      totalXP += (doc.data() as Map<String, dynamic>)['xp'] ?? 0;
                    }
                    int avgXP = totalStudents > 0 ? (totalXP / totalStudents).round() : 0;

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 1.5,
                      children: [
                        _buildStatCard("Alunos Ativos", "$totalStudents", Icons.groups, Colors.blue, cardColor, textColor),
                        _buildStatCard("Média de XP", "$avgXP", Icons.show_chart, const Color(0xFF22D3EE), cardColor, textColor),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 30),
                
                Text(
                  "RANKING DAS TURMAS",
                  style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
                const SizedBox(height: 15),

                // --- RANKING DE TURMAS LIMPO ---
                _buildClassRanking(cardColor, textColor),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color iconColor, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bg, 
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const Spacer(),
          Text(value, style: GoogleFonts.poppins(color: textCol, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(title, style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildClassRanking(Color cardColor, Color textColor) {
    return StreamBuilder<QuerySnapshot>(
      // Busca apenas alunos para calcular o XP das turmas
      stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: LinearProgressIndicator());

        var docs = snapshot.data!.docs;
        
        // Mapa para agrupar XP por turma: {'9A': 1500, '3B': 2300}
        Map<String, int> classXP = {};

        for (var doc in docs) {
          var data = doc.data() as Map<String, dynamic>;
          String turma = data['class'] ?? data['turma'] ?? ''; // Tenta pegar 'class' ou 'turma'
          int xp = data['xp'] ?? 0;

          // FILTRO: Ignora quem não tem turma definida
          if (turma.isNotEmpty && turma.toUpperCase() != 'SEM TURMA') {
            classXP[turma] = (classXP[turma] ?? 0) + xp;
          }
        }

        // Transforma o mapa em lista e ordena por XP (Maior para menor)
        var sortedClasses = classXP.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        if (sortedClasses.isEmpty) {
          return Center(
            child: Text("Nenhuma turma registrada ainda.", style: GoogleFonts.poppins(color: Colors.grey)),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sortedClasses.length,
          separatorBuilder: (c, i) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            var entry = sortedClasses[index];
            String turmaName = entry.key;
            int totalXP = entry.value;

            // Cores do Pódio
            Color? badgeColor;
            if (index == 0) badgeColor = const Color(0xFFFFD700); // Ouro
            else if (index == 1) badgeColor = const Color(0xFFC0C0C0); // Prata
            else if (index == 2) badgeColor = const Color(0xFFCD7F32); // Bronze
            else badgeColor = Colors.grey[800];

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: index == 0 ? Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)) : null,
              ),
              child: Row(
                children: [
                  // Ícone de Posição
                  Container(
                    width: 30, height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: badgeColor!.withOpacity(0.2)),
                    child: Text(
                      "${index + 1}º",
                      style: GoogleFonts.poppins(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      "Turma $turmaName",
                      style: GoogleFonts.poppins(color: textColor, fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.bolt, color: Colors.amber[400], size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "$totalXP XP",
                        style: GoogleFonts.poppins(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}