import 'package:flutter/material.dart';

class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String feedback;

  Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.feedback,
  });
}

class GameLevel {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> content;
  final String lessonContent; 
  final String battleQuestion;
  final List<String> battleOptions;
  final String correctAnswer;

  GameLevel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.content,
    required this.lessonContent,
    required this.battleQuestion,
    required this.battleOptions,
    required this.correctAnswer,
  });
}

class GameData {
  static final List<GameLevel> levels = [
    GameLevel(
      id: '1', title: "First Contact", description: "Saudações e Apresentação.", icon: Icons.chat_bubble, color: Colors.cyanAccent, 
      content: ["# Protocolo de Início", "Hello: Olá (Formal).", "Hi: Oi.", "Nice to meet you.", "# Períodos do Dia", "Good Morning", "Good Afternoon", "Good Night.", "# Identidade", "I am...: Eu sou...", "My name is..."],
      lessonContent: "Nesta missão, você aprenderá a se apresentar e saudar outros agentes. Essencial para o protocolo inicial.",
      battleQuestion: "Como se diz 'Olá' de forma formal?",
      battleOptions: ["Hi", "Yo", "Hello", "Bye"],
      correctAnswer: "Hello",
    ),
    GameLevel(
      id: '2', title: "The Numbers", description: "Contagem 1 a 10.", icon: Icons.looks_one, color: Colors.cyanAccent, 
      content: ["# Decifrando Códigos", "One: 1", "Two: 2", "Three: 3", "Four: 4", "Five: 5", "Six: 6", "Seven: 7", "Eight: 8", "Nine: 9", "Ten: 10"],
      lessonContent: "Agentes precisam saber contar recursos e inimigos. Decifre os números de 1 a 10.",
      battleQuestion: "Qual é o número 'Three'?",
      battleOptions: ["1", "2", "3", "13"],
      correctAnswer: "3",
    ),
    GameLevel(
      id: '3', title: "Colors & Adjectives", description: "A regra da inversão.", icon: Icons.palette, color: Colors.cyanAccent, 
      content: ["# A Regra de Ouro", "Qualidade vem ANTES do objeto.", "Red Car: Carro Vermelho.", "Blue Sky: Céu Azul.", "Black Cat: Gato Preto."],
      lessonContent: "A regra de ouro: em inglês, a característica vem ANTES do nome. Ex: Red Car.",
      battleQuestion: "Traduza: 'Red Car'.",
      battleOptions: ["Carro Azul", "Carro Vermelho", "Vermelho Carro", "Carro Verde"],
      correctAnswer: "Carro Vermelho",
    ),
    GameLevel(
      id: '4', title: "Subject Pronouns", description: "Eu, Tu, Ele...", icon: Icons.person, color: Colors.cyanAccent, 
      content: ["# Quem é quem?", "I: Eu", "You: Você", "He: Ele (Homens)", "She: Ela (Mulheres)", "It: Ele/Ela (Coisas)", "We: Nós", "They: Eles"],
      lessonContent: "Aprenda a identificar os sujeitos da operação: I, You, He, She, It, We, They.",
      battleQuestion: "Traduza 'Ele' (Homem).",
      battleOptions: ["She", "It", "He", "They"],
      correctAnswer: "He",
    ),
    GameLevel(
      id: '5', title: "Family", description: "Graus de parentesco.", icon: Icons.family_restroom, color: Colors.cyanAccent, 
      content: ["# A Família", "Father: Pai.", "Mother: Mãe.", "Brother: Irmão.", "Sister: Irmã.", "Parents: Pais."],
      lessonContent: "Identifique os membros da sua linhagem: Father, Mother, Brother e Sister.",
      battleQuestion: "'Parents' significa:",
      battleOptions: ["Parentes", "Primos", "Pais", "Vizinhos"],
      correctAnswer: "Pais",
    ),
    GameLevel(
      id: '6', title: "Articles: A / An", description: "Um ou Uma?", icon: Icons.sort_by_alpha, color: Colors.cyanAccent, 
      content: ["# Artigos Indefinidos", "A: Antes de consoante (A Car).", "An: Antes de vogal (An Apple)."],
      lessonContent: "Regra básica: 'A' antes de som de consoante e 'An' antes de som de vogal.",
      battleQuestion: "Complete: ___ Apple.",
      battleOptions: ["A", "An", "The", "Some"],
      correctAnswer: "An",
    ),
    GameLevel(
      id: '7', title: "Food & Drink", description: "Vocabulário de sobrevivência.", icon: Icons.restaurant, color: Colors.cyanAccent, 
      content: ["# O Menu", "Water: Água.", "Coffee: Café.", "Bread: Pão.", "Cheese: Queijo.", "Apple: Maçã.", "Milk: Leite."],
      lessonContent: "Itens de sobrevivência no campo: Bread, Water, Coffee e Cheese.",
      battleQuestion: "Traduza 'Bread'.",
      battleOptions: ["Leite", "Pão", "Carne", "Queijo"],
      correctAnswer: "Pão",
    ),
    GameLevel(
      id: '8', title: "Plurals", description: "Singular e Plural.", icon: Icons.group_add, color: Colors.cyanAccent, 
      content: ["# Regra Geral", "Adicione 'S' (Cars).", "# Irregulares", "Man -> Men", "Woman -> Women", "Person -> People"],
      lessonContent: "Aprenda a lidar com multidões. A regra geral é o 'S', mas cuidado com os irregulares como People.",
      battleQuestion: "Plural de Man (Homem):",
      battleOptions: ["Mans", "Men", "Manes", "Mens"],
      correctAnswer: "Men",
    ),
    GameLevel(
      id: '9', title: "Simple Commands", description: "Imperativos.", icon: Icons.record_voice_over, color: Colors.cyanAccent, 
      content: ["# Ordens", "Stop: Pare.", "Go: Vá.", "Listen: Escute.", "Open: Abra.", "Close: Feche.", "Please: Por favor."],
      lessonContent: "Dê ordens diretas para sua equipe: Stop, Go, Listen, Open e Close.",
      battleQuestion: "Traduza 'Stop'.",
      battleOptions: ["Corra", "Pare", "Vá", "Olhe"],
      correctAnswer: "Pare",
    ),
    GameLevel(
      id: '10', title: "BOSS: GATEKEEPER", description: "Teste do Nível Recruta.", icon: Icons.security, color: Colors.redAccent, 
      content: ["# REVISÃO TÁTICA", "Teste final do MUNDO 1."],
      lessonContent: "O primeiro grande desafio. O Gatekeeper testará tudo o que você aprendeu no Mundo 1.",
      battleQuestion: "Traduza: 'A Red Apple'.",
      battleOptions: ["Uma maçã verde", "Uma maçã vermelha", "Duas maçãs", "Um carro vermelho"],
      correctAnswer: "Uma maçã vermelha",
    ),
    // ... (Mantendo todos os outros 50 níveis conforme seu código original...)
  ];

  static List<Question> getQuestionsForLevel(String levelId) {
    // Sua lógica de questões fixas aqui...
    return []; 
  }
}