import 'package:flutter/material.dart';
import 'story_screen.dart';

class VocabularyScreen extends StatelessWidget {
  final String userLevel;
  final String unitId; // <--- OBRIGATÓRIO

  // ATUALIZE O CONSTRUTOR AQUI:
  const VocabularyScreen({super.key, required this.userLevel, this.unitId = 'unit_01'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("BRIEFING", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            _buildContent(),
            const SizedBox(height: 60),
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => StoryScreen(userLevel: userLevel, unitId: unitId)),
                  );
                },
                child: const Text("INICIAR PRÁTICA", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (unitId == 'unit_02') {
      return const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("PREPOSITIONS", style: TextStyle(color: Colors.cyanAccent, fontSize: 28, fontWeight: FontWeight.w900)),
        SizedBox(height: 20),
        Text("IN: Dentro (In the box)", style: TextStyle(color: Colors.white, fontSize: 18)),
        SizedBox(height: 10),
        Text("ON: Sobre (On the table)", style: TextStyle(color: Colors.white, fontSize: 18)),
        SizedBox(height: 10),
        Text("UNDER: Embaixo (Under the truck)", style: TextStyle(color: Colors.white, fontSize: 18)),
      ]);
    } else if (unitId == 'unit_03') {
      return const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("ADJECTIVES", style: TextStyle(color: Colors.cyanAccent, fontSize: 28, fontWeight: FontWeight.w900)),
        SizedBox(height: 20),
        Text("Regra: Adjetivo antes do Nome.", style: TextStyle(color: Colors.white, fontSize: 18)),
        SizedBox(height: 10),
        Text("Ex: Red Car (Carro Vermelho)", style: TextStyle(color: Colors.white70, fontSize: 16)),
      ]);
    }
    return const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text("VERBO TO BE", style: TextStyle(color: Colors.cyanAccent, fontSize: 28, fontWeight: FontWeight.w900)),
      SizedBox(height: 20),
      Text("I AM (Eu sou)", style: TextStyle(color: Colors.white, fontSize: 18)),
      SizedBox(height: 10),
      Text("YOU ARE (Você é)", style: TextStyle(color: Colors.white, fontSize: 18)),
      SizedBox(height: 10),
      Text("HE IS (Ele é)", style: TextStyle(color: Colors.white, fontSize: 18)),
    ]);
  }
}