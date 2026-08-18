import 'package:flutter/material.dart';

class TrainingModule {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<Map<String, dynamic>> questions;

  TrainingModule({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.questions,
  });
}

class FixedContent {
  // AQUI VOCÊ ADICIONA QUANTOS MÓDULOS QUISER
  static List<TrainingModule> modules = [
    TrainingModule(
      id: 'basics_1', // ID único para salvar no banco
      title: 'FUNDAMENTOS ALPHA',
      icon: Icons.flag,
      color: Colors.blueAccent,
      questions: [
        {'q': 'Como se diz "Vermelho"?', 'options': ['Blue', 'Red', 'Green', 'Yellow'], 'a': 'Red'},
        {'q': 'O número "Five" é:', 'options': ['3', '4', '5', '15'], 'a': '5'},
        {'q': 'Traduza: "Good Morning"', 'options': ['Boa noite', 'Boa tarde', 'Bom dia', 'Olá'], 'a': 'Bom dia'},
        {'q': 'Qual cor é "Blue"?', 'options': ['Azul', 'Vermelho', 'Verde', 'Amarelo'], 'a': 'Azul'},
        {'q': 'Oposto de "Yes":', 'options': ['Maybe', 'No', 'Please', 'Hi'], 'a': 'No'},
      ],
    ),
    TrainingModule(
      id: 'verbs_1',
      title: 'VERBOS DE AÇÃO',
      icon: Icons.run_circle,
      color: Colors.orangeAccent,
      questions: [
        {'q': 'To Run significa:', 'options': ['Comer', 'Dormir', 'Correr', 'Andar'], 'a': 'Correr'},
        {'q': 'Qual é "Estudar"?', 'options': ['To Study', 'To Play', 'To Work', 'To Sleep'], 'a': 'To Study'},
        {'q': '"I am playing" significa:', 'options': ['Estou jogando', 'Eu joguei', 'Vou jogar', 'Eu jogo'], 'a': 'Estou jogando'},
        {'q': 'Passado de "Play":', 'options': ['Playing', 'Played', 'Plays', 'Player'], 'a': 'Played'},
        {'q': 'To Eat significa:', 'options': ['Beber', 'Comer', 'Falar', 'Ouvir'], 'a': 'Comer'},
      ],
    ),
    TrainingModule(
      id: 'grammar_1',
      title: 'GRAMÁTICA TÁTICA',
      icon: Icons.auto_stories,
      color: Colors.purpleAccent,
      questions: [
        {'q': 'Complete: She ___ happy.', 'options': ['are', 'is', 'am', 'be'], 'a': 'is'},
        {'q': 'Passado de "Go":', 'options': ['Goed', 'Gone', 'Went', 'Going'], 'a': 'Went'},
        {'q': 'Plural de "Man":', 'options': ['Mans', 'Men', 'Mens', 'Manes'], 'a': 'Men'},
        {'q': 'Qual é o artigo correto? ___ apple.', 'options': ['A', 'An', 'The', 'On'], 'a': 'An'},
        {'q': 'Eles ___ amigos.', 'options': ['is', 'am', 'are', 'be'], 'a': 'are'},
      ],
    ),
  ];
}