import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> sendErrorReport({
    required String screenName, // Ex: 'Arena' ou 'Lesson 1'
    required String description, // O que está errado
    String? questionId, // O ID da questão (opcional)
  }) async {
    try {
      await _firestore.collection('reports').add({
        'user_id': _auth.currentUser?.uid,
        'user_name': _auth.currentUser?.displayName ?? 'Agente Anônimo',
        'screen': screenName,
        'description': description,
        'question_id': questionId,
        'status': 'pendente', // Para você marcar como 'resolvido' depois
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Erro ao enviar reporte: $e");
    }
  }
}