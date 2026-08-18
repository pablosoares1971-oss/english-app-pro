import 'package:flutter/material.dart';
import 'home_screen.dart';

class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: PageView(
        children: [
          // ABA 1: O MAPA
          _buildStep(
            context,
            "MAPA DE MISSÕES",
            "Siga a trilha de unidades. Cada etapa desbloqueia novos conhecimentos essenciais para sua fluência.",
            Icons.map_outlined,
            false,
          ),
          // ABA 2: O ENSINO (NOVA)
          _buildStep(
            context,
            "APRENDIZADO NA PRÁTICA",
            "Nosso método foca na repetição inteligente. Você vai praticar escuta, escrita e gramática de forma natural.",
            Icons.school_outlined,
            false,
          ),
          // ABA 3: A ARENA
          _buildStep(
            context,
            "ARENA 1V1",
            "Coloque o que aprendeu à prova! Enfrente outros agentes em tempo real para fixar o conteúdo e subir no ranking.",
            Icons.bolt,
            true, // ÚLTIMA TELA COM BOTÃO
          ),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, String title, String desc, IconData icon, bool isLast) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: Colors.cyanAccent),
          const SizedBox(height: 40),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          const SizedBox(height: 20),
          Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 16, height: 1.5)),
          const SizedBox(height: 80),
          if (isLast)
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)), // ARREDONDAMENTO 25PX
                  elevation: 10,
                  shadowColor: Colors.cyanAccent.withValues(alpha: 0.4),
                ),
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
                child: const Text("ENTRAR NA MISSÃO", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ),
          if (!isLast)
            const Text("Arraste para continuar →", style: TextStyle(color: Colors.white24, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}