import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AssignmentsScreen extends StatefulWidget {
  final bool isTeacher;
  final String classId;

  const AssignmentsScreen({
    super.key, 
    required this.isTeacher, 
    required this.classId
  });

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  // Controladores
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  
  DateTime? _selectedDeadline;

  // Função Combo: Pega Data + Hora
  Future<void> _pickDateTime(StateSetter setModalState) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.cyanAccent,
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date == null) return;
    if (!mounted) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.cyanAccent,
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null) return;

    setModalState(() {
      _selectedDeadline = DateTime(
        date.year, 
        date.month, 
        date.day, 
        time.hour, 
        time.minute
      );
    });
  }

  void _showAddAssignmentDialog() {
    _titleController.clear();
    _descController.clear();
    _selectedDeadline = null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20, 
              left: 20, 
              right: 20, 
              top: 20
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("NOVA ORDEM DE MISSÃO (DEVER)", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 20),
                
                TextField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Título da Tarefa",
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                  ),
                ),
                const SizedBox(height: 15),
                
                TextField(
                  controller: _descController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Instruções / Descrição",
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                  ),
                ),
                const SizedBox(height: 20),

                GestureDetector(
                  onTap: () => _pickDateTime(setModalState),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: _selectedDeadline == null ? Colors.white24 : Colors.cyanAccent),
                      borderRadius: BorderRadius.circular(12),
                      color: _selectedDeadline == null ? Colors.transparent : Colors.cyanAccent.withValues(alpha: 0.1)
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.access_time, color: _selectedDeadline == null ? Colors.white54 : Colors.cyanAccent),
                        const SizedBox(width: 10),
                        Text(
                          _selectedDeadline == null 
                            ? "DEFINIR PRAZO LIMITE (DATA E HORA)" 
                            : DateFormat('dd/MM/yyyy HH:mm').format(_selectedDeadline!),
                          style: TextStyle(
                            color: _selectedDeadline == null ? Colors.white54 : Colors.cyanAccent,
                            fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
                    onPressed: () async {
                      if (_titleController.text.isEmpty || _selectedDeadline == null) return;
                      
                      // --- ESTRATÉGIA ANTI-FUSO HORÁRIO ---
                      // Salvamos a Data "Bruta" como String para exibição exata
                      String fixedTimeString = DateFormat('dd/MM/yyyy HH:mm').format(_selectedDeadline!);

                      await FirebaseFirestore.instance.collection('classes').doc(widget.classId).collection('assignments').add({
                        'title': _titleController.text,
                        'description': _descController.text,
                        'deadline': Timestamp.fromDate(_selectedDeadline!), // Mantido para ordenação
                        'deadline_string': fixedTimeString, // NOVO: Para exibição visual exata
                        'created_at': FieldValue.serverTimestamp(),
                      });

                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text("LANÇAR OPERAÇÃO", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          );
        }
      ),
    );
  }

  void _deleteAssignment(String docId) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("ABORTAR MISSÃO?", style: TextStyle(color: Colors.redAccent)),
        content: const Text("Isso removerá a tarefa para todos os alunos.", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("CANCELAR", style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('classes').doc(widget.classId).collection('assignments').doc(docId).delete();
              if (mounted) Navigator.pop(c);
            },
            child: const Text("EXCLUIR", style: TextStyle(color: Colors.white)),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(widget.isTeacher ? "CENTRAL DE OPERAÇÕES" : "DEVERES & MISSÕES", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      floatingActionButton: widget.isTeacher 
        ? FloatingActionButton(
            backgroundColor: Colors.cyanAccent,
            child: const Icon(Icons.add, color: Colors.black),
            onPressed: _showAddAssignmentDialog,
          ) 
        : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('classes').doc(widget.classId).collection('assignments').orderBy('deadline').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_turned_in, size: 60, color: Colors.white.withValues(alpha: 0.1)),
                  const SizedBox(height: 10),
                  const Text("NENHUMA OPERAÇÃO PENDENTE", style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;
              
              // --- LÓGICA DE EXIBIÇÃO BLINDADA ---
              // 1. Pega o objeto Data Real para cálculo de expiração (Lógica do sistema)
              DateTime deadlineObj = (data['deadline'] as Timestamp).toDate();
              bool isExpired = DateTime.now().isAfter(deadlineObj);

              // 2. Pega a String Fixa para Exibição (Visual)
              // Se existir 'deadline_string', usa ela. Se não (tarefas antigas), converte o objeto.
              String displayDate;
              if (data['deadline_string'] != null) {
                displayDate = data['deadline_string'];
              } else {
                displayDate = DateFormat('dd/MM/yyyy HH:mm').format(deadlineObj.toLocal());
              }
              
              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: isExpired ? Colors.redAccent.withValues(alpha: 0.3) : Colors.cyanAccent.withValues(alpha: 0.3))
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isExpired ? Colors.redAccent.withValues(alpha: 0.1) : Colors.cyanAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle
                    ),
                    child: Icon(
                      Icons.assignment, 
                      color: isExpired ? Colors.redAccent : Colors.cyanAccent
                    ),
                  ),
                  title: Text(
                    data['title'] ?? "Missão Secreta",
                    style: TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold,
                      decoration: isExpired ? TextDecoration.lineThrough : null
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text(data['description'] ?? "", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 12, color: isExpired ? Colors.redAccent : Colors.amber),
                          const SizedBox(width: 5),
                          Text(
                            displayDate, // Exibe o texto exato que foi salvo
                            style: TextStyle(
                              color: isExpired ? Colors.redAccent : Colors.amber, 
                              fontSize: 11, 
                              fontWeight: FontWeight.bold
                            ),
                          ),
                          if (isExpired) const Text(" (EXPIRADO)", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold))
                        ],
                      )
                    ],
                  ),
                  trailing: widget.isTeacher 
                    ? IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _deleteAssignment(doc.id),
                      ) 
                    : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}