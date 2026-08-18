import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/game_data.dart';
import 'mission_screen.dart';

class LessonIntroScreen extends StatelessWidget {
  final String levelId;

  const LessonIntroScreen({super.key, required this.levelId});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    // Fallback: Busca o nível original se não houver internet/customização
    final level = GameData.levels.firstWhere((lvl) => lvl.id == levelId);

    // --- CORES DINÂMICAS ---
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) return Scaffold(backgroundColor: scaffoldColor, body: const Center(child: CircularProgressIndicator()));
        
        final userData = userSnapshot.data!.data() as Map<String, dynamic>;
        final String classId = userData['class_id'] ?? 'geral';

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('classes').doc(classId).snapshots(),
          builder: (context, classSnapshot) {
            
            String displayTitle = level.title;
            String displaySubtitle = level.description; 
            IconData displayIcon = level.icon;

            if (classSnapshot.hasData && classSnapshot.data!.exists) {
              var classData = classSnapshot.data!.data() as Map<String, dynamic>;
              if (classData['mission_headers'] != null && classData['mission_headers'][levelId] != null) {
                var header = classData['mission_headers'][levelId];
                displayTitle = header['title'] ?? displayTitle;
                displaySubtitle = header['subtitle'] ?? displaySubtitle;
                if (header['icon_code'] != null) {
                  displayIcon = IconData(header['icon_code'], fontFamily: 'MaterialIcons');
                }
              }
            }

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('classes').doc(classId).collection('custom_missions').doc(levelId).snapshots(),
              builder: (context, missionSnapshot) {
                
                List<String> displayContent = List.from(level.content);

                if (missionSnapshot.hasData && missionSnapshot.data!.exists) {
                  var missionData = missionSnapshot.data!.data() as Map<String, dynamic>;
                  if (missionData['briefing'] != null) {
                    displayContent = (missionData['briefing'] as String).split('\n'); 
                  }
                }

                return Scaffold(
                  backgroundColor: scaffoldColor,
                  appBar: AppBar(
                    backgroundColor: cardColor,
                    elevation: 0,
                    leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: textColor), onPressed: () => Navigator.pop(context)),
                    title: Text("DOSSIÊ: ${level.id.toUpperCase()}", style: TextStyle(color: primaryColor, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    centerTitle: true,
                  ),
                  body: SafeArea(
                    child: Column(
                      children: [
                        // --- CABEÇALHO DO BRIEFING ---
                        Container(
                          padding: const EdgeInsets.all(25),
                          color: cardColor,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                                child: Icon(displayIcon, size: 40, color: primaryColor),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(displayTitle.toUpperCase(), style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.w900)),
                                    const SizedBox(height: 5),
                                    Text(displaySubtitle, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // --- CONTEÚDO SCROLLÁVEL ---
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(20),
                            physics: const BouncingScrollPhysics(),
                            itemCount: displayContent.length,
                            itemBuilder: (context, index) {
                              return _buildLessonItem(displayContent[index], context, index);
                            },
                          ),
                        ),

                        // --- BOTÃO DE AÇÃO ---
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: cardColor, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))]),
                          child: SizedBox(
                            width: double.infinity,
                            height: 60,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 5,
                                shadowColor: primaryColor.withOpacity(0.4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              ),
                              onPressed: () {
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MissionScreen(levelId: levelId)));
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("INICIAR MISSÃO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                                  SizedBox(width: 10),
                                  Icon(Icons.arrow_forward, size: 24)
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // --- FORMATAÇÃO INTELIGENTE DE TEXTO (ADAPTÁVEL) ---
  Widget _buildLessonItem(String text, BuildContext context, int index) {
    if (text.trim().isEmpty) return const SizedBox(height: 15);

    final primaryColor = Theme.of(context).primaryColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Títulos (começam com #)
    if (text.startsWith("#")) {
      return Padding(
        padding: const EdgeInsets.only(top: 15, bottom: 10),
        child: Text(
          text.substring(1).toUpperCase(),
          style: TextStyle(color: primaryColor, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
      ).animate().fade().slideX();
    }

    // Alertas (começam com !)
    if (text.startsWith("!")) {
      return Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: isDark ? Colors.orange.withOpacity(0.1) : Colors.amber[50], 
            borderRadius: BorderRadius.circular(12), 
            border: Border.all(color: isDark ? Colors.orange.withOpacity(0.3) : Colors.amber.shade200)
        ),
        child: Row(
          children: [
            Icon(Icons.lightbulb, color: isDark ? Colors.orange : Colors.amber[800], size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text.substring(1), style: TextStyle(color: isDark ? Colors.orange[200] : Colors.amber[900], fontSize: 13, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500))),
          ],
        ),
      ).animate(delay: (50 * index).ms).fade();
    }

    // Listas (contêm :)
    if (text.contains(":")) {
      final parts = text.split(":");
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))]),
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 15, color: textColor, height: 1.5),
              children: [
                TextSpan(text: "${parts[0]}: ", style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                TextSpan(text: parts.sublist(1).join(":"), style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[700])),
              ],
            ),
          ),
        ),
      ).animate(delay: (30 * index).ms).fade();
    }

    // Texto Normal
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(color: isDark ? Colors.grey[300] : Colors.grey[800], fontSize: 16, height: 1.5),
      ),
    ).animate(delay: (30 * index).ms).fade();
  }
}