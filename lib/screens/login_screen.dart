import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- IMPORTS DAS TELAS ---
import 'home_screen.dart';
import 'signup_screen.dart';
import 'director_screen.dart'; 
import 'teacher_screen.dart';  

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores de texto
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  
  // Variáveis de Estado da Tela
  bool _isLoading = false;
  bool _obscurePassword = true; 
  bool _rememberMe = false;     

  // --- FUNÇÃO DE LOGIN BLINDADA ---
  Future<void> _login() async {
    // CORREÇÃO 1: Força o fecho do teclado para não travar a UI nem ocultar mensagens de erro.
    FocusManager.instance.primaryFocus?.unfocus();

    if (_emailController.text.trim().isEmpty || _passController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, preencha email e senha!"), backgroundColor: Colors.orange)
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Autenticação no Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      if (!mounted) return;

      // CORREÇÃO 2: Adição do TIMEOUT. Evita que a aplicação fique num loading infinito se o banco de dados não responder.
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get()
          .timeout(const Duration(seconds: 10), onTimeout: () {
             throw Exception("Tempo limite excedido com o servidor. Verifique a ligação.");
          });

      if (!mounted) return;

      if (userDoc.exists) {
        // CORREÇÃO 3: Proteção avançada caso o documento venha vazio ou com campos em falta.
        final data = (userDoc.data() as Map<String, dynamic>?) ?? {};
        String role = (data['role'] ?? 'student').toString().toLowerCase().trim();

        print("LOGIN SUCESSO: Usuário ${userCredential.user!.email} tem o cargo: '$role'");

        // CORREÇÃO 4: Desligar o loading ANTES de chamar a nova tela, libertando a memória.
        if (mounted) setState(() => _isLoading = false);

        // O Redirecionamento (O "Porteiro")
        if (role == 'director' || role == 'admin') {
           Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DirectorScreen()),
          );
        } else if (role == 'teacher') {
           Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const TeacherScreen()),
          );
        } else {
           Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erro crítico: Utilizador sem ficha no banco de dados."), backgroundColor: Colors.red)
        );
        FirebaseAuth.instance.signOut();
      }

    } on FirebaseAuthException catch (e) {
      String message = "Ocorreu um erro ao entrar.";
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        message = "Email ou senha incorretos.";
      } else if (e.code == 'wrong-password') {
        message = "Senha incorreta.";
      } else if (e.code == 'invalid-email') {
        message = "O email digitado é inválido.";
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red)
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red)
        );
      }
    } finally {
      // Garante que se o processo falhar, o botão volta ao normal.
      if (mounted && _isLoading) setState(() => _isLoading = false);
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'logo',
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.school, size: 80, color: primaryColor),
                ),
              ),
              const SizedBox(height: 30),
              
              Text(
                "VOXLY ACADEMY",
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Portal Acadêmico",
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
              
              const SizedBox(height: 50),
              
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
                ),
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    labelText: "Email Institucional",
                    labelStyle: TextStyle(color: Colors.grey[600]),
                    prefixIcon: Icon(Icons.email_outlined, color: primaryColor),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
                ),
                child: TextField(
                  controller: _passController,
                  obscureText: _obscurePassword, 
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    labelText: "Senha de Acesso",
                    labelStyle: TextStyle(color: Colors.grey[600]),
                    prefixIcon: Icon(Icons.lock_outline, color: primaryColor),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    activeColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    onChanged: (val) {
                      setState(() {
                        _rememberMe = val ?? false;
                      });
                    },
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    child: Text("Manter conectado", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Funcionalidade em desenvolvimento")));
                    },
                    child: Text("Esqueceu?", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor, 
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5,
                    shadowColor: primaryColor.withOpacity(0.4),
                  ),
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading 
                    ? const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text("ENTRAR NA ACADEMIA", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ),
              
              const SizedBox(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Novo por aqui?", style: TextStyle(color: Colors.grey[600])),
                  TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupScreen()));
                    },
                    child: Text("CADASTRE-SE", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}