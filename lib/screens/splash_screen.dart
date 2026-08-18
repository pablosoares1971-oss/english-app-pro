import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  _navigateToLogin() async {
    // Tempo de exibição da splash (3 segundos)
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Fundo branco conforme solicitado
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- LOGO (Voxly Academy) ---
                Image.asset(
                  'assets/images/logo_app.png',
                  width: 150,
                  height: 150,
                ).animate()
                 .fade(duration: 800.ms)
                 // CORREÇÃO AQUI: Curves.easeOutBack em vez de backOut
                 .scale(delay: 200.ms, curve: Curves.easeOutBack),

                const SizedBox(height: 30),

                // --- LOADING ---
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: Color(0xFF4F46E5), // Roxo da marca
                    strokeWidth: 3,
                  ),
                ).animate().fade(delay: 500.ms),

                const SizedBox(height: 40),

                // --- TEXTO DINÂMICO ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStepText("LEARN", 800),
                    _buildStepText(" • ", 1000),
                    _buildStepText("BATTLE", 1200),
                    _buildStepText(" • ", 1400),
                    _buildStepText("EVOLVE", 1600),
                  ],
                ),
              ],
            ),
          ),
          
          // Versão do App no Rodapé
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "VOXLY ACADEMY v1.0",
                style: TextStyle(
                  // CORREÇÃO: Usando o padrão visual para evitar avisos de depreciação
                  color: Colors.grey.withValues(alpha: 0.5), 
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(delay: 2.seconds),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepText(String text, int delayMs) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF1E293B), 
        fontWeight: FontWeight.w900,
        fontSize: 12,
        letterSpacing: 1.5,
      ),
    ).animate().fadeIn(delay: delayMs.ms).slideY(begin: 0.2, end: 0);
  }
}