import 'dart:math';

// --- BANCO DE DADOS DE TEORIA (NOVAS AULAS) ---
final Map<String, String> _unitTheory = {
  'unit_01': """
AGENTE, PRESTE ATENÇÃO!
Para sobreviver em território internacional, o básico é vital:

1. OLÁ E TCHAU
• "Hello" ou "Hi" = Olá / Oi
• "Goodbye" ou "Bye" = Tchau

2. AFIRMAÇÃO E NEGAÇÃO
• "Yes" = Sim
• "No" = Não

3. EDUCAÇÃO BÁSICA
• "Please" = Por favor
• "Thank you" = Obrigado(a)
• "Sorry" = Desculpe

Memorize isso. Sua missão depende da comunicação inicial.
""",

  'unit_02': """
MANUAL DE PROTOCOLO: SAUDAÇÕES
O horário define como você aborda o alvo:

1. PERÍODOS DO DIA
• "Good Morning" = Bom dia (Manhã)
• "Good Afternoon" = Boa tarde
• "Good Evening" = Boa noite (Ao chegar)
• "Good Night" = Boa noite (Ao sair/dormir)

2. PERGUNTAS CHAVE
• "How are you?" = Como você está?
• Resposta segura: "I am fine" (Estou bem).

3. CORDIALIDADE
• "Nice to meet you" = Prazer em te conhecer.
""",
};

// --- BANCO DE EXERCÍCIOS (JÁ EXISTENTE) ---
final Map<String, List<Map<String, dynamic>>> _specificUnitExercises = {
  // UNIDADE 1
  'unit_01': [
    {'type': 'translate', 'question': 'Como se diz "Olá"?', 'options': ['Bye', 'Hello', 'No', 'Yes'], 'answer': 'Hello'},
    {'type': 'translate', 'question': 'Traduza "Yes":', 'options': ['Não', 'Sim', 'Talvez', 'Nunca'], 'answer': 'Sim'},
    {'type': 'translate', 'question': 'O que significa "Please"?', 'options': ['Por favor', 'Obrigado', 'De nada', 'Desculpe'], 'answer': 'Por favor'},
    {'type': 'complete', 'question': '___ (Não), I am not.', 'options': ['Yes', 'No', 'Hi', 'Please'], 'answer': 'No'},
    {'type': 'translate', 'question': 'Como se diz "Gato"?', 'options': ['Dog', 'Cat', 'Bird', 'Fish'], 'answer': 'Cat'},
    {'type': 'translate', 'question': 'Traduza "Dog":', 'options': ['Gato', 'Cachorro', 'Pássaro', 'Peixe'], 'answer': 'Cachorro'},
    {'type': 'complete', 'question': 'Hello, ___ (Adeus).', 'options': ['Thanks', 'Bye', 'Please', 'Good'], 'answer': 'Bye'},
    {'type': 'translate', 'question': 'Como se diz "Obrigado"?', 'options': ['Sorry', 'Please', 'Thank you', 'Excuse me'], 'answer': 'Thank you'},
    {'type': 'translate', 'question': 'O oposto de "Yes" é:', 'options': ['No', 'Maybe', 'Hi', 'Ok'], 'answer': 'No'},
    {'type': 'translate', 'question': 'Complete: "I am ___ (feliz)."', 'options': ['Sad', 'Happy', 'Angry', 'Tired'], 'answer': 'Happy'},
  ],

  // UNIDADE 2
  'unit_02': [
    {'type': 'translate', 'question': 'Traduza "Good Morning":', 'options': ['Boa noite', 'Boa tarde', 'Bom dia', 'Olá'], 'answer': 'Bom dia'},
    {'type': 'translate', 'question': 'Como se diz "Boa noite" (ao chegar)?', 'options': ['Good Night', 'Good Evening', 'Good Morning', 'Goodbye'], 'answer': 'Good Evening'},
    {'type': 'translate', 'question': 'Como se diz "Boa noite" (ao dormir)?', 'options': ['Good Night', 'Good Evening', 'Hello', 'Thanks'], 'answer': 'Good Night'},
    {'type': 'complete', 'question': 'How ___ you?', 'options': ['is', 'am', 'are', 'be'], 'answer': 'are'},
    {'type': 'translate', 'question': 'Responda: "I am fine"', 'options': ['Estou mal', 'Estou bem', 'Estou cansado', 'Estou triste'], 'answer': 'Estou bem'},
    {'type': 'translate', 'question': 'Traduza "Nice to meet you":', 'options': ['Prazer em te conhecer', 'Até logo', 'Bom dia', 'Como vai?'], 'answer': 'Prazer em te conhecer'},
    {'type': 'translate', 'question': '"See you later" significa:', 'options': ['Até logo', 'Bem vindo', 'Desculpe', 'Por favor'], 'answer': 'Até logo'},
    {'type': 'complete', 'question': 'What is your ___?', 'options': ['name', 'car', 'house', 'dog'], 'answer': 'name'},
    {'type': 'translate', 'question': 'Como responder "Thank you"?', 'options': ['No', 'You are welcome', 'Please', 'Sorry'], 'answer': 'You are welcome'},
    {'type': 'translate', 'question': '"Hi" é informal para:', 'options': ['Bye', 'Hello', 'Good', 'Bad'], 'answer': 'Hello'},
  ],
};

// --- FUNÇÃO PARA PEGAR A TEORIA ---
String getTheoryForUnit(String unitId) {
  return _unitTheory[unitId] ?? 
  """
DADOS CRIPTOGRAFADOS...
O Agente deve confiar em seus instintos para esta missão.
Selecione a tradução correta e preencha as lacunas com sabedoria.
Boa sorte.
  """;
}

// --- FUNÇÃO PARA PEGAR EXERCÍCIOS ---
List<Map<String, dynamic>> getExercisesForUnit(String unitId) {
  if (_specificUnitExercises.containsKey(unitId)) {
    return _specificUnitExercises[unitId]!;
  }

  // Gerador Genérico para unidades futuras
  final Random r = Random();
  List<Map<String, dynamic>> generated = [];
  List<String> nouns = ['Car', 'House', 'Apple', 'Water', 'Book', 'Pen', 'Computer', 'Phone'];
  
  for (int i = 0; i < 10; i++) {
    String word = nouns[r.nextInt(nouns.length)];
    Set<String> options = {word};
    while(options.length < 4) options.add(nouns[r.nextInt(nouns.length)]);
    
    generated.add({
      'type': 'translate',
      'question': 'Teste de Campo: Traduza "$word"',
      'options': options.toList()..shuffle(),
      'answer': word
    });
  }
  return generated;
}