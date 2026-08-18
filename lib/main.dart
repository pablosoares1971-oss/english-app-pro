import 'package:flutter/material.dart'; 
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'dart:io'; 
import 'utils/audio_manager.dart'; 

// IMPORTS
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/director_screen.dart'; 
import 'screens/teacher_screen.dart'; 
import 'screens/vox_agent_screen.dart'; // Importante para o Vox funcionar

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides(); 

  await Firebase.initializeApp();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await AudioManager.init();
  if (AudioManager.isMusicOn) {
    await AudioManager.playBackgroundMusic(); 
  }

  runApp(const VoxlyApp());
}

class VoxlyApp extends StatelessWidget {
  const VoxlyApp({super.key});

  // TEMA CLARO (Visual Limpo)
  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: const Color(0xFF4F46E5),
      scaffoldBackgroundColor: const Color(0xFFF3F4F6),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4F46E5), 
        brightness: Brightness.light
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
    );
  }

  // TEMA ESCURO (Visual Cyber do Vox)
  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF4F46E5),
      scaffoldBackgroundColor: const Color(0xFF0F172A), // Fundo Cyber Dark
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4F46E5), 
        brightness: Brightness.dark,
        surface: const Color(0xFF1E293B),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E293B), // AppBar Dark
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // Se não tiver usuário, manda pro Login (padrão Claro)
        if (!authSnapshot.hasData) {
           return MaterialApp(
             title: 'Voxly Academy',
             debugShowCheckedModeBanner: false,
             theme: _buildLightTheme(),
             home: const LoginScreen(), 
           );
        }

        final User user = authSnapshot.data!;

        // Escuta as configurações do usuário no Banco de Dados
        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
               return const MaterialApp(
                 debugShowCheckedModeBanner: false, 
                 home: Scaffold(body: Center(child: CircularProgressIndicator()))
               );
            }

            // 👇 AQUI ESTÁ A LÓGICA DO SEU BOTÃO
            bool isDarkMode = false;
            String role = 'student';

            if (userSnapshot.hasData && userSnapshot.data!.exists) {
              final data = userSnapshot.data!.data() as Map<String, dynamic>;
              // Lê o valor que seu botão salvou no Firebase
              isDarkMode = data['settings_dark_mode'] ?? false; 
              role = (data['role'] ?? 'student').toString().toLowerCase().trim();
            }

            // Escolhe a tela inicial
            Widget homeWidget = (role == 'director' || role == 'admin') ? const DirectorScreen() : 
                               (role == 'teacher') ? const TeacherScreen() : const HomeScreen();

            return MaterialApp(
              title: 'Voxly Academy',
              debugShowCheckedModeBanner: false,
              
              // Define os temas possíveis
              theme: _buildLightTheme(),
              darkTheme: _buildDarkTheme(),

              // 👇 A CORREÇÃO FINAL:
              // Se 'isDarkMode' for true (veio do Firebase), força o Tema Escuro.
              // Se for false, força o Tema Claro. Ignora o Android.
              themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
              
              home: homeWidget,
            );
          },
        );
      },
    );
  }
}