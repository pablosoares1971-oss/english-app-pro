import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'home_screen.dart';

class SignupScreen extends StatefulWidget {
  final bool isDirectorMode; 

  const SignupScreen({super.key, this.isDirectorMode = false});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // --- SENHAS MESTRAS (DEFINA AQUI) ---
  // Na vida real, isso ficaria no servidor, mas para o MVP funciona bem aqui.
  final String _directorSecretCode = "DIRETOR123"; // Senha para virar Diretor
  final String _teacherSecretCode = "PROFESSOR123"; // Senha para virar Professor

  // Controladores
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _classIdController = TextEditingController(); 
  final TextEditingController _accessCodeController = TextEditingController(); // Novo: Controlador do Código

  late String _selectedRole;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.isDirectorMode ? 'student' : 'teacher';
  }

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      
      // --- VALIDAÇÃO DE SEGURANÇA (O GUARDIÃO) ---
      if (!widget.isDirectorMode) {
        String inputCode = _accessCodeController.text.trim();
        
        if (_selectedRole == 'director' && inputCode != _directorSecretCode) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Código de acesso de DIRETOR inválido!"), backgroundColor: Colors.red)
          );
          return; // Para tudo, não cria conta.
        }

        if (_selectedRole == 'teacher' && inputCode != _teacherSecretCode) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Código de acesso de PROFESSOR inválido!"), backgroundColor: Colors.red)
          );
          return; // Para tudo.
        }
      }
      // ---------------------------------------------

      setState(() => _isLoading = true);

      try {
        UserCredential? userCredential;

        if (widget.isDirectorMode) {
          // Truque do app secundário para Diretor não deslogar
          FirebaseApp tempApp = await Firebase.initializeApp(
            name: 'TemporaryApp',
            options: Firebase.app().options,
          );
          
          try {
            userCredential = await FirebaseAuth.instanceFor(app: tempApp)
                .createUserWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
            );
          } finally {
            await tempApp.delete();
          }

        } else {
          // Cadastro Público
          userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
        }

        if (userCredential != null) {
          await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
            'uid': userCredential.user!.uid,
            'email': _emailController.text.trim(),
            'display_name': _nameController.text.trim(),
            'role': _selectedRole, 
            'created_at': FieldValue.serverTimestamp(),
            
            if (_selectedRole == 'student') ...{
              'xp': 0,
              'coins': 0,
              'ranking_points': 1000,
              'active_title': 'Novato',
              'avatar_id': 0,
              'class_id': _classIdController.text.trim().toUpperCase(),
              'is_online': false,
            },
            
            if (_selectedRole != 'student') ...{
              'department': 'Geral',
            }
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(widget.isDirectorMode 
                  ? "Aluno matriculado com sucesso!" 
                  : "Acesso autorizado! Conta criada."),
              backgroundColor: Colors.green,
            ));

            if (widget.isDirectorMode) {
              Navigator.pop(context); 
            } else {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
            }
          }
        }
      } on FirebaseAuthException catch (e) {
        String msg = "Erro ao cadastrar.";
        if (e.code == 'email-already-in-use') msg = "Este email já está em uso.";
        if (e.code == 'weak-password') msg = "A senha é muito fraca.";
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.isDirectorMode ? const Color(0xFF10B981) : const Color(0xFF4F46E5);
    final bgColor = const Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(widget.isDirectorMode ? Icons.person_add : Icons.security, size: 60, color: primaryColor),
                const SizedBox(height: 20),
                Text(
                  widget.isDirectorMode ? "Matricular Aluno" : "Acesso Restrito",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.isDirectorMode 
                      ? "Adicione um novo agente ao sistema."
                      : "Insira suas credenciais e código de autorização.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 40),

                // Nome
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Nome Completo",
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true, fillColor: Colors.white,
                  ),
                  validator: (v) => v!.isEmpty ? "Informe o nome" : null,
                ),
                const SizedBox(height: 15),

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Email Institucional",
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true, fillColor: Colors.white,
                  ),
                  validator: (v) => !v!.contains('@') ? "Email inválido" : null,
                ),
                const SizedBox(height: 15),

                // Senha
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Senha",
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true, fillColor: Colors.white,
                  ),
                  validator: (v) => v!.length < 6 ? "Mínimo 6 caracteres" : null,
                ),
                const SizedBox(height: 15),

                // SE FOR CADASTRO PÚBLICO (PROFESSOR/DIRETOR)
                if (!widget.isDirectorMode) ...[
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    decoration: InputDecoration(
                      labelText: "Cargo Solicitado",
                      prefixIcon: const Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true, fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'teacher', child: Text("Professor")),
                      DropdownMenuItem(value: 'director', child: Text("Diretor")),
                    ],
                    onChanged: (val) => setState(() => _selectedRole = val!),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // --- CAMPO DO CÓDIGO SECRETO ---
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(12)
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.vpn_key, color: Colors.redAccent, size: 20),
                            SizedBox(width: 10),
                            Text("AUTORIZAÇÃO NECESSÁRIA", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _accessCodeController,
                          decoration: InputDecoration(
                            labelText: "Código de Acesso da Escola",
                            hintText: "Digite a chave de segurança...",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true, fillColor: Colors.white,
                          ),
                          validator: (v) => v!.isEmpty ? "O código é obrigatório" : null,
                        ),
                      ],
                    ),
                  ),
                ],

                // SE FOR DIRETOR CADASTRANDO ALUNO
                if (widget.isDirectorMode) ...[
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: _classIdController,
                    decoration: InputDecoration(
                      labelText: "Código da Turma (Ex: 3A)",
                      prefixIcon: const Icon(Icons.class_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true, fillColor: Colors.white,
                    ),
                    validator: (v) => v!.isEmpty ? "Informe a turma" : null,
                  ),
                ],

                const SizedBox(height: 30),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                    ),
                    onPressed: _isLoading ? null : _signUp,
                    child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.isDirectorMode ? "MATRICULAR ALUNO" : "VALIDAR E CRIAR", 
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}