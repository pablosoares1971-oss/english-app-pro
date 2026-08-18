import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../data/game_data.dart'; // Certifique-se que este arquivo existe
import 'login_screen.dart'; 

class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key});

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _coinController = TextEditingController(text: "50");
  final TextEditingController _searchController = TextEditingController();
  String _searchName = "";

  String _selectedClassId = "turma_a"; 
  // DICA: No futuro, você pode carregar isso do Firebase
  final List<String> _myClasses = ["turma_a", "turma_b", "turma_c"]; 

  // --- CORES ACADEMY ---
  final Color _primaryColor = const Color(0xFF4F46E5); // Azul Índigo
  final Color _accentColor = const Color(0xFFF59E0B);  // Âmbar
  final Color _bgColor = const Color(0xFFF3F4F6);      // Cinza Gelo
  final Color _textColor = const Color(0xFF1F2937);    // Cinza Escuro

  final List<IconData> _missionIcons = [
    Icons.shield, Icons.security, Icons.auto_stories, Icons.psychology, 
    Icons.flag, Icons.map, Icons.explore, Icons.bolt, 
    Icons.star, Icons.emoji_events, Icons.vpn_key, Icons.lock,
    Icons.school, Icons.language, Icons.translate, Icons.edit,
    Icons.science, Icons.history_edu, Icons.military_tech, Icons.rocket
  ];

  final List<Map<String, dynamic>> _iconsList = [
    {'id': 0, 'icon': Icons.person, 'color': Colors.blue}, 
    {'id': 2, 'icon': Icons.pets, 'color': Colors.orange},
    {'id': 8, 'icon': Icons.diamond, 'color': Colors.blue}, 
    {'id': 10, 'icon': Icons.vpn_key, 'color': Colors.teal},
    {'id': 3, 'icon': Icons.menu_book, 'color': Colors.indigo},
    {'id': 6, 'icon': Icons.security, 'color': Colors.blueGrey},
    {'id': 17, 'icon': Icons.favorite, 'color': Colors.redAccent},
    {'id': 15, 'icon': Icons.face, 'color': Colors.pink}, 
    {'id': 5, 'icon': Icons.smart_toy, 'color': Colors.purple},
    {'id': 7, 'icon': Icons.psychology, 'color': Colors.deepPurple},
    {'id': 12, 'icon': Icons.visibility_off, 'color': Colors.brown},
    {'id': 14, 'icon': Icons.workspace_premium, 'color': Colors.amber},
    {'id': 16, 'icon': Icons.local_florist, 'color': Colors.green},
    {'id': 18, 'icon': Icons.auto_awesome, 'color': Colors.cyan},
    {'id': 19, 'icon': Icons.stars, 'color': Colors.yellow[800]},
    {'id': 1, 'icon': Icons.sentiment_very_satisfied, 'color': Colors.amber}, 
    {'id': 4, 'icon': Icons.rocket_launch, 'color': Colors.orange},
    {'id': 9, 'icon': Icons.whatshot, 'color': Colors.deepOrange},
    {'id': 11, 'icon': Icons.military_tech, 'color': Colors.grey},
    {'id': 13, 'icon': Icons.emoji_events, 'color': Colors.amber}, 
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _coinController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Color _getUserColor(int avatarId) => _iconsList.firstWhere((e) => e['id'] == avatarId, orElse: () => _iconsList[0])['color'];
  IconData _getUserIcon(int avatarId) => _iconsList.firstWhere((e) => e['id'] == avatarId, orElse: () => _iconsList[0])['icon'];

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  Future<void> _showCreateMissionDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final linkCtrl = TextEditingController(); 
    String targetClass = _selectedClassId; 
    double xpReward = 100;
    double coinReward = 50;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: Row(children: [Icon(Icons.add_task, color: _primaryColor), const SizedBox(width: 10), Text("NOVA ATIVIDADE", style: TextStyle(color: _textColor, fontSize: 18, fontWeight: FontWeight.bold))]),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Detalhes da Tarefa", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  const SizedBox(height: 10),
                  _buildDialogTextField(titleCtrl, "Título (Ex: Trabalho de História)"),
                  const SizedBox(height: 10),
                  _buildDialogTextField(descCtrl, "Instruções", maxLines: 2),
                  const SizedBox(height: 20),
                  Text("Material de Apoio (Link)", style: TextStyle(color: _primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: linkCtrl,
                    style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: "Cole o link (Drive/PDF/YouTube)",
                      filled: true, 
                      fillColor: Colors.grey[100], 
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      prefixIcon: Icon(Icons.link, color: _primaryColor),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text("Atribuir Para:", style: TextStyle(color: _primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: targetClass, 
                    dropdownColor: Colors.white,
                    style: TextStyle(color: _textColor, fontWeight: FontWeight.bold), 
                    isExpanded: true,
                    items: [..._myClasses, "todas"].map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
                    onChanged: (v) => setState(() => targetClass = v!),
                  ),
                  const SizedBox(height: 15),
                  Text("Recompensa: ${xpReward.toInt()} XP", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  Slider(value: xpReward, min: 10, max: 500, divisions: 49, activeColor: Colors.amber, onChanged: (v) => setState(() => xpReward = v)),
                  Text("Pagamento: ${coinReward.toInt()} Coins", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                  Slider(value: coinReward, min: 0, max: 200, divisions: 20, activeColor: _primaryColor, onChanged: (v) => setState(() => coinReward = v)),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white),
                onPressed: isLoading ? null : () async {
                  if (titleCtrl.text.isEmpty) return;
                  setState(() => isLoading = true);
                  String? finalLink = linkCtrl.text.trim();
                  if (finalLink.isEmpty) finalLink = null;
                  else if (!finalLink.startsWith('http')) finalLink = "https://$finalLink";
                  
                  await FirebaseFirestore.instance.collection('missions').add({
                    'title': titleCtrl.text.trim(),
                    'description': descCtrl.text.trim(),
                    'target_class': targetClass,
                    'reward_xp': xpReward.toInt(),
                    'reward_coins': coinReward.toInt(),
                    'file_url': finalLink,
                    'file_name': finalLink != null ? "Abrir Material" : null,
                    'created_at': FieldValue.serverTimestamp(),
                    'completed_by': [],
                    'author_id': FirebaseAuth.instance.currentUser?.uid,
                  });
                  if (mounted) { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ATIVIDADE ENVIADA!"), backgroundColor: Colors.green)); }
                },
                child: isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)) : const Text("ENVIAR"),
              )
            ],
          );
        }
      ),
    );
  }

  void _showEvaluationBoard(String missionId, Map<String, dynamic> missionData) {
    String targetClass = missionData['target_class'];
    int xpReward = missionData['reward_xp'];
    int coinReward = missionData['reward_coins'];

    showModalBottomSheet(
      context: context, backgroundColor: Colors.white, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.8,
          child: Column(
            children: [
              const SizedBox(height: 15),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              Text("AVALIAR: ${missionData['title']}", style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 18)),
              Text("Turma: ${targetClass.toUpperCase()} | Valor: $xpReward XP", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              const Divider(color: Colors.grey, height: 30),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: targetClass == 'todas' 
                    ? FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots()
                    : FirebaseFirestore.instance.collection('users').where('class_id', isEqualTo: targetClass).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: _primaryColor));
                    var students = snapshot.data!.docs;
                    if (students.isEmpty) return const Center(child: Text("Nenhum aluno encontrado.", style: TextStyle(color: Colors.grey)));

                    return StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance.collection('missions').doc(missionId).snapshots(),
                      builder: (context, missionSnap) {
                        if (!missionSnap.hasData) return const SizedBox();
                        List completedBy = missionSnap.data!.get('completed_by') ?? [];

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            var studentData = students[index].data() as Map<String, dynamic>;
                            String studentId = students[index].id;
                            String name = studentData['display_name'] ?? "Aluno";
                            bool isDone = completedBy.contains(studentId);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(color: isDone ? Colors.green[50] : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: isDone ? Colors.green : Colors.grey[300]!), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
                              child: ListTile(
                                leading: CircleAvatar(backgroundColor: _getUserColor(studentData['avatar_id'] ?? 0).withOpacity(0.2), child: Icon(_getUserIcon(studentData['avatar_id'] ?? 0), color: _getUserColor(studentData['avatar_id'] ?? 0), size: 20)),
                                title: Text(name.toUpperCase(), style: TextStyle(color: isDone ? Colors.green[800] : _textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                                trailing: isDone 
                                  ? IconButton(icon: const Icon(Icons.undo, color: Colors.grey), tooltip: "Revogar", onPressed: () => _revokeMission(missionId, studentId, xpReward, coinReward))
                                  : ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 15)), onPressed: () => _approveMission(missionId, studentId, xpReward, coinReward, name), child: const Text("APROVAR")),
                              ),
                            );
                          },
                        );
                      }
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Future<void> _approveMission(String missionId, String studentId, int xp, int coins, String name) async {
    try {
      await FirebaseFirestore.instance.collection('missions').doc(missionId).update({'completed_by': FieldValue.arrayUnion([studentId])});
      await FirebaseFirestore.instance.collection('users').doc(studentId).update({'xp': FieldValue.increment(xp), 'coins': FieldValue.increment(coins), 'ranking_points': FieldValue.increment(10)});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$name Aprovado!"), backgroundColor: Colors.green, duration: const Duration(milliseconds: 500)));
    } catch (e) { print(e); }
  }

  Future<void> _revokeMission(String missionId, String studentId, int xp, int coins) async {
    try {
      await FirebaseFirestore.instance.collection('missions').doc(missionId).update({'completed_by': FieldValue.arrayRemove([studentId])});
      await FirebaseFirestore.instance.collection('users').doc(studentId).update({'xp': FieldValue.increment(-xp), 'coins': FieldValue.increment(-coins), 'ranking_points': FieldValue.increment(-10)});
    } catch (e) { print(e); }
  }

  void _showMissionEditor(GameLevel level) async {
    final docDetails = await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).collection('custom_missions').doc(level.id).get();
    final docHeader = await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).get();
    Map<String, dynamic> levelData = docDetails.exists ? docDetails.data()! : {};
    Map<String, dynamic> headerData = docHeader.exists && docHeader.data()!['mission_headers'] != null ? docHeader.data()!['mission_headers'][level.id] ?? {} : {};
    List<dynamic> questionsList = levelData['questions'] ?? [{'question': level.battleQuestion, 'options': List.from(level.battleOptions), 'answer': level.correctAnswer}];
    final briefingCtrl = TextEditingController(text: levelData['briefing'] ?? level.lessonContent);
    final titleCtrl = TextEditingController(text: headerData['title'] ?? level.title);
    final subtitleCtrl = TextEditingController(text: headerData['subtitle'] ?? level.description); 
    int selectedIconCode = headerData['icon_code'] ?? level.icon.codePoint;
    DateTime? selectedDeadline;
    if (levelData['deadline'] != null) { selectedDeadline = (levelData['deadline'] as Timestamp).toDate(); }

    if (!mounted) return;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(builder: (context, setModalState) {
          return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("EDITANDO PARA: ${_selectedClassId.toUpperCase()}", style: TextStyle(color: _accentColor, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _buildDialogTextField(titleCtrl, "Nome da Missão"),
                const SizedBox(height: 15),
                _buildDialogTextField(subtitleCtrl, "Descrição Curta"),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () async { final pickedDate = await showDatePicker(context: context, initialDate: selectedDeadline ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365))); if (pickedDate != null) setModalState(() => selectedDeadline = pickedDate); },
                  child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(10)), child: Text(selectedDeadline != null ? "Prazo: ${DateFormat('dd/MM').format(selectedDeadline!)}" : "Definir Prazo (Opcional)", style: TextStyle(color: _textColor)))),
                const SizedBox(height: 15),
                const Text("Ícone:", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(height: 50, child: ListView(scrollDirection: Axis.horizontal, children: _missionIcons.map((icon) { bool isSelected = icon.codePoint == selectedIconCode; return GestureDetector(onTap: () => setModalState(() => selectedIconCode = icon.codePoint), child: Container(margin: const EdgeInsets.only(right: 10), padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: isSelected ? _primaryColor : Colors.grey[100], shape: BoxShape.circle), child: Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 24))); }).toList())),
                const Divider(color: Colors.grey, height: 40),
                _buildDialogTextField(briefingCtrl, "BRIEFING / CONTEÚDO", maxLines: 3),
                const SizedBox(height: 15),
                for (int i = 0; i < questionsList.length; i++) _buildQuestionBlock(i, questionsList, setModalState),
                Center(child: TextButton.icon(icon: const Icon(Icons.add_circle_outline, color: Colors.green), label: const Text("ADICIONAR QUESTÃO", style: TextStyle(color: Colors.green)), onPressed: () { setModalState(() { questionsList.add({'question': '', 'options': ['', '', '', ''], 'answer': ''}); }); })),
                const SizedBox(height: 20),
                SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white), 
                onPressed: () async { 
                  showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator()));
                  try {
                    String newVersion = DateTime.now().millisecondsSinceEpoch.toString();
                    await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).collection('custom_missions').doc(level.id).set({
                      'briefing': briefingCtrl.text, 'questions': questionsList, 'deadline': selectedDeadline != null ? Timestamp.fromDate(selectedDeadline!) : null, 'reward_version': newVersion,
                    }, SetOptions(merge: true)); 
                    await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).set({
                      'mission_headers': { level.id: { 'title': titleCtrl.text, 'subtitle': subtitleCtrl.text, 'icon_code': selectedIconCode }}
                    }, SetOptions(merge: true));
                    var students = await FirebaseFirestore.instance.collection('users').where('class_id', isEqualTo: _selectedClassId).get();
                    WriteBatch batch = FirebaseFirestore.instance.batch();
                    for (var student in students.docs) { batch.update(student.reference, {'completed_units': FieldValue.arrayRemove([level.id])}); }
                    await batch.commit();
                    if (mounted) { Navigator.pop(context); Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("MISSÃO ATUALIZADA!"), backgroundColor: Colors.green)); }
                  } catch (e) { if (mounted) Navigator.pop(context); }
                }, child: const Text("SALVAR ALTERAÇÕES", style: TextStyle(fontWeight: FontWeight.bold)))),
                const SizedBox(height: 30)])));
      }),
    );
  }

  Widget _buildQuestionBlock(int index, List<dynamic> list, StateSetter setST) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15), padding: const EdgeInsets.all(15), 
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[300]!)), 
      child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("QUESTÃO ${index + 1}", style: TextStyle(color: _primaryColor, fontSize: 10, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20), onPressed: () { setST(() { list.removeAt(index); }); })]),
          TextField(onChanged: (v) => list[index]['question'] = v, controller: TextEditingController(text: list[index]['question'])..selection = TextSelection.collapsed(offset: list[index]['question'].length), style: TextStyle(color: _textColor, fontSize: 13), decoration: const InputDecoration(hintText: "Pergunta")),
          for (int opt = 0; opt < 4; opt++) TextField(onChanged: (v) => list[index]['options'][opt] = v, controller: TextEditingController(text: list[index]['options'][opt])..selection = TextSelection.collapsed(offset: list[index]['options'][opt].length), style: TextStyle(color: Colors.grey[700], fontSize: 12), decoration: InputDecoration(hintText: "Opção ${opt + 1}")),
          TextField(onChanged: (v) => list[index]['answer'] = v, controller: TextEditingController(text: list[index]['answer'])..selection = TextSelection.collapsed(offset: list[index]['answer'].length), style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold), decoration: const InputDecoration(hintText: "Resposta Correta (Exata)"))
      ])
    );
  }

  Widget _buildDialogTextField(TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: TextStyle(color: _textColor),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)
      ),
    );
  }

  void _sendClassAnnouncement() async {
    final TextEditingController _msgController = TextEditingController();
    if (!mounted) return;
    showDialog(context: context, builder: (context) => AlertDialog(backgroundColor: Colors.white, title: Text("AVISO: ${_selectedClassId.toUpperCase()}", style: TextStyle(color: _primaryColor, fontSize: 14, fontWeight: FontWeight.bold)), content: TextField(controller: _msgController, style: TextStyle(color: _textColor), decoration: const InputDecoration(hintText: "Digite a mensagem para a turma...")), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR")), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red[100], foregroundColor: Colors.red), onPressed: () async { await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).set({'announcement': {'active': false}}, SetOptions(merge: true)); Navigator.pop(context); }, child: const Text("DESLIGAR")), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white), onPressed: () async { if (_msgController.text.isNotEmpty) { await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).set({'announcement': {'text': _msgController.text, 'teacher_name': "PROFESSOR", 'active': true, 'timestamp': FieldValue.serverTimestamp()}}, SetOptions(merge: true)); Navigator.pop(context); } }, child: const Text("ENVIAR"))]));
  }

  void _showStudentMetrics(String uid, Map<String, dynamic> data) {
    int streak = data['streak'] ?? 0;
    int elo = data['ranking_points'] ?? 1000;
    bool isOnline = data['is_online'] ?? false;
    Color rarityColor = _getUserColor(data['avatar_id'] ?? 0);

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8, padding: const EdgeInsets.all(30),
        child: Column(children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 25),
            Text("RELATÓRIO INDIVIDUAL", style: TextStyle(color: rarityColor, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 10),
            Text(data['display_name']?.toUpperCase() ?? "ALUNO", style: TextStyle(color: _textColor, fontSize: 24, fontWeight: FontWeight.w900)),
            const Divider(color: Colors.grey, height: 40),
            _buildMetricRow(Icons.sensors, "Status:", isOnline ? "ONLINE" : "OFFLINE", color: isOnline ? Colors.green : Colors.grey),
            _buildMetricRow(Icons.local_fire_department, "Ofensiva:", "$streak Dias"),
            _buildMetricRow(Icons.flash_on, "Pontuação Geral:", "$elo PTS"),
            const SizedBox(height: 30),
            const Row(children: [Icon(Icons.analytics, color: Colors.grey, size: 18), SizedBox(width: 10), Text("HISTÓRICO DE TREINO", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14))]),
            const SizedBox(height: 15),
            Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('training_stats').snapshots(), builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Nenhum dado de treino registrado.", style: TextStyle(color: Colors.grey)));
                return ListView.builder(itemCount: snapshot.data!.docs.length, itemBuilder: (context, index) {
                    var stat = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                    double bestAcc = (stat['best_accuracy'] ?? 0.0).toDouble();
                    String title = stat['title'] ?? "Módulo";
                    List<dynamic> rawMistakes = stat['recent_mistakes'] ?? [];
                    Color barColor = bestAcc >= 0.7 ? Colors.green : (bestAcc >= 0.4 ? Colors.amber : Colors.red);
                    return Container(margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[200]!)), child: Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(iconColor: _primaryColor, title: Text(title, style: TextStyle(color: _textColor, fontSize: 14, fontWeight: FontWeight.bold)), subtitle: Padding(padding: const EdgeInsets.only(top: 8.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [LinearProgressIndicator(value: bestAcc, backgroundColor: Colors.grey[200], color: barColor, minHeight: 4), const SizedBox(height: 8), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(rawMistakes.isEmpty ? "ÚLTIMA TENTATIVA: 100%" : "${rawMistakes.length} ERROS", style: TextStyle(color: rawMistakes.isEmpty ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)), Text("Melhor: ${(bestAcc * 100).toInt()}%", style: const TextStyle(color: Colors.grey, fontSize: 10))])])), children: [if (rawMistakes.isNotEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(15), color: Colors.grey[100], child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text("ERROS RECENTES:", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)), const SizedBox(height: 10), ...rawMistakes.map((m) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("${m['question']}", style: TextStyle(color: _textColor, fontSize: 12)), const SizedBox(height: 5), Row(children: [const Icon(Icons.close, color: Colors.red, size: 14), const SizedBox(width: 5), Text("${m['wrong_answer']}", style: const TextStyle(color: Colors.red, fontSize: 12, decoration: TextDecoration.lineThrough)), const SizedBox(width: 15), const Icon(Icons.check, color: Colors.green, size: 14), const SizedBox(width: 5), Text("${m['correct_answer']}", style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold))])]))).toList()])) else const Padding(padding: EdgeInsets.all(15.0), child: Center(child: Text("NENHUM ERRO REGISTRADO.", style: TextStyle(color: Colors.grey, fontSize: 10))))])));
                });
            })),
            const SizedBox(height: 10), TextButton(onPressed: () => Navigator.pop(context), child: const Text("FECHAR", style: TextStyle(color: Colors.grey))),
        ]),
      ),
    );
  }

  Widget _buildMetricRow(IconData icon, String label, String value, {Color color = Colors.black}) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [Icon(icon, color: _primaryColor, size: 20), const SizedBox(width: 15), Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)), const Spacer(), Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14))]));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white, 
        elevation: 2,
        shadowColor: Colors.black12,
        title: DropdownButton<String>(
          dropdownColor: Colors.white, 
          value: _selectedClassId, 
          underline: Container(), 
          icon: Icon(Icons.arrow_drop_down, color: _primaryColor), 
          style: TextStyle(color: _textColor, fontSize: 18, fontWeight: FontWeight.w900), 
          onChanged: (String? newValue) => setState(() => _selectedClassId = newValue!), 
          items: _myClasses.map<DropdownMenuItem<String>>((String value) { return DropdownMenuItem<String>(value: value, child: Text(value.toUpperCase())); }).toList()
        ), 
        actions: [
          IconButton(icon: Icon(Icons.campaign, color: _primaryColor), onPressed: _sendClassAnnouncement), 
          
          // --- BOTAO DE SAIR CORRIGIDO ---
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red), 
            onPressed: _logout // Chama a função que navega de volta
          )
        ], 
        bottom: TabBar(
          controller: _tabController, 
          indicatorColor: _primaryColor, 
          labelColor: _primaryColor,
          unselectedLabelColor: Colors.grey,
          tabs: const [Tab(icon: Icon(Icons.manage_accounts), text: "TURMA"), Tab(icon: Icon(Icons.emoji_events), text: "RANKING"), Tab(icon: Icon(Icons.map), text: "MAPA")]
        )
      ),
      
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _accentColor,
        icon: const Icon(Icons.add_task, color: Colors.white),
        label: const Text("NOVA ATIVIDADE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: _showCreateMissionDialog,
      ),

      body: TabBarView(controller: _tabController, children: [_buildManagementTab(), _buildLeaderboardTab(), _buildMapControlTab()]),
    );
  }

  Widget _buildManagementTab() {
    return Column(children: [
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').where('class_id', isEqualTo: _selectedClassId).where('is_online', isEqualTo: true).snapshots(), 
        builder: (context, onlineSnapshot) {
          int onlineCount = onlineSnapshot.hasData ? onlineSnapshot.data!.docs.length : 0;
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').where('class_id', isEqualTo: _selectedClassId).snapshots(),
            builder: (context, totalSnapshot) {
              int total = totalSnapshot.hasData ? totalSnapshot.data!.docs.length : 0;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20), 
                color: Colors.white, 
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _buildTopStat("TOTAL ALUNOS", "$total", Icons.groups), 
                  _buildTopStat("ONLINE AGORA", "$onlineCount", Icons.sensors, color: onlineCount > 0 ? Colors.green : Colors.grey)
                ])
              );
            }
          );
        }),
      
      const SizedBox(height: 15),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Row(children: [Icon(Icons.assignment, color: Colors.orange, size: 16), SizedBox(width: 8), Text("ATIVIDADES EM ANDAMENTO", style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold))]),
      ),
      Expanded(
        flex: 3, 
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('missions').orderBy('created_at', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            var missions = snapshot.data!.docs.where((m) {
              var d = m.data() as Map<String, dynamic>;
              return d['target_class'] == _selectedClassId || d['target_class'] == 'todas';
            }).toList();

            if (missions.isEmpty) {
              return Container(margin: const EdgeInsets.symmetric(horizontal: 15), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: const Center(child: Text("Nenhuma atividade ativa.", style: TextStyle(color: Colors.grey))));
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: missions.length,
              itemBuilder: (context, index) {
                var doc = missions[index];
                var data = doc.data() as Map<String, dynamic>;
                List completed = data['completed_by'] ?? [];
                
                return Card(
                  elevation: 2,
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    leading: const Icon(Icons.assignment_late, color: Colors.orange),
                    title: Text(data['title'], style: TextStyle(color: _textColor, fontWeight: FontWeight.bold)),
                    subtitle: Text("${completed.length} alunos concluíram", style: TextStyle(color: Colors.grey[500])),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.checklist_rtl, color: Colors.green), tooltip: "Avaliar", onPressed: () => _showEvaluationBoard(doc.id, data)),
                        IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), tooltip: "Excluir", onPressed: () => FirebaseFirestore.instance.collection('missions').doc(doc.id).delete()),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      
      const Divider(color: Colors.grey, height: 1),

      Padding(padding: const EdgeInsets.all(15.0), child: Row(children: [Expanded(flex: 2, child: TextField(controller: _searchController, onChanged: (v) => setState(() => _searchName = v.toUpperCase()), style: TextStyle(color: _textColor, fontSize: 14), decoration: InputDecoration(hintText: "Buscar Aluno...", prefixIcon: Icon(Icons.search, color: _primaryColor), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)))), const SizedBox(width: 10), Expanded(child: TextField(controller: _coinController, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold), decoration: InputDecoration(hintText: "QTD", filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))))])),
      
      Expanded(
        flex: 4, 
        child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').where('class_id', isEqualTo: _selectedClassId).snapshots(), 
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: _primaryColor));
          final docs = snapshot.data!.docs.where((doc) {
            bool isNotMe = doc.id != FirebaseAuth.instance.currentUser?.uid;
            bool matches = (doc.data() as Map<String, dynamic>)['display_name']?.toString().toUpperCase().contains(_searchName) ?? true;
            return isNotMe && matches;
          }).toList();
          if (docs.isEmpty) return Center(child: Text("Nenhum aluno encontrado na $_selectedClassId", style: const TextStyle(color: Colors.grey)));
          return ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 15), itemCount: docs.length, itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            bool isOnline = data['is_online'] ?? false; 
            return GestureDetector(
              onTap: () => _showStudentMetrics(docs[index].id, data), 
              behavior: HitTestBehavior.opaque, child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]), child: Row(children: [
              Stack(alignment: Alignment.bottomRight, children: [CircleAvatar(radius: 25, backgroundColor: _getUserColor(data['avatar_id'] ?? 0).withOpacity(0.1), child: Icon(_getUserIcon(data['avatar_id'] ?? 0), color: _getUserColor(data['avatar_id'] ?? 0), size: 28)), Container(width: 12, height: 12, decoration: BoxDecoration(color: isOnline ? Colors.green : Colors.grey[300], shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))]),
              const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(data['display_name']?.toUpperCase() ?? "ALUNO", style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 14)), Text("${data['ranking_points'] ?? 1000} XP", style: const TextStyle(color: Colors.grey, fontSize: 12))])), Row(children: [IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 24), onPressed: () => _modifyCoins(docs[index].id, data['display_name'] ?? "Agente", -1)), IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.green, size: 24), onPressed: () => _modifyCoins(docs[index].id, data['display_name'] ?? "Agente", 1))])])));
          });
        }))
    ]);
  }

  Widget _buildLeaderboardTab() {
    return StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').orderBy('ranking_points', descending: true).limit(20).snapshots(), builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: _primaryColor));
        final students = snapshot.data!.docs.where((doc) => doc.id != FirebaseAuth.instance.currentUser?.uid).toList();
        if (students.isEmpty) return const Center(child: Text("SEM DADOS", style: TextStyle(color: Colors.grey)));
        return SingleChildScrollView(child: Column(children: [
            const SizedBox(height: 10), const Text("TOP 3 - ELITE GLOBAL", style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)), const SizedBox(height: 10),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: SizedBox(height: 260, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [if (students.length >= 2) _buildPodiumItem(students[1], "2", 100, Colors.grey), if (students.length >= 1) _buildPodiumItem(students[0], "1", 140, Colors.amber), if (students.length >= 3) _buildPodiumItem(students[2], "3", 80, Colors.brown)]))),
            const Divider(color: Colors.grey, height: 30),
            ListView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: students.length > 3 ? students.length - 3 : 0, itemBuilder: (context, index) {
                final agent = students[index + 3].data() as Map<String, dynamic>;
                String classId = agent['class_id'] ?? ""; 
                return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)), child: Row(children: [Text("#${index + 4}", style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold)), const SizedBox(width: 15), Icon(_getUserIcon(agent['avatar_id'] ?? 0), color: _getUserColor(agent['avatar_id'] ?? 0), size: 20), const SizedBox(width: 15), 
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(agent['display_name']?.toString().toUpperCase() ?? "ALUNO", style: TextStyle(color: _textColor, fontSize: 12, fontWeight: FontWeight.bold)), if(classId.isNotEmpty) Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)), child: Text(classId.toUpperCase(), style: TextStyle(color: _primaryColor, fontSize: 9, fontWeight: FontWeight.bold)))]), 
                  const Spacer(), Text("${agent['ranking_points'] ?? 1000} XP", style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 12))]));
            }), const SizedBox(height: 20)]));
    });
  }

  Widget _buildMapControlTab() {
    final levels = GameData.levels;
    return StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).snapshots(), builder: (context, snapshot) {
        Map<String, dynamic> data = snapshot.hasData && snapshot.data!.exists ? snapshot.data!.data() as Map<String, dynamic> : {};
        Map<String, dynamic> status = data['map_control'] ?? {};
        Map<String, dynamic> headers = data['mission_headers'] ?? {};
        return ListView.builder(padding: const EdgeInsets.all(20), itemCount: levels.length, itemBuilder: (context, index) {
            final level = levels[index]; bool isReleased = status[level.id] ?? true; 
            String title = level.title; IconData icon = level.icon;
            if (headers.containsKey(level.id)) { title = headers[level.id]['title'] ?? title; if (headers[level.id]['icon_code'] != null) { icon = IconData(headers[level.id]['icon_code'], fontFamily: 'MaterialIcons'); } }
            return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: isReleased ? _primaryColor : Colors.grey[300]!)), child: Column(children: [ListTile(leading: Icon(icon, color: isReleased ? _primaryColor : Colors.grey), title: Text(title.toUpperCase(), style: TextStyle(color: isReleased ? _textColor : Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text(isReleased ? "DISPONÍVEL" : "BLOQUEADO", style: TextStyle(color: isReleased ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)), trailing: Switch(value: isReleased, activeColor: _primaryColor, onChanged: (val) async { await FirebaseFirestore.instance.collection('classes').doc(_selectedClassId).set({'map_control': {level.id: val}}, SetOptions(merge: true)); })), Padding(padding: const EdgeInsets.symmetric(horizontal: 15), child: SizedBox(width: double.infinity, child: TextButton.icon(icon: const Icon(Icons.edit_note, size: 18), label: const Text("EDITAR CONTEÚDO", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)), style: TextButton.styleFrom(foregroundColor: _primaryColor, backgroundColor: Colors.grey[100]), onPressed: () => _showMissionEditor(level))))]));
        });
    });
  }

  Widget _buildPodiumItem(DocumentSnapshot doc, String rank, double height, Color color) {
    var data = doc.data() as Map<String, dynamic>;
    String classId = data['class_id'] ?? "";
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 4.0), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        CircleAvatar(radius: 20, backgroundColor: color, child: CircleAvatar(radius: 18, backgroundColor: Colors.white, child: Icon(_getUserIcon(data['avatar_id'] ?? 0), color: _getUserColor(data['avatar_id'] ?? 0), size: 20))),
        const SizedBox(height: 4), SizedBox(width: 80, child: Column(children: [Text(data['display_name']?.toString().toUpperCase().split(" ")[0] ?? "", textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: _textColor, fontSize: 10, fontWeight: FontWeight.bold)), if(classId.isNotEmpty) Text(classId.toUpperCase(), style: TextStyle(color: Colors.grey, fontSize: 8, fontWeight: FontWeight.w900))])),
        const SizedBox(height: 5), Container(width: 75, height: height, decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), border: Border(top: BorderSide(color: color, width: 2))), child: Center(child: Text(rank, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color))))]));
  }

  Widget _buildTopStat(String label, String value, IconData icon, {Color color = Colors.grey}) => Column(children: [Row(children: [Icon(icon, size: 14, color: color), const SizedBox(width: 5), Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold))]), Text(value, style: TextStyle(color: _textColor, fontSize: 20, fontWeight: FontWeight.w900))]);

  void _modifyCoins(String uid, String name, int m) async {
    int amt = (int.tryParse(_coinController.text) ?? 0) * m;
    if (amt == 0) return;
    final ref = FirebaseFirestore.instance.collection('users').doc(uid);
    if (m < 0) { final snap = await ref.get(); int current = snap.data()?['coins'] ?? 0; if (current + amt < 0) { await ref.update({'coins': 0}); } else { await ref.update({'coins': FieldValue.increment(amt)}); } } else { await ref.update({'coins': FieldValue.increment(amt)}); }
  }
}