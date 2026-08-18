import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class MatchmakingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- 1. MATCHMAKING ALEATÓRIO (RANQUEADO) ---
  Future<String> findOrCreateMatch() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Agente não identificado!");

    DocumentSnapshot userDoc = await _db.collection('users').doc(user.uid).get();
    Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
    
    int myAvatarId = userData['avatar_id'] ?? 0;
    String myTitle = userData['active_title'] ?? 'Novato';
    String myName = userData['display_name'] ?? 'Agente';

    // Busca uma sala que esteja esperando e que NÃO tenha sido criada por mim
    final QuerySnapshot waitingRooms = await _db
        .collection('battles')
        .where('status', isEqualTo: 'waiting')
        .where('is_ranked', isEqualTo: true) // Só busca salas ranqueadas
        .limit(10) // Pega algumas para filtrar no cliente se necessário
        .get();

    // Filtra para garantir que não entro na minha própria sala antiga
    var validRooms = waitingRooms.docs.where((doc) => doc['player1_id'] != user.uid).toList();

    if (validRooms.isNotEmpty) {
      // --- ENTRAR EM SALA EXISTENTE ---
      DocumentSnapshot room = validRooms.first;
      await _db.collection('battles').doc(room.id).update({
        'player2_id': user.uid,
        'player2_name': myName,
        'player2_avatar': myAvatarId,
        'player2_title': myTitle,
        'status': 'active', // Começa o jogo
        'p1_hp': 100,
        'p2_hp': 100,
        'players': FieldValue.arrayUnion([user.uid]), // Adiciona meu ID na lista de participantes
      });
      return room.id;
    } else {
      // --- CRIAR NOVA SALA (AGUARDANDO) ---
      int firstQuestion = Random().nextInt(20);
      DocumentReference newRoom = await _db.collection('battles').add({
        'player1_id': user.uid,
        'player1_name': myName,
        'player1_avatar': myAvatarId,
        'player1_title': myTitle,
        'player2_id': '',
        'player2_name': '',
        'player2_avatar': 0,
        'player2_title': '',
        'status': 'waiting',
        'is_ranked': true, // IMPORTANTE: Vale pontos!
        'created_at': FieldValue.serverTimestamp(),
        'p1_hp': 100, 
        'p2_hp': 100,
        'current_question_index': firstQuestion,
        'winner_id': '',
        'players': [user.uid], // Lista para facilitar queries futuras
      });
      return newRoom.id;
    }
  }

  // --- 2. CRIAR DESAFIO PARA AMIGO (AMISTOSO / NÃO RANQUEADO) ---
  Future<String> startFriendlyMatch(String friendId, String friendName) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Erro de autenticação");

    DocumentSnapshot myDoc = await _db.collection('users').doc(user.uid).get();
    Map<String, dynamic> myData = myDoc.data() as Map<String, dynamic>;

    DocumentReference roomRef = await _db.collection('battles').add({
      'player1_id': user.uid,
      'player1_name': myData['display_name'] ?? 'Agente',
      'player1_avatar': myData['avatar_id'] ?? 0,
      'player1_title': myData['active_title'] ?? 'Novato',
      'invited_id': friendId,       
      'invited_name': friendName,
      'status': 'pending_invite',   
      'is_ranked': false, // IMPORTANTE: NÃO vale pontos!
      'created_at': FieldValue.serverTimestamp(),
      'p1_hp': 100,
      'p2_hp': 100,
      'current_question_index': Random().nextInt(20),
      'winner_id': '',
      'players': [user.uid, friendId], // Já vincula os dois usuários à sala
    });

    return roomRef.id;
  }

  // --- 3. ACEITAR O CONVITE ---
  Future<void> acceptChallenge(String roomId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    DocumentSnapshot myDoc = await _db.collection('users').doc(user.uid).get();
    Map<String, dynamic> myData = myDoc.data() as Map<String, dynamic>;

    await _db.collection('battles').doc(roomId).update({
      'player2_id': user.uid,
      'player2_name': myData['display_name'] ?? 'Rival',
      'player2_avatar': myData['avatar_id'] ?? 0,
      'player2_title': myData['active_title'] ?? 'Novato',
      'status': 'active', // O status muda para ativo e a tela de batalha inicia
      'invited_id': FieldValue.delete(), // Limpa o convite
    });
  }

  // --- 4. RECUSAR O CONVITE ---
  Future<void> rejectChallenge(String roomId) async {
    // Se recusar, deleta a sala. 
    // O App do desafiante vai perceber que a sala sumiu e voltará ao menu.
    await _db.collection('battles').doc(roomId).delete();
  }
}