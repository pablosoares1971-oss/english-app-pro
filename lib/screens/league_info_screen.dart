import 'package:flutter/material.dart';

class LeagueInfoScreen extends StatelessWidget {
  const LeagueInfoScreen({super.key});

  final List<Map<String, dynamic>> _leagues = const [
    {
      'name': 'REITOR', // Antigo Lendário/Phantom
      'min': 5000,
      'max': '∞',
      'color': Colors.red,
      'icon': Icons.account_balance, // Ícone de Instituição/Universidade
      'desc': 'A autoridade máxima. Domina todo o conhecimento da academia.'
    },
    {
      'name': 'MESTRE', // Antigo Elite
      'min': 3000,
      'max': 4999,
      'color': Colors.amber,
      'icon': Icons.school, // Ícone de Capelo (Chapéu de formatura)
      'desc': 'Excelência acadêmica. Referência para todos os alunos.'
    },
    {
      'name': 'VETERANO', // Antigo Veterano/Ghost
      'min': 1500,
      'max': 2999,
      'color': Colors.purple,
      'icon': Icons.history_edu, // Ícone de Pena/Escrita antiga
      'desc': 'Experiente e sábio. Já superou inúmeros testes.'
    },
    {
      'name': 'MONITOR', // Antigo Agente/Operative
      'min': 500,
      'max': 1499,
      'color': Colors.blue,
      'icon': Icons.menu_book, // Ícone de Livro aberto
      'desc': 'Dedicado e esforçado. Está construindo sua reputação.'
    },
    {
      'name': 'CALOURO', // Antigo Novato/Recruit
      'min': 0,
      'max': 499,
      'color': Colors.grey,
      'icon': Icons.backpack, // Ícone de Mochila
      'desc': 'Recém-chegado. A jornada do aprendizado começa aqui.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    // --- CORES DINÂMICAS ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBrandColor = Theme.of(context).primaryColor;

    // Paleta Nuclear
    final bgColor = isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6);
    final cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        title: Text(
          "HIERARQUIA ESCOLAR", 
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, color: primaryBrandColor, fontSize: 18)
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryBrandColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        itemCount: _leagues.length,
        itemBuilder: (context, index) {
          final league = _leagues[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              // Borda mais sutil no modo escuro
              border: Border.all(
                color: isDark ? Colors.transparent : (league['color'] as Color).withOpacity(0.3), 
                width: 1
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5)
                )
              ]
            ),
            child: Row(
              children: [
                // ÍCONE DO ELO
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (league['color'] as Color).withOpacity(0.1),
                  ),
                  child: Icon(league['icon'], color: league['color'], size: 30),
                ),
                const SizedBox(width: 20),
                // INFORMAÇÕES
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            league['name'],
                            style: TextStyle(
                              color: league['color'],
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              letterSpacing: 1
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              // Badge de XP se adapta ao fundo
                              color: isDark ? Colors.black26 : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(8)
                            ),
                            child: Text(
                              "${league['min']} XP",
                              style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold, fontSize: 10),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        league['desc'],
                        style: TextStyle(color: textColor, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      // BARRA VISUAL DO RANGE
                      Text(
                        league['max'] != '∞' 
                          ? "Faixa: ${league['min']} - ${league['max']} XP"
                          : "Faixa: ${league['min']}+ XP (Lendário)",
                        style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}