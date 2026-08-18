import 'package:flutter/material.dart';

final List<Map<String, dynamic>> allUnitsData = [
  // --- MUNDO 1: O INÍCIO (Básico) ---
  {
    'id': 'unit_01',
    'title': 'Primeiros Passos',
    'icon': Icons.directions_walk,
    'color': Colors.cyanAccent,
  },
  {
    'id': 'unit_02',
    'title': 'Saudações',
    'icon': Icons.waving_hand,
    'color': Colors.cyanAccent,
  },
  {
    'id': 'unit_03',
    'title': 'Cores Básicas',
    'icon': Icons.palette,
    'color': Colors.purpleAccent,
  },
  {
    'id': 'unit_04',
    'title': 'Família',
    'icon': Icons.family_restroom,
    'color': Colors.greenAccent,
  },
  {
    'id': 'unit_05',
    'title': 'Números 1-10',
    'icon': Icons.looks_one,
    'color': Colors.amberAccent,
  },
  {
    'id': 'unit_06',
    'title': 'Comidas',
    'icon': Icons.restaurant,
    'color': Colors.orangeAccent,
  },
  {
    'id': 'unit_07',
    'title': 'Animais',
    'icon': Icons.pets,
    'color': Colors.brown,
  },
  {
    'id': 'unit_08',
    'title': 'Frutas',
    'icon': Icons.local_dining, // <--- CORRIGIDO (Era nutrition)
    'color': Colors.redAccent,
  },
  {
    'id': 'unit_09',
    'title': 'Escola',
    'icon': Icons.school,
    'color': Colors.blueAccent,
  },
  { // NÍVEL 10 - BOSS AUTOMÁTICO
    'id': 'boss_01',
    'title': 'O GUARDIÃO',
    'icon': Icons.dangerous, // <--- CORRIGIDO (Era skull)
    'color': Colors.red,
  },

  // --- MUNDO 2: O COTIDIANO (Intermediário) ---
  {
    'id': 'unit_11',
    'title': 'Verbo To Be',
    'icon': Icons.auto_awesome,
    'color': Colors.cyanAccent,
  },
  {
    'id': 'unit_12',
    'title': 'Profissões',
    'icon': Icons.work,
    'color': Colors.blueGrey,
  },
  {
    'id': 'unit_13',
    'title': 'Lugares',
    'icon': Icons.place,
    'color': Colors.green,
  },
  {
    'id': 'unit_14',
    'title': 'Roupas',
    'icon': Icons.checkroom,
    'color': Colors.pinkAccent,
  },
  {
    'id': 'unit_15',
    'title': 'Corpo Humano',
    'icon': Icons.accessibility,
    'color': Colors.deepOrange,
  },
  {
    'id': 'unit_16',
    'title': 'Sentimentos',
    'icon': Icons.emoji_emotions,
    'color': Colors.yellow,
  },
  {
    'id': 'unit_17',
    'title': 'Clima',
    'icon': Icons.cloud,
    'color': Colors.lightBlueAccent,
  },
  {
    'id': 'unit_18',
    'title': 'Esportes',
    'icon': Icons.sports_soccer,
    'color': Colors.lightGreenAccent,
  },
  {
    'id': 'unit_19',
    'title': 'Transporte',
    'icon': Icons.directions_car,
    'color': Colors.indigoAccent,
  },
  { // NÍVEL 20 - BOSS AUTOMÁTICO
    'id': 'boss_02',
    'title': 'GENERAL GRAMÁTICA',
    'icon': Icons.dangerous, // <--- CORRIGIDO (Era skull)
    'color': Colors.red,
  },

  // --- MUNDO 3: O MESTRE (Avançado) ---
  {
    'id': 'unit_21',
    'title': 'Presente Simples',
    'icon': Icons.schedule,
    'color': Colors.tealAccent,
  },
  {
    'id': 'unit_22',
    'title': 'Passado',
    'icon': Icons.history,
    'color': Colors.brown,
  },
  {
    'id': 'unit_23',
    'title': 'Futuro',
    'icon': Icons.update,
    'color': Colors.purple,
  },
  {
    'id': 'unit_24',
    'title': 'Tecnologia',
    'icon': Icons.computer,
    'color': Colors.blue,
  },
  {
    'id': 'unit_25',
    'title': 'Natureza',
    'icon': Icons.forest,
    'color': Colors.green,
  },
  {
    'id': 'unit_26',
    'title': 'Viagem',
    'icon': Icons.flight,
    'color': Colors.orange,
  },
  {
    'id': 'unit_27',
    'title': 'Dinheiro',
    'icon': Icons.attach_money,
    'color': Colors.amber,
  },
  {
    'id': 'unit_28',
    'title': 'Saúde',
    'icon': Icons.medical_services,
    'color': Colors.redAccent,
  },
  {
    'id': 'unit_29',
    'title': 'Negócios',
    'icon': Icons.business_center,
    'color': Colors.grey,
  },
  { // NÍVEL 30 - BOSS FINAL
    'id': 'boss_03',
    'title': 'O MAIS HONRADO',
    'icon': Icons.dangerous, // <--- CORRIGIDO (Era skull)
    'color': Colors.red,
  },
];