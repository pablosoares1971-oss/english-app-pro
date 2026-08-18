class ProfanityFilter {
  // Lista expandida para proteção do ambiente escolar e profissional
  static final List<String> _badWords = [
    // Ofensas Comuns e Palavrões
    "caralho", "porra", "merda", "bosta", "pqp", "foda", "foder", "fodao", 
    "desgraça", "maldito", "puta", "puto", "arrombado", "filhodaputa", "fdp",
    "cacete", "caralha", "buceta", "caralhao", "cu", "cuzão", "cuzão",
    "viado", "gay", "bicha", "traveco", "vaca", "piranha", "cadela",

    // Insultos
    "idiota", "burro", "estupido", "imbecil", "lixo", "verme", "otario", 
    "trouxa", "retardado", "anormal", "lixo", "escória", "merdao",

    // Termos de Golpe/Falsidade (Proteção de Identidade)
    "admin", "administrador", "suporte", "voxly", "staff", "moderador", 
    "oficial", "gerente", "root", "sistema", "suporte_voxly", "fake",

    // Variações Leet (Escrita com números)
    "m3rd4", "b0st4", "f0d4", "p0rr4", "c4r4lh0", "v14d0", "p1r4nh4"
  ];

  static bool hasProfanity(String text) {
    if (text.isEmpty) return false;

    // 1. Converte para minúsculo
    String cleanText = text.toLowerCase();

    // 2. Normalização: Remove acentos para pegar variações como "fódá"
    cleanText = _removeAccents(cleanText);

    // 3. Limpeza Radical: Remove números e símbolos (Ex: "F.o.d.a" vira "foda")
    cleanText = cleanText.replaceAll(RegExp(r'[0-9!@#\$%^&*(),.?":{}|<> _\-\+]'), '');
    
    // 4. Verifica se alguma palavra proibida está contida no texto processado
    for (var word in _badWords) {
      if (cleanText.contains(word)) {
        return true;
      }
    }
    
    return false;
  }

  // Função auxiliar para remover acentos
  static String _removeAccents(String str) {
    var withDia = 'ÀÁÂÃÄÅàáâãäåÈÉÊËèéêëÌÍÎÏìíîïÒÓÔÕÖØòóôõöøÙÚÛÜùúûüÑñÇç';
    var withoutDia = 'AAAAAAaaaaaaEEEEeeeeIIIIiiiiOOOOOOooooooUUUUuuuuNnCc';
    for (int i = 0; i < withDia.length; i++) {
      str = str.replaceAll(withDia[i], withoutDia[i]);
    }
    return str;
  }
}