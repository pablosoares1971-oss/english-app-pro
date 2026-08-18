import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/audio_manager.dart'; 
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _auth = FirebaseAuth.instance;
  bool _isMusicOn = true;
  bool _isDarkMode = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    // 1. Pega o estado real do Audio Manager
    bool musicStatus = AudioManager.isMusicOn;
    
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(_auth.currentUser?.uid).get();
    bool firebaseDark = false;
    if (userDoc.exists) {
      firebaseDark = userDoc.data()?['settings_dark_mode'] ?? false;
    }

    if (mounted) {
      setState(() {
        _isMusicOn = musicStatus;
        _isDarkMode = firebaseDark;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleMusic(bool value) async {
    setState(() => _isMusicOn = value);
    await AudioManager.toggleMusic(value); 
  }

  Future<void> _toggleTheme(bool value) async {
    setState(() => _isDarkMode = value);
    await FirebaseFirestore.instance.collection('users').doc(_auth.currentUser?.uid).update({
      'settings_dark_mode': value
    });
  }

  // --- NOVA FUNÇÃO: TROCA SENHA DIRETO (SEM EMAIL) ---
  void _changePassword() {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // Obriga a clicar nos botões
      builder: (context) => AlertDialog(
        title: const Text("Alterar Senha"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Digite sua senha atual e a nova senha desejada."),
            const SizedBox(height: 20),
            TextField(
              controller: currentPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Senha Atual",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline)
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Nova Senha",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.key)
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Cancelar")
          ),
          ElevatedButton(
            onPressed: () async {
              // Validação básica
              if (currentPassCtrl.text.isEmpty || newPassCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Preencha todos os campos!"), backgroundColor: Colors.orange));
                return;
              }
              if (newPassCtrl.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("A nova senha deve ter 6+ caracteres."), backgroundColor: Colors.orange));
                return;
              }

              // Fecha o diálogo e mostra loading (opcional, mas bom pra UX)
              Navigator.pop(context); 
              
              try {
                User? user = _auth.currentUser;
                String email = user!.email!;

                // 1. RE-AUTENTICAR (O Firebase exige isso para operações sensíveis)
                AuthCredential credential = EmailAuthProvider.credential(
                  email: email, 
                  password: currentPassCtrl.text.trim()
                );
                
                await user.reauthenticateWithCredential(credential);

                // 2. ATUALIZAR A SENHA
                await user.updatePassword(newPassCtrl.text.trim());

                if (mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sucesso! Senha alterada."), backgroundColor: Colors.green));
                }
              } on FirebaseAuthException catch (e) {
                String errorMsg = "Erro ao trocar senha.";
                if (e.code == 'wrong-password') errorMsg = "Sua senha atual está incorreta.";
                if (e.code == 'weak-password') errorMsg = "A nova senha é muito fraca.";
                
                if (mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text("Confirmar Troca"),
          )
        ],
      ),
    );
  }

  void _reportProblem() {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reportar Problema"),
        content: TextField(
          controller: textController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: "Descreva o problema..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              if (textController.text.isNotEmpty) {
                await FirebaseFirestore.instance.collection('reports').add({
                  'user_id': _auth.currentUser?.uid,
                  'message': textController.text,
                  'date': FieldValue.serverTimestamp(),
                });
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enviado!"), backgroundColor: Colors.green));
                }
              }
            },
            child: const Text("Enviar"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Configurações"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSwitchTile("Música de Fundo", Icons.music_note, _isMusicOn, _toggleMusic, cardColor, textColor),
            _buildSwitchTile("Modo Noturno", Icons.dark_mode, _isDarkMode, _toggleTheme, cardColor, textColor),
            
            const SizedBox(height: 30),
            
            _buildActionTile("Alterar Senha", Icons.lock_reset, _changePassword, cardColor, textColor),
            _buildActionTile("Reportar Problema", Icons.bug_report, _reportProblem, cardColor, textColor),

            const SizedBox(height: 40),

             SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.withOpacity(0.1), foregroundColor: Colors.red, padding: const EdgeInsets.symmetric(vertical: 15)),
                onPressed: () async {
                  await _auth.signOut();
                  if (mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
                },
                icon: const Icon(Icons.logout),
                label: const Text("SAIR DA CONTA"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, IconData icon, bool value, Function(bool) onChanged, Color bg, Color? text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(15)),
      child: SwitchListTile(
        activeColor: const Color(0xFF4F46E5),
        title: Row(children: [Icon(icon, color: const Color(0xFF4F46E5)), const SizedBox(width: 15), Text(title, style: TextStyle(color: text, fontWeight: FontWeight.bold))]),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap, Color bg, Color? text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        onTap: onTap,
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: text)),
        title: Text(title, style: TextStyle(color: text, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}