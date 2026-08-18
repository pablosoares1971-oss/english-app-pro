// lib/data/battle_questions.dart

// LEGENDA DE DIFICULDADE (d):
// 1 = Fácil (Rookie) - Vocabulário básico, Cores, Geek popular
// 2 = Médio (Agent) - Verbos comuns, Frases do dia a dia, Gramática simples
// 3 = Difícil (Legend) - Verbos irregulares, Falsos cognatos, Gramática avançada

final List<Map<String, dynamic>> allBattleQuestions = [
  // =======================================================
  // CULTURA POP, ANIMES & GAMES (GEEK ZONE)
  // =======================================================
  { 'd': 1, 'q': 'Who lives in a pineapple under the sea?', 'a': 'SpongeBob', 'opts': ['Patrick Star', 'SpongeBob', 'Squidward', 'Mr. Krabs'] },
  { 'd': 1, 'q': 'In "Naruto", what is the name of his village?', 'a': 'Konoha', 'opts': ['Konoha', 'Suna', 'Kiri', 'Kumo'] },
  { 'd': 1, 'q': 'What is the One Piece?', 'a': 'A Treasure', 'opts': ['A Map', 'A Treasure', 'A Ship', 'A Sword'] },
  { 'd': 1, 'q': 'In "Minecraft", beware of the...', 'a': 'Creeper', 'opts': ['Steve', 'Creeper', 'Pig', 'Villager'] },
  { 'd': 1, 'q': 'Goku involves into...', 'a': 'Super Saiyan', 'opts': ['Super Saiyan', 'Ninja', 'Samurai', 'Hokage'] },
  { 'd': 1, 'q': 'Who is the villain in "The Avengers"?', 'a': 'Thanos', 'opts': ['Joker', 'Thanos', 'Voldemort', 'Darth Vader'] },
  { 'd': 1, 'q': 'In "Star Wars", who is Luke\'s father?', 'a': 'Darth Vader', 'opts': ['Obi-Wan', 'Yoda', 'Darth Vader', 'Han Solo'] },
  { 'd': 1, 'q': 'Pikachu is a Pokémon of which type?', 'a': 'Electric', 'opts': ['Fire', 'Water', 'Electric', 'Grass'] },
  { 'd': 1, 'q': 'Batman lives in which city?', 'a': 'Gotham', 'opts': ['Metropolis', 'New York', 'Gotham', 'Chicago'] },
  { 'd': 2, 'q': 'Who says "I\'ll be back"?', 'a': 'Terminator', 'opts': ['Rambo', 'Terminator', 'Rocky', 'Robocop'] },
  { 'd': 2, 'q': 'In "Matrix", which pill does Neo take?', 'a': 'Red', 'opts': ['Blue', 'Red', 'Green', 'Yellow'] },
  { 'd': 1, 'q': 'Sonic the Hedgehog is...', 'a': 'Blue', 'opts': ['Red', 'Blue', 'Green', 'Yellow'] },
  { 'd': 1, 'q': 'What does Mario eat to grow bigger?', 'a': 'Mushroom', 'opts': ['Apple', 'Mushroom', 'Pizza', 'Coin'] },
  { 'd': 2, 'q': 'In "Harry Potter", Dobby is a...', 'a': 'House Elf', 'opts': ['Wizard', 'Goblin', 'House Elf', 'Giant'] },
  { 'd': 1, 'q': 'Tony Stark is also known as...', 'a': 'Iron Man', 'opts': ['Captain America', 'Iron Man', 'Thor', 'Hulk'] },
  { 'd': 2, 'q': 'What is the name of John Wick\'s dog?', 'a': 'Daisy', 'opts': ['Daisy', 'Buddy', 'Max', 'Rocky'] },
  { 'd': 2, 'q': 'Link saves the Princess ____.', 'a': 'Zelda', 'opts': ['Zelda', 'Peach', 'Daisy', 'Rosalina'] },
  { 'd': 1, 'q': 'Who is Batman\'s partner?', 'a': 'Robin', 'opts': ['Robin', 'Joker', 'Flash', 'Superman'] },
  { 'd': 1, 'q': 'In "Frozen", Elsa has ____ powers.', 'a': 'Ice', 'opts': ['Ice', 'Fire', 'Earth', 'Wind'] },
  { 'd': 2, 'q': 'Name of the toy cowboy in Toy Story?', 'a': 'Woody', 'opts': ['Woody', 'Buzz', 'Rex', 'Slinky'] },
  { 'd': 1, 'q': 'Color of the Hulk?', 'a': 'Green', 'opts': ['Green', 'Red', 'Blue', 'Purple'] },
  { 'd': 2, 'q': 'Superman is from which planet?', 'a': 'Krypton', 'opts': ['Krypton', 'Earth', 'Mars', 'Asgard'] },
  { 'd': 2, 'q': 'Thor\'s weapon is a ____.', 'a': 'Hammer', 'opts': ['Hammer', 'Sword', 'Shield', 'Bow'] },
  { 'd': 1, 'q': 'Captain America uses a ____.', 'a': 'Shield', 'opts': ['Shield', 'Gun', 'Knife', 'Helmet'] },
  { 'd': 2, 'q': 'What does "PAC-MAN" eat?', 'a': 'Dots/Ghosts', 'opts': ['Dots/Ghosts', 'Pizza', 'Burger', 'Apples'] },
  { 'd': 1, 'q': 'In "The Lion King", Simba is a ____.', 'a': 'Lion', 'opts': ['Lion', 'Tiger', 'Bear', 'Cat'] },
  { 'd': 1, 'q': 'Luffy quer ser o Rei dos ____.', 'a': 'Pirates', 'opts': ['Pirates', 'Ninjas', 'Samurais', 'Marines'] },
  { 'd': 2, 'q': 'Em Death Note, Ryuk ama ____.', 'a': 'Apples', 'opts': ['Apples', 'Bananas', 'Souls', 'Books'] },
  { 'd': 1, 'q': 'Qual a tradução de "SHADOW" (Naruto)?', 'a': 'Sombra', 'opts': ['Sombra', 'Luz', 'Fogo', 'Clone'] },
  { 'd': 1, 'q': 'Goku usa a nuvem ____.', 'a': 'Flying', 'opts': ['Flying', 'Running', 'Swimming', 'Walking'] },
  { 'd': 1, 'q': 'Saitama derrota inimigos com um ____.', 'a': 'Punch', 'opts': ['Punch', 'Kick', 'Kiss', 'Smile'] },
  { 'd': 1, 'q': 'O que significa "SWORD" em One Piece?', 'a': 'Espada', 'opts': ['Espada', 'Escudo', 'Navio', 'Tesouro'] },
  { 'd': 1, 'q': 'Tanjiro luta contra ____.', 'a': 'Demons', 'opts': ['Demons', 'Angels', 'Robots', 'Aliens'] },
  { 'd': 2, 'q': '"Fullmetal Alchemist". Metal significa:', 'a': 'Metal', 'opts': ['Metal', 'Madeira', 'Fogo', 'Ouro'] },
  { 'd': 1, 'q': 'Mario precisa salvar a ____.', 'a': 'Princess', 'opts': ['Princess', 'Queen', 'Witch', 'Dragon'] },
  { 'd': 1, 'q': 'Em Minecraft, você usa a "PICKAXE" para:', 'a': 'Minerar', 'opts': ['Minerar', 'Comer', 'Voar', 'Dormir'] },
  { 'd': 1, 'q': 'Sonic é muito ____.', 'a': 'Fast', 'opts': ['Fast', 'Slow', 'Angry', 'Sad'] },
  { 'd': 1, 'q': '"GAME OVER" significa:', 'a': 'Fim de Jogo', 'opts': ['Fim de Jogo', 'Inicio', 'Pausa', 'Vitoria'] },
  { 'd': 2, 'q': 'Em LoL, "JUNGLE" significa:', 'a': 'Selva', 'opts': ['Selva', 'Deserto', 'Cidade', 'Mar'] },
  { 'd': 2, 'q': 'Kratos é o Deus da ____.', 'a': 'War', 'opts': ['War', 'Peace', 'Love', 'Water'] },
  { 'd': 2, 'q': 'Traduzindo "SKIN" em jogos:', 'a': 'Pele/Visual', 'opts': ['Pele/Visual', 'Arma', 'Mapa', 'Dinheiro'] },
  { 'd': 1, 'q': 'Among Us: O impostor é ____.', 'a': 'Sus', 'opts': ['Sus', 'Trust', 'Blue', 'Good'] },
  { 'd': 1, 'q': 'Darth Vader é o ____ do Luke.', 'a': 'Father', 'opts': ['Father', 'Brother', 'Son', 'Uncle'] },
  { 'd': 1, 'q': 'Harry Potter é um ____.', 'a': 'Wizard', 'opts': ['Wizard', 'Muggle', 'Elf', 'Giant'] },
  { 'd': 1, 'q': 'Homem de Ferro em inglês:', 'a': 'Iron Man', 'opts': ['Iron Man', 'Gold Man', 'Steel Man', 'Bat Man'] },
  { 'd': 2, 'q': '"Winter is Coming". Winter é:', 'a': 'Inverno', 'opts': ['Inverno', 'Verão', 'Outono', 'Guerra'] },
  { 'd': 1, 'q': 'O Hulk é ____.', 'a': 'Strong', 'opts': ['Strong', 'Weak', 'Small', 'Quiet'] },
  { 'd': 1, 'q': 'Spider-Man solta ____.', 'a': 'Webs', 'opts': ['Webs', 'Fire', 'Water', 'Rocks'] },
  { 'd': 1, 'q': 'Batman vive em Gotham ____.', 'a': 'City', 'opts': ['City', 'Town', 'Village', 'Farm'] },

  // =======================================================
  // PEGADINHAS E TRADUÇÃO (MÉDIO/DIFÍCIL)
  // =======================================================
  { 'd': 3, 'q': 'Translate: "Puxar"', 'a': 'Pull', 'opts': ['Push', 'Pull', 'Put', 'Punch'] },
  { 'd': 3, 'q': 'Translate: "Empurrar"', 'a': 'Push', 'opts': ['Pull', 'Push', 'Press', 'Punch'] },
  { 'd': 3, 'q': '"Pretend" means:', 'a': 'Fingir', 'opts': ['Pretender', 'Entender', 'Fingir', 'Aprender'] },
  { 'd': 2, 'q': '"Lunch" means:', 'a': 'Almoço', 'opts': ['Lanche', 'Almoço', 'Jantar', 'Ceia'] },
  { 'd': 3, 'q': '"Parents" means:', 'a': 'Pais', 'opts': ['Parentes', 'Vizinhos', 'Pais', 'Primos'] },
  { 'd': 2, 'q': '"Library" is a place to...', 'a': 'Read books', 'opts': ['Buy books', 'Read books', 'Eat lunch', 'Sleep'] },
  { 'd': 3, 'q': 'Translate: "Novela"', 'a': 'Soap Opera', 'opts': ['Novel', 'News', 'Soap Opera', 'Book'] },
  { 'd': 3, 'q': '"Costume" means:', 'a': 'Fantasia', 'opts': ['Costume', 'Fantasia', 'Hábito', 'Roupa'] },

  // =======================================================
  // GRAMÁTICA (DIFÍCIL)
  // =======================================================
  { 'd': 2, 'q': 'Past tense of "Go"?', 'a': 'Went', 'opts': ['Goed', 'Gone', 'Went', 'Going'] },
  { 'd': 3, 'q': 'Past participle of "See"?', 'a': 'Seen', 'opts': ['Saw', 'Seen', 'Seed', 'Seeing'] },
  { 'd': 2, 'q': 'She ___ (to play) soccer everyday.', 'a': 'Plays', 'opts': ['Play', 'Plays', 'Playing', 'Played'] },
  { 'd': 2, 'q': 'We ___ (to be) happy.', 'a': 'Are', 'opts': ['Is', 'Am', 'Are', 'Be'] },
  { 'd': 3, 'q': 'I have been here ___ 2 years.', 'a': 'For', 'opts': ['Since', 'For', 'During', 'While'] },
  { 'd': 3, 'q': 'I was born ___ 1999.', 'a': 'In', 'opts': ['On', 'At', 'In', 'Of'] },
  { 'd': 3, 'q': 'See you ___ Monday.', 'a': 'On', 'opts': ['In', 'At', 'On', 'By'] },
  { 'd': 3, 'q': 'If I ___ you, I would go.', 'a': 'Were', 'opts': ['Am', 'Was', 'Were', 'Be'] },
  { 'd': 2, 'q': 'Plural of "Mouse"?', 'a': 'Mice', 'opts': ['Mouses', 'Mice', 'Mouse', 'Mices'] },
  { 'd': 2, 'q': 'Plural of "Child"?', 'a': 'Children', 'opts': ['Childs', 'Children', 'Childrens', 'Kids'] },
  { 'd': 2, 'q': 'Past tense of "Buy"?', 'a': 'Bought', 'opts': ['Buyed', 'Bought', 'Buying', 'Buys'] },
  { 'd': 3, 'q': 'Select the correct sentence:', 'a': 'He doesn\'t know', 'opts': ['He don\'t know', 'He doesn\'t know', 'He not know', 'He no know'] },
  { 'd': 2, 'q': 'O oposto de "START" (Começar):', 'a': 'Finish', 'opts': ['Finish', 'Go', 'Play', 'Win'] },
  { 'd': 1, 'q': 'Traduzindo "TO SLEEP":', 'a': 'Dormir', 'opts': ['Dormir', 'Correr', 'Comer', 'Sonhar'] },
  { 'd': 2, 'q': 'Como se diz "Eu estou feliz"?', 'a': 'I am happy', 'opts': ['I am happy', 'I is happy', 'I be happy', 'Me happy'] },
  { 'd': 2, 'q': '"She ____ pizza yesterday". (Comer)', 'a': 'Ate', 'opts': ['Ate', 'Eat', 'Eats', 'Eating'] },
  { 'd': 1, 'q': 'Traduzindo "TO FIGHT":', 'a': 'Lutar', 'opts': ['Lutar', 'Voar', 'Cantar', 'Dançar'] },
  { 'd': 1, 'q': 'O que você faz com um "BOOK"?', 'a': 'Read', 'opts': ['Read', 'Eat', 'Drive', 'Wear'] },
  { 'd': 2, 'q': 'O passado de "SEE" (Ver):', 'a': 'Saw', 'opts': ['Saw', 'Seed', 'Seen', 'Sea'] },
  { 'd': 3, 'q': '"RUN" no passado:', 'a': 'Ran', 'opts': ['Ran', 'Runned', 'Runing', 'Rune'] },

  // =======================================================
  // VOCABULÁRIO DIVERSO (FÁCIL/MÉDIO)
  // =======================================================
  { 'd': 2, 'q': 'Opposite of "Always"?', 'a': 'Never', 'opts': ['Never', 'Sometimes', 'Often', 'Forever'] },
  { 'd': 2, 'q': 'Opposite of "Heavy"?', 'a': 'Light', 'opts': ['Strong', 'Light', 'Big', 'Fat'] },
  { 'd': 1, 'q': 'Translate: "Café da manhã"', 'a': 'Breakfast', 'opts': ['Lunch', 'Dinner', 'Breakfast', 'Snack'] },
  { 'd': 2, 'q': 'Translate: "Sobremesa"', 'a': 'Dessert', 'opts': ['Desert', 'Dessert', 'Candy', 'Sweet'] },
  { 'd': 2, 'q': 'Translate: "Terça-feira"', 'a': 'Tuesday', 'opts': ['Thursday', 'Tuesday', 'Wednesday', 'Friday'] },
  { 'd': 2, 'q': 'Translate: "Quinta-feira"', 'a': 'Thursday', 'opts': ['Tuesday', 'Thursday', 'Wednesday', 'Friday'] },
  { 'd': 1, 'q': 'Which one is a fruit?', 'a': 'Strawberry', 'opts': ['Carrot', 'Potato', 'Strawberry', 'Onion'] },
  { 'd': 2, 'q': 'Translate: "Espelho"', 'a': 'Mirror', 'opts': ['Glass', 'Wall', 'Mirror', 'Window'] },
  { 'd': 2, 'q': 'My sister\'s son is my...', 'a': 'Nephew', 'opts': ['Cousin', 'Nephew', 'Uncle', 'Brother'] },
  { 'd': 2, 'q': 'My mother\'s sister is my...', 'a': 'Aunt', 'opts': ['Aunt', 'Niece', 'Cousin', 'Grandma'] },
  { 'd': 1, 'q': 'Where do you sleep?', 'a': 'Bedroom', 'opts': ['Kitchen', 'Bedroom', 'Bathroom', 'Garage'] },
  { 'd': 1, 'q': 'What is a "Shark"?', 'a': 'Tubarão', 'opts': ['Pássaro', 'Tubarão', 'Peixe', 'Gato'] },
  { 'd': 1, 'q': 'Qual cor é "BLUE"?', 'a': 'Azul', 'opts': ['Azul', 'Vermelho', 'Amarelo', 'Verde'] },
  { 'd': 1, 'q': '"MOON" fica no céu à:', 'a': 'Night', 'opts': ['Night', 'Day', 'Morning', 'Afternoon'] },
  { 'd': 1, 'q': 'Oposto de "BIG":', 'a': 'Small', 'opts': ['Small', 'Tall', 'Huge', 'Fat'] },
  { 'd': 1, 'q': '"FIRE" significa:', 'a': 'Fogo', 'opts': ['Fogo', 'Agua', 'Terra', 'Ar'] },
  { 'd': 1, 'q': 'Traduzindo "WATER":', 'a': 'Água', 'opts': ['Água', 'Terra', 'Fogo', 'Pedra'] },
  { 'd': 1, 'q': 'O animal "CAT" faz:', 'a': 'Meow', 'opts': ['Meow', 'Woof', 'Moo', 'Oink'] },
  { 'd': 1, 'q': 'Oposto de "HOT":', 'a': 'Cold', 'opts': ['Cold', 'Warm', 'Fire', 'Sun'] },
  { 'd': 1, 'q': 'Traduzindo "KING":', 'a': 'Rei', 'opts': ['Rei', 'Rainha', 'Principe', 'Bobo'] },
  { 'd': 2, 'q': '"I ____ a teacher." (Verbo To Be)', 'a': 'Am', 'opts': ['Am', 'Is', 'Are', 'Be'] },
  { 'd': 2, 'q': '"They ____ friends." (Verbo To Be)', 'a': 'Are', 'opts': ['Are', 'Is', 'Am', 'Was'] },
  { 'd': 2, 'q': 'Plural de "MAN":', 'a': 'Men', 'opts': ['Men', 'Mans', 'Manes', 'Boys'] },
  { 'd': 1, 'q': 'Como se diz "Obrigado"?', 'a': 'Thank you', 'opts': ['Thank you', 'Please', 'Sorry', 'Hello'] },
  { 'd': 2, 'q': 'Significado de "ALWAYS":', 'a': 'Sempre', 'opts': ['Sempre', 'Nunca', 'As vezes', 'Talvez'] },
  { 'd': 2, 'q': 'Significado de "NEVER":', 'a': 'Nunca', 'opts': ['Nunca', 'Sempre', 'Hoje', 'Amanhã'] },
  { 'd': 1, 'q': '"DOOR" significa:', 'a': 'Porta', 'opts': ['Porta', 'Janela', 'Parede', 'Chão'] },
  { 'd': 1, 'q': 'Você usa "SHOES" nos:', 'a': 'Feet', 'opts': ['Feet', 'Hands', 'Head', 'Legs'] },
  { 'd': 2, 'q': '"BRAIN" serve para:', 'a': 'Think', 'opts': ['Think', 'Run', 'Eat', 'See'] },
  { 'd': 1, 'q': 'Traduzindo "GHOST":', 'a': 'Fantasma', 'opts': ['Fantasma', 'Monstro', 'Zumbi', 'Vampiro'] },
  { 'd': 1, 'q': 'John Wick ama seu ____.', 'a': 'Dog', 'opts': ['Dog', 'Cat', 'Bird', 'Fish'] },
  { 'd': 1, 'q': 'Oposto de "WIN" (Vencer):', 'a': 'Lose', 'opts': ['Lose', 'Play', 'Game', 'Score'] },
  { 'd': 2, 'q': 'Traduzindo "WALL":', 'a': 'Parede', 'opts': ['Parede', 'Chão', 'Teto', 'Porta'] },
  { 'd': 2, 'q': 'Em RPG, "HP" é:', 'a': 'Health', 'opts': ['Health', 'Magic', 'Power', 'Speed'] },
  { 'd': 2, 'q': 'Em RPG, "XP" é:', 'a': 'Experience', 'opts': ['Experience', 'Extra Power', 'Exit', 'Execution'] },

  // =======================================================
  // CONHECIMENTOS GERAIS (MÉDIO)
  // =======================================================
  { 'd': 2, 'q': 'Capital of the USA?', 'a': 'Washington D.C.', 'opts': ['New York', 'Los Angeles', 'Washington D.C.', 'Miami'] },
  { 'd': 2, 'q': 'Capital of England?', 'a': 'London', 'opts': ['Paris', 'London', 'Dublin', 'Manchester'] },
  { 'd': 1, 'q': 'Which language is spoken in Brazil?', 'a': 'Portuguese', 'opts': ['Spanish', 'Portuguese', 'English', 'Italian'] },
  { 'd': 2, 'q': 'How many days in a week?', 'a': 'Seven', 'opts': ['Five', 'Six', 'Seven', 'Eight'] },
  { 'd': 2, 'q': 'The sun rises in the...', 'a': 'East', 'opts': ['West', 'North', 'South', 'East'] },
  { 'd': 3, 'q': 'Water boils at...', 'a': '100°C', 'opts': ['50°C', '90°C', '100°C', '200°C'] },
  { 'd': 2, 'q': 'What is the biggest planet?', 'a': 'Jupiter', 'opts': ['Earth', 'Mars', 'Jupiter', 'Saturn'] },

  // =======================================================
  // PROFISSÕES (JOBS)
  // =======================================================
  { 'd': 2, 'q': 'Who flies a plane?', 'a': 'Pilot', 'opts': ['Pilot', 'Driver', 'Captain', 'Cook'] },
  { 'd': 2, 'q': 'Who cooks food in a restaurant?', 'a': 'Chef', 'opts': ['Chef', 'Waiter', 'Manager', 'Boss'] },
  { 'd': 2, 'q': 'Who helps sick people?', 'a': 'Doctor', 'opts': ['Doctor', 'Teacher', 'Lawyer', 'Artist'] },
  { 'd': 2, 'q': 'Who puts out fires?', 'a': 'Firefighter', 'opts': ['Firefighter', 'Policeman', 'Soldier', 'Guard'] },
  { 'd': 1, 'q': 'Who teaches students?', 'a': 'Teacher', 'opts': ['Teacher', 'Student', 'Principal', 'Coach'] },
  { 'd': 2, 'q': 'Who acts in movies?', 'a': 'Actor', 'opts': ['Actor', 'Singer', 'Dancer', 'Writer'] },
  { 'd': 3, 'q': 'Who designs buildings?', 'a': 'Architect', 'opts': ['Architect', 'Builder', 'Engineer', 'Painter'] },
  { 'd': 2, 'q': 'Who fixes teeth?', 'a': 'Dentist', 'opts': ['Dentist', 'Doctor', 'Nurse', 'Surgeon'] },
  { 'd': 2, 'q': 'Who travels to space?', 'a': 'Astronaut', 'opts': ['Astronaut', 'Alien', 'Pilot', 'Scientist'] },
  { 'd': 3, 'q': 'Who defends people in court?', 'a': 'Lawyer', 'opts': ['Lawyer', 'Judge', 'Police', 'Guard'] },

  // =======================================================
  // CORPO HUMANO (HUMAN BODY)
  // =======================================================
  { 'd': 1, 'q': 'You see with your...', 'a': 'Eyes', 'opts': ['Eyes', 'Ears', 'Nose', 'Mouth'] },
  { 'd': 1, 'q': 'You hear with your...', 'a': 'Ears', 'opts': ['Ears', 'Eyes', 'Hands', 'Feet'] },
  { 'd': 1, 'q': 'You smell with your...', 'a': 'Nose', 'opts': ['Nose', 'Mouth', 'Eyes', 'Fingers'] },
  { 'd': 1, 'q': 'You walk with your...', 'a': 'Legs', 'opts': ['Legs', 'Arms', 'Hands', 'Neck'] },
  { 'd': 1, 'q': 'Traduzindo "HEAD":', 'a': 'Cabeça', 'opts': ['Cabeça', 'Mão', 'Pé', 'Braço'] },
  { 'd': 2, 'q': 'Traduzindo "HEART":', 'a': 'Coração', 'opts': ['Coração', 'Pulmão', 'Estômago', 'Cérebro'] },
  { 'd': 2, 'q': 'Traduzindo "FINGER":', 'a': 'Dedo', 'opts': ['Dedo', 'Unha', 'Mão', 'Braço'] },
  { 'd': 2, 'q': 'Traduzindo "TOOTH":', 'a': 'Dente', 'opts': ['Dente', 'Língua', 'Boca', 'Lábio'] },
  { 'd': 1, 'q': 'Traduzindo "HAIR":', 'a': 'Cabelo', 'opts': ['Cabelo', 'Careca', 'Chapéu', 'Cabeça'] },
  { 'd': 2, 'q': 'Traduzindo "BLOOD":', 'a': 'Sangue', 'opts': ['Sangue', 'Osso', 'Pele', 'Músculo'] },

  // =======================================================
  // CLIMA E TEMPO
  // =======================================================
  { 'd': 1, 'q': '"Rain" means:', 'a': 'Chuva', 'opts': ['Chuva', 'Sol', 'Vento', 'Neve'] },
  { 'd': 2, 'q': '"Snow" means:', 'a': 'Neve', 'opts': ['Neve', 'Gelo', 'Chuva', 'Granizo'] },
  { 'd': 2, 'q': '"Wind" means:', 'a': 'Vento', 'opts': ['Vento', 'Ar', 'Nuvem', 'Tempestade'] },
  { 'd': 2, 'q': '"Cloud" means:', 'a': 'Nuvem', 'opts': ['Nuvem', 'Céu', 'Sol', 'Lua'] },
  { 'd': 1, 'q': '"Hot" is the opposite of:', 'a': 'Cold', 'opts': ['Cold', 'Warm', 'Cool', 'Freezing'] },
  { 'd': 2, 'q': 'How many minutes in an hour?', 'a': '60', 'opts': ['60', '30', '100', '24'] },
  { 'd': 2, 'q': 'How many hours in a day?', 'a': '24', 'opts': ['24', '12', '48', '60'] },
  { 'd': 1, 'q': 'Traduzindo "YESTERDAY":', 'a': 'Ontem', 'opts': ['Ontem', 'Hoje', 'Amanhã', 'Agora'] },
  { 'd': 1, 'q': 'Traduzindo "TOMORROW":', 'a': 'Amanhã', 'opts': ['Amanhã', 'Hoje', 'Ontem', 'Depois'] },
  { 'd': 1, 'q': 'Traduzindo "NOW":', 'a': 'Agora', 'opts': ['Agora', 'Depois', 'Antes', 'Nunca'] },
  { 'd': 1, 'q': 'Traduzindo "SUMMER":', 'a': 'Verão', 'opts': ['Verão', 'Inverno', 'Outono', 'Primavera'] },
  { 'd': 1, 'q': 'Traduzindo "WINTER":', 'a': 'Inverno', 'opts': ['Inverno', 'Verão', 'Outono', 'Primavera'] },
  { 'd': 2, 'q': 'Traduzindo "SPRING":', 'a': 'Primavera', 'opts': ['Primavera', 'Verão', 'Inverno', 'Chuva'] },
  { 'd': 1, 'q': 'Traduzindo "WEEK":', 'a': 'Semana', 'opts': ['Semana', 'Mês', 'Ano', 'Dia'] },
  { 'd': 1, 'q': 'Traduzindo "YEAR":', 'a': 'Ano', 'opts': ['Ano', 'Mês', 'Dia', 'Hora'] },
  { 'd': 1, 'q': 'Traduzindo "MONTH":', 'a': 'Mês', 'opts': ['Mês', 'Ano', 'Dia', 'Minuto'] },
  { 'd': 2, 'q': 'December is usually ____ (in USA).', 'a': 'Cold', 'opts': ['Cold', 'Hot', 'Warm', 'Dry'] },
  { 'd': 2, 'q': 'How many months in a year?', 'a': '12', 'opts': ['12', '10', '6', '24'] },
  { 'd': 2, 'q': 'Day after Friday is...', 'a': 'Saturday', 'opts': ['Saturday', 'Sunday', 'Monday', 'Thursday'] },
  { 'd': 2, 'q': 'Day before Sunday is...', 'a': 'Saturday', 'opts': ['Saturday', 'Friday', 'Monday', 'Tuesday'] },

  // =======================================================
  // CASA E OBJETOS
  // =======================================================
  { 'd': 1, 'q': 'Where do you cook food?', 'a': 'Kitchen', 'opts': ['Kitchen', 'Bedroom', 'Bathroom', 'Garage'] },
  { 'd': 1, 'q': 'Where do you take a shower?', 'a': 'Bathroom', 'opts': ['Bathroom', 'Living Room', 'Garden', 'Attic'] },
  { 'd': 1, 'q': 'You sleep on a ____.', 'a': 'Bed', 'opts': ['Bed', 'Table', 'Desk', 'Sink'] },
  { 'd': 2, 'q': 'Traduzindo "FRIDGE":', 'a': 'Geladeira', 'opts': ['Geladeira', 'Fogão', 'Microondas', 'Pia'] },
  { 'd': 1, 'q': 'Traduzindo "TABLE":', 'a': 'Mesa', 'opts': ['Mesa', 'Cadeira', 'Sofá', 'Tapete'] },
  { 'd': 2, 'q': 'Traduzindo "WINDOW":', 'a': 'Janela', 'opts': ['Janela', 'Porta', 'Parede', 'Telhado'] },
  { 'd': 2, 'q': 'You watch TV in the ____.', 'a': 'Living Room', 'opts': ['Living Room', 'Bathroom', 'Closet', 'Hall'] },
  { 'd': 1, 'q': 'Traduzindo "CHAIR":', 'a': 'Cadeira', 'opts': ['Cadeira', 'Banco', 'Mesa', 'Cama'] },
  { 'd': 1, 'q': 'Traduzindo "KEY":', 'a': 'Chave', 'opts': ['Chave', 'Cadeado', 'Porta', 'Sino'] },
  { 'd': 2, 'q': 'Traduzindo "CLOCK":', 'a': 'Relógio', 'opts': ['Relógio', 'Tempo', 'Calendário', 'Alarme'] },

  // =======================================================
  // ROUPAS E ACESSÓRIOS
  // =======================================================
  { 'd': 1, 'q': 'You wear this on your feet:', 'a': 'Shoes', 'opts': ['Shoes', 'Gloves', 'Hat', 'Scarf'] },
  { 'd': 1, 'q': 'Traduzindo "SHIRT":', 'a': 'Camisa', 'opts': ['Camisa', 'Calça', 'Saia', 'Vestido'] },
  { 'd': 1, 'q': 'Traduzindo "PANTS":', 'a': 'Calça', 'opts': ['Calça', 'Shorts', 'Meia', 'Cinto'] },
  { 'd': 1, 'q': 'You wear this on your head:', 'a': 'Hat', 'opts': ['Hat', 'Shoe', 'Belt', 'Ring'] },
  { 'd': 2, 'q': 'Traduzindo "GLASSES":', 'a': 'Óculos', 'opts': ['Óculos', 'Vidro', 'Lente', 'Olho'] },
  { 'd': 2, 'q': 'Traduzindo "DRESS":', 'a': 'Vestido', 'opts': ['Vestido', 'Saia', 'Blusa', 'Casaco'] },
  { 'd': 2, 'q': 'You use this when it is cold:', 'a': 'Jacket', 'opts': ['Jacket', 'T-shirt', 'Sandals', 'Shorts'] },
  { 'd': 2, 'q': 'Traduzindo "RING":', 'a': 'Anel', 'opts': ['Anel', 'Colar', 'Brinco', 'Pulseira'] },
  { 'd': 2, 'q': 'Traduzindo "SOCKS":', 'a': 'Meias', 'opts': ['Meias', 'Sapatos', 'Luvas', 'Botas'] },
  { 'd': 3, 'q': 'Men usually wear a ____ at weddings.', 'a': 'Suit', 'opts': ['Suit', 'Pajamas', 'Swimsuit', 'Uniform'] },

  // =======================================================
  // ESCOLA E ESTUDO
  // =======================================================
  { 'd': 1, 'q': 'You write with a ____.', 'a': 'Pen', 'opts': ['Pen', 'Eraser', 'Ruler', 'Bag'] },
  { 'd': 2, 'q': 'Traduzindo "NOTEBOOK":', 'a': 'Caderno', 'opts': ['Caderno', 'Livro', 'Mesa', 'Lousa'] },
  { 'd': 1, 'q': 'Traduzindo "TEACHER":', 'a': 'Professor(a)', 'opts': ['Professor(a)', 'Aluno(a)', 'Diretor(a)', 'Faxineiro(a)'] },
  { 'd': 2, 'q': 'Traduzindo "HOMEWORK":', 'a': 'Lição de casa', 'opts': ['Lição de casa', 'Trabalho', 'Prova', 'Férias'] },
  { 'd': 2, 'q': 'You use this to correct mistakes:', 'a': 'Eraser', 'opts': ['Eraser', 'Pencil', 'Pen', 'Glue'] },
  { 'd': 2, 'q': 'Traduzindo "RULER":', 'a': 'Régua', 'opts': ['Régua', 'Caneta', 'Lápis', 'Tesoura'] },
  { 'd': 1, 'q': 'Traduzindo "SCHOOL":', 'a': 'Escola', 'opts': ['Escola', 'Hospital', 'Banco', 'Parque'] },
  { 'd': 2, 'q': 'Subject with numbers:', 'a': 'Math', 'opts': ['Math', 'History', 'English', 'Art'] },
  { 'd': 2, 'q': 'Subject about the past:', 'a': 'History', 'opts': ['History', 'Science', 'Math', 'Geography'] },
  { 'd': 1, 'q': 'Traduzindo "STUDENT":', 'a': 'Aluno', 'opts': ['Aluno', 'Professor', 'Diretor', 'Pai'] },

  // =======================================================
  // TECNOLOGIA E INTERNET
  // =======================================================
  { 'd': 2, 'q': 'Traduzindo "KEYBOARD":', 'a': 'Teclado', 'opts': ['Teclado', 'Mouse', 'Tela', 'Botão'] },
  { 'd': 2, 'q': 'Traduzindo "SCREEN":', 'a': 'Tela', 'opts': ['Tela', 'Vidro', 'Câmera', 'Cabo'] },
  { 'd': 2, 'q': 'Traduzindo "PASSWORD":', 'a': 'Senha', 'opts': ['Senha', 'Login', 'Nome', 'Código'] },
  { 'd': 1, 'q': 'You use a ____ to click.', 'a': 'Mouse', 'opts': ['Mouse', 'Rat', 'Cat', 'Pad'] },
  { 'd': 2, 'q': 'Traduzindo "FILE":', 'a': 'Arquivo', 'opts': ['Arquivo', 'Pasta', 'Lixo', 'Papel'] },
  { 'd': 1, 'q': '"WiFi" connects you to the ____.', 'a': 'Internet', 'opts': ['Internet', 'Power', 'Water', 'Gas'] },
  { 'd': 3, 'q': 'Traduzindo "BATTERY":', 'a': 'Bateria', 'opts': ['Bateria', 'Tomada', 'Fio', 'Luz'] },
  { 'd': 1, 'q': 'To save a game, click ____.', 'a': 'Save', 'opts': ['Save', 'Exit', 'Play', 'Stop'] },
  { 'd': 2, 'q': 'Traduzindo "HEADPHONES":', 'a': 'Fones de ouvido', 'opts': ['Fones de ouvido', 'Microfone', 'Caixa de som', 'Rádio'] },
  { 'd': 2, 'q': 'Traduzindo "MESSAGE":', 'a': 'Mensagem', 'opts': ['Mensagem', 'Ligação', 'Foto', 'Vídeo'] },

  // =======================================================
  // FAMÍLIA
  // =======================================================
  { 'd': 2, 'q': 'Traduzindo "GRANDMOTHER":', 'a': 'Avó', 'opts': ['Avó', 'Mãe', 'Tia', 'Irmã'] },
  { 'd': 2, 'q': 'Traduzindo "GRANDFATHER":', 'a': 'Avô', 'opts': ['Avô', 'Pai', 'Tio', 'Irmão'] },
  { 'd': 2, 'q': 'Traduzindo "HUSBAND":', 'a': 'Marido', 'opts': ['Marido', 'Esposa', 'Filho', 'Namorado'] },
  { 'd': 2, 'q': 'Traduzindo "WIFE":', 'a': 'Esposa', 'opts': ['Esposa', 'Marido', 'Filha', 'Namorada'] },
  { 'd': 1, 'q': 'Traduzindo "DAUGHTER":', 'a': 'Filha', 'opts': ['Filha', 'Filho', 'Irmã', 'Mãe'] },
  { 'd': 1, 'q': 'Traduzindo "SON":', 'a': 'Filho', 'opts': ['Filho', 'Sol', 'Tio', 'Pai'] },
  { 'd': 3, 'q': 'Your uncle\'s wife is your ____.', 'a': 'Aunt', 'opts': ['Aunt', 'Sister', 'Cousin', 'Niece'] },
  { 'd': 3, 'q': 'Traduzindo "PARENTS" (Cuidado!):', 'a': 'Pais', 'opts': ['Pais', 'Parentes', 'Primos', 'Vizinhos'] },
  { 'd': 3, 'q': 'Traduzindo "RELATIVES":', 'a': 'Parentes', 'opts': ['Parentes', 'Relatórios', 'Amigos', 'Pais'] },
  { 'd': 1, 'q': 'A "BABY" is very ____.', 'a': 'Young', 'opts': ['Young', 'Old', 'Tall', 'Fast'] },

  // =======================================================
  // EMOÇÕES
  // =======================================================
  { 'd': 2, 'q': 'Traduzindo "ANGRY":', 'a': 'Bravo/Raiva', 'opts': ['Bravo/Raiva', 'Fome', 'Sono', 'Medo'] },
  { 'd': 1, 'q': 'Traduzindo "SAD":', 'a': 'Triste', 'opts': ['Triste', 'Feliz', 'Cansado', 'Doente'] },
  { 'd': 2, 'q': 'Traduzindo "SCARED":', 'a': 'Assustado', 'opts': ['Assustado', 'Corajoso', 'Rápido', 'Lento'] },
  { 'd': 3, 'q': 'Traduzindo "BORED":', 'a': 'Entediado', 'opts': ['Entediado', 'Ocupado', 'Feliz', 'Bravo'] },
  { 'd': 2, 'q': 'Traduzindo "SICK":', 'a': 'Doente', 'opts': ['Doente', 'Saudável', 'Forte', 'Rico'] },
  { 'd': 1, 'q': 'If you smile, you are ____.', 'a': 'Happy', 'opts': ['Happy', 'Sad', 'Cry', 'Mad'] },
  { 'd': 1, 'q': 'If you cry, you are ____.', 'a': 'Sad', 'opts': ['Sad', 'Happy', 'Funny', 'Good'] },
  { 'd': 1, 'q': 'Traduzindo "LOVE":', 'a': 'Amor', 'opts': ['Amor', 'Ódio', 'Vida', 'Paz'] },
  { 'd': 2, 'q': 'Traduzindo "TIRED":', 'a': 'Cansado', 'opts': ['Cansado', 'Ativo', 'Forte', 'Esperto'] },
  { 'd': 2, 'q': 'Traduzindo "SLEEPY":', 'a': 'Com sono', 'opts': ['Com sono', 'Dormindo', 'Acordado', 'Sonho'] },

  // =======================================================
  // CORES E FORMAS
  // =======================================================
  { 'd': 1, 'q': 'Traduzindo "RED":', 'a': 'Vermelho', 'opts': ['Vermelho', 'Azul', 'Verde', 'Roxo'] },
  { 'd': 1, 'q': 'Traduzindo "GREEN":', 'a': 'Verde', 'opts': ['Verde', 'Cinza', 'Preto', 'Branco'] },
  { 'd': 1, 'q': 'Traduzindo "YELLOW":', 'a': 'Amarelo', 'opts': ['Amarelo', 'Laranja', 'Rosa', 'Marrom'] },
  { 'd': 1, 'q': 'Traduzindo "BLACK":', 'a': 'Preto', 'opts': ['Preto', 'Branco', 'Cinza', 'Escuro'] },
  { 'd': 1, 'q': 'Traduzindo "WHITE":', 'a': 'Branco', 'opts': ['Branco', 'Preto', 'Claro', 'Neve'] },
  { 'd': 2, 'q': 'A ball is a ____.', 'a': 'Circle', 'opts': ['Circle', 'Square', 'Triangle', 'Star'] },
  { 'd': 2, 'q': 'A box is usually a ____.', 'a': 'Square', 'opts': ['Square', 'Circle', 'Line', 'Dot'] },
  { 'd': 1, 'q': 'Traduzindo "PINK":', 'a': 'Rosa', 'opts': ['Rosa', 'Roxo', 'Vermelho', 'Lilas'] },
  { 'd': 1, 'q': 'Traduzindo "ORANGE":', 'a': 'Laranja', 'opts': ['Laranja', 'Amarelo', 'Vermelho', 'Fruta'] },
  { 'd': 1, 'q': 'Traduzindo "PURPLE":', 'a': 'Roxo', 'opts': ['Roxo', 'Azul', 'Rosa', 'Preto'] },

  // =======================================================
  // ESPORTES (SPORTS) ⚽🏀
  // =======================================================
  { 'd': 1, 'q': 'Brazil is famous for ____.', 'a': 'Soccer', 'opts': ['Soccer', 'Rugby', 'Cricket', 'Hockey'] },
  { 'd': 1, 'q': 'In basketball, you throw the ball in a ____.', 'a': 'Basket', 'opts': ['Basket', 'Goal', 'Net', 'Hole'] },
  { 'd': 2, 'q': 'Traduzindo "SWIMMING":', 'a': 'Natação', 'opts': ['Natação', 'Corrida', 'Pulo', 'Mergulho'] },
  { 'd': 2, 'q': 'Traduzindo "RUNNING":', 'a': 'Corrida', 'opts': ['Corrida', 'Caminhada', 'Salto', 'Dança'] },
  { 'd': 2, 'q': 'Traduzindo "TEAM":', 'a': 'Time', 'opts': ['Time', 'Jogo', 'Bola', 'Campo'] },
  { 'd': 1, 'q': 'Neymar plays ____.', 'a': 'Soccer', 'opts': ['Soccer', 'Tennis', 'Golf', 'Volleyball'] },
  { 'd': 1, 'q': 'Traduzindo "GYM":', 'a': 'Academia', 'opts': ['Academia', 'Escola', 'Loja', 'Parque'] },
  { 'd': 2, 'q': 'Traduzindo "PLAYER":', 'a': 'Jogador', 'opts': ['Jogador', 'Juiz', 'Técnico', 'Torcedor'] },
  { 'd': 2, 'q': 'The person who controls the game is the ____.', 'a': 'Referee', 'opts': ['Referee', 'Player', 'Coach', 'Fan'] },
  { 'd': 1, 'q': 'Traduzindo "BALL":', 'a': 'Bola', 'opts': ['Bola', 'Rede', 'Gol', 'Chute'] },
  { 'd': 2, 'q': 'Traduzindo "WINNER":', 'a': 'Vencedor', 'opts': ['Vencedor', 'Perdedor', 'Empate', 'Jogo'] },
  { 'd': 2, 'q': 'Traduzindo "LOSE":', 'a': 'Perder', 'opts': ['Perder', 'Ganhar', 'Jogar', 'Correr'] },
  { 'd': 3, 'q': 'Traduzindo "CHAMPIONSHIP":', 'a': 'Campeonato', 'opts': ['Campeonato', 'Time', 'Troféu', 'Medalha'] },
  { 'd': 2, 'q': 'You wear ____ to run.', 'a': 'Sneakers', 'opts': ['Sneakers', 'Boots', 'Sandals', 'Heels'] },
  { 'd': 1, 'q': 'Traduzindo "GOAL":', 'a': 'Gol/Objetivo', 'opts': ['Gol/Objetivo', 'Ouro', 'Bom', 'Vai'] },

  // =======================================================
  // MÚSICA E ARTES (MUSIC & ARTS) 🎸🎨
  // =======================================================
  { 'd': 1, 'q': 'Traduzindo "SINGER":', 'a': 'Cantor(a)', 'opts': ['Cantor(a)', 'Dançarino', 'Ator', 'Pintor'] },
  { 'd': 2, 'q': 'Traduzindo "SONG":', 'a': 'Música/Canção', 'opts': ['Música/Canção', 'Som', 'Rádio', 'Cantor'] },
  { 'd': 1, 'q': 'Michael Jackson is the King of ____.', 'a': 'Pop', 'opts': ['Pop', 'Rock', 'Jazz', 'Blues'] },
  { 'd': 2, 'q': 'Traduzindo "GUITAR":', 'a': 'Violão/Guitarra', 'opts': ['Violão/Guitarra', 'Bateria', 'Baixo', 'Piano'] },
  { 'd': 2, 'q': 'Traduzindo "DRUMS":', 'a': 'Bateria', 'opts': ['Bateria', 'Tambor', 'Flauta', 'Violino'] },
  { 'd': 1, 'q': 'Traduzindo "DANCE":', 'a': 'Dança', 'opts': ['Dança', 'Música', 'Festa', 'Show'] },
  { 'd': 2, 'q': 'Who plays the piano?', 'a': 'Pianist', 'opts': ['Pianist', 'Singer', 'Drummer', 'Guitarist'] },
  { 'd': 2, 'q': 'Traduzindo "PAINTING":', 'a': 'Pintura', 'opts': ['Pintura', 'Desenho', 'Foto', 'Filme'] },
  { 'd': 3, 'q': 'Traduzindo "STAGE":', 'a': 'Palco', 'opts': ['Palco', 'Show', 'Luz', 'Som'] },
  { 'd': 2, 'q': 'Traduzindo "LOUD":', 'a': 'Alto (Som)', 'opts': ['Alto (Som)', 'Baixo', 'Silêncio', 'Rápido'] },
  { 'd': 2, 'q': 'Oposto de "LOUD":', 'a': 'Quiet', 'opts': ['Quiet', 'Noise', 'Music', 'Sound'] },
  { 'd': 2, 'q': 'Traduzindo "BAND":', 'a': 'Banda', 'opts': ['Banda', 'Solo', 'Dupla', 'Trio'] },
  { 'd': 3, 'q': 'Traduzindo "LYRICS":', 'a': 'Letra (Música)', 'opts': ['Letra (Música)', 'Som', 'Ritmo', 'Melodia'] },
  { 'd': 2, 'q': 'Traduzindo "VOICE":', 'a': 'Voz', 'opts': ['Voz', 'Som', 'Grito', 'Fala'] },
  { 'd': 1, 'q': 'Justin Bieber is from ____.', 'a': 'Canada', 'opts': ['Canada', 'USA', 'UK', 'Australia'] },

  // =======================================================
  // CIÊNCIA E ESPAÇO (SCIENCE & SPACE) 🚀🔬
  // =======================================================
  { 'd': 2, 'q': 'Traduzindo "EARTH":', 'a': 'Terra', 'opts': ['Terra', 'Marte', 'Lua', 'Sol'] },
  { 'd': 2, 'q': 'Traduzindo "SPACE":', 'a': 'Espaço', 'opts': ['Espaço', 'Céu', 'Nuvem', 'Estrela'] },
  { 'd': 1, 'q': 'The closest star to Earth is the ____.', 'a': 'Sun', 'opts': ['Sun', 'Moon', 'Mars', 'Alpha'] },
  { 'd': 2, 'q': 'Traduzindo "MOON":', 'a': 'Lua', 'opts': ['Lua', 'Sol', 'Céu', 'Luz'] },
  { 'd': 3, 'q': 'H2O is the formula for ____.', 'a': 'Water', 'opts': ['Water', 'Air', 'Fire', 'Gas'] },
  { 'd': 2, 'q': 'Traduzindo "SCIENCE":', 'a': 'Ciência', 'opts': ['Ciência', 'História', 'Arte', 'Matemática'] },
  { 'd': 3, 'q': 'Traduzindo "GRAVITY":', 'a': 'Gravidade', 'opts': ['Gravidade', 'Peso', 'Força', 'Ar'] },
  { 'd': 2, 'q': 'Humans breathe ____.', 'a': 'Oxygen', 'opts': ['Oxygen', 'Helium', 'Carbon', 'Gold'] },
  { 'd': 2, 'q': 'Traduzindo "FIRE":', 'a': 'Fogo', 'opts': ['Fogo', 'Gelo', 'Vento', 'Terra'] },
  { 'd': 3, 'q': 'Traduzindo "LIGHT":', 'a': 'Luz/Leve', 'opts': ['Luz/Leve', 'Escuro', 'Pesado', 'Noite'] },
  { 'd': 3, 'q': 'Traduzindo "DARK":', 'a': 'Escuro', 'opts': ['Escuro', 'Claro', 'Luz', 'Dia'] },
  { 'd': 2, 'q': 'Traduzindo "PLANET":', 'a': 'Planeta', 'opts': ['Planeta', 'Planta', 'Plano', 'Prato'] },
  { 'd': 2, 'q': 'Traduzindo "ROBOT":', 'a': 'Robô', 'opts': ['Robô', 'Humano', 'Alien', 'Monstro'] },
  { 'd': 3, 'q': 'Traduzindo "ENGINEER":', 'a': 'Engenheiro', 'opts': ['Engenheiro', 'Médico', 'Professor', 'Cientista'] },
  { 'd': 3, 'q': 'NASA is from which country?', 'a': 'USA', 'opts': ['USA', 'Russia', 'China', 'India'] },

  // =======================================================
  // ADJETIVOS E OPOSTOS (ADJECTIVES) 🤏🐘
  // =======================================================
  { 'd': 1, 'q': 'Opposite of "Good":', 'a': 'Bad', 'opts': ['Bad', 'Nice', 'Cool', 'Fine'] },
  { 'd': 1, 'q': 'Opposite of "Open":', 'a': 'Closed', 'opts': ['Closed', 'Door', 'Out', 'In'] },
  { 'd': 2, 'q': 'Traduzindo "EXPENSIVE":', 'a': 'Caro', 'opts': ['Caro', 'Barato', 'Rico', 'Pobre'] },
  { 'd': 2, 'q': 'Traduzindo "CHEAP":', 'a': 'Barato', 'opts': ['Barato', 'Caro', 'Dinheiro', 'Preço'] },
  { 'd': 2, 'q': 'Traduzindo "DIRTY":', 'a': 'Sujo', 'opts': ['Sujo', 'Limpo', 'Novo', 'Velho'] },
  { 'd': 2, 'q': 'Traduzindo "CLEAN":', 'a': 'Limpo', 'opts': ['Limpo', 'Sujo', 'Arrumado', 'Bagunçado'] },
  { 'd': 2, 'q': 'Opposite of "Hard":', 'a': 'Soft/Easy', 'opts': ['Soft/Easy', 'Bad', 'Strong', 'Heavy'] },
  { 'd': 2, 'q': 'Traduzindo "FULL":', 'a': 'Cheio', 'opts': ['Cheio', 'Vazio', 'Fome', 'Sede'] },
  { 'd': 2, 'q': 'Traduzindo "EMPTY":', 'a': 'Vazio', 'opts': ['Vazio', 'Cheio', 'Limpo', 'Sujo'] },
  { 'd': 1, 'q': 'Traduzindo "NEW":', 'a': 'Novo', 'opts': ['Novo', 'Velho', 'Jovem', 'Atual'] },
  { 'd': 1, 'q': 'Traduzindo "OLD":', 'a': 'Velho', 'opts': ['Velho', 'Novo', 'Jovem', 'Bebê'] },
  { 'd': 3, 'q': 'Traduzindo "BUSY":', 'a': 'Ocupado', 'opts': ['Ocupado', 'Livre', 'Rápido', 'Lento'] },
  { 'd': 3, 'q': 'Traduzindo "FREE":', 'a': 'Livre/Grátis', 'opts': ['Livre/Grátis', 'Preso', 'Caro', 'Pago'] },
  { 'd': 2, 'q': 'Traduzindo "IMPORTANT":', 'a': 'Importante', 'opts': ['Importante', 'Chato', 'Legal', 'Simples'] },
  { 'd': 2, 'q': 'Traduzindo "DIFFERENT":', 'a': 'Diferente', 'opts': ['Diferente', 'Igual', 'Mesmo', 'Parecido'] },

  // =======================================================
  // VERBOS NO PASSADO (IRREGULAR VERBS) 🕒
  // =======================================================
  { 'd': 2, 'q': 'Past of "Eat":', 'a': 'Ate', 'opts': ['Ate', 'Eated', 'Eating', 'Eaten'] },
  { 'd': 2, 'q': 'Past of "Drink":', 'a': 'Drank', 'opts': ['Drank', 'Drinked', 'Drunk', 'Drinking'] },
  { 'd': 2, 'q': 'Past of "Run":', 'a': 'Ran', 'opts': ['Ran', 'Runned', 'Runing', 'Runs'] },
  { 'd': 3, 'q': 'Past of "Speak":', 'a': 'Spoke', 'opts': ['Spoke', 'Speaked', 'Spoken', 'Speaking'] },
  { 'd': 3, 'q': 'Past of "Write":', 'a': 'Wrote', 'opts': ['Wrote', 'Writed', 'Written', 'Writing'] },
  { 'd': 2, 'q': 'Past of "Make":', 'a': 'Made', 'opts': ['Made', 'Maked', 'Making', 'Makes'] },
  { 'd': 2, 'q': 'Past of "Do":', 'a': 'Did', 'opts': ['Did', 'Doed', 'Done', 'Doing'] },
  { 'd': 2, 'q': 'Past of "Have":', 'a': 'Had', 'opts': ['Had', 'Haved', 'Has', 'Having'] },
  { 'd': 3, 'q': 'Past of "Buy":', 'a': 'Bought', 'opts': ['Bought', 'Buyed', 'Buying', 'Buys'] },
  { 'd': 3, 'q': 'Past of "Think":', 'a': 'Thought', 'opts': ['Thought', 'Thinked', 'Thinking', 'Thinks'] },
  { 'd': 2, 'q': 'Past of "Sleep":', 'a': 'Slept', 'opts': ['Slept', 'Sleeped', 'Sleeping', 'Sleeps'] },
  { 'd': 2, 'q': 'Past of "Come":', 'a': 'Came', 'opts': ['Came', 'Comed', 'Coming', 'Comes'] },
  { 'd': 3, 'q': 'Past of "Give":', 'a': 'Gave', 'opts': ['Gave', 'Gived', 'Giving', 'Given'] },
  { 'd': 3, 'q': 'Past of "Know":', 'a': 'Knew', 'opts': ['Knew', 'Knowed', 'Knowing', 'Known'] },
  { 'd': 3, 'q': 'Past of "Take":', 'a': 'Took', 'opts': ['Took', 'Taked', 'Taking', 'Taken'] },

  // =======================================================
  // TRANSPORTES E CIDADE (CITY LIFE) 🚗🏙️
  // =======================================================
  { 'd': 1, 'q': 'Traduzindo "CAR":', 'a': 'Carro', 'opts': ['Carro', 'Ônibus', 'Trem', 'Moto'] },
  { 'd': 2, 'q': 'Traduzindo "BIKE":', 'a': 'Bicicleta', 'opts': ['Bicicleta', 'Moto', 'Carro', 'Patins'] },
  { 'd': 2, 'q': 'Traduzindo "TRUCK":', 'a': 'Caminhão', 'opts': ['Caminhão', 'Carro', 'Trem', 'Barco'] },
  { 'd': 2, 'q': 'Traduzindo "BOAT":', 'a': 'Barco', 'opts': ['Barco', 'Navio', 'Bote', 'Canoa'] },
  { 'd': 2, 'q': 'Traduzindo "SHIP":', 'a': 'Navio', 'opts': ['Navio', 'Barco', 'Avião', 'Trem'] },
  { 'd': 3, 'q': 'Traduzindo "TRAFFIC":', 'a': 'Trânsito', 'opts': ['Trânsito', 'Rua', 'Carro', 'Sinal'] },
  { 'd': 3, 'q': 'Traduzindo "LIGHTS":', 'a': 'Luzes/Semáforo', 'opts': ['Luzes/Semáforo', 'Carros', 'Ruas', 'Pessoas'] },
  { 'd': 2, 'q': 'Traduzindo "STOP":', 'a': 'Pare', 'opts': ['Pare', 'Siga', 'Corra', 'Ande'] },
  { 'd': 2, 'q': 'Traduzindo "GO":', 'a': 'Vá/Ir', 'opts': ['Vá/Ir', 'Pare', 'Volte', 'Fique'] },
  { 'd': 3, 'q': 'Traduzindo "CROSSWALK":', 'a': 'Faixa de pedestre', 'opts': ['Faixa de pedestre', 'Calçada', 'Rua', 'Ponte'] },
  { 'd': 2, 'q': 'Traduzindo "SIDEWALK":', 'a': 'Calçada', 'opts': ['Calçada', 'Rua', 'Muro', 'Lado'] },
  { 'd': 2, 'q': 'Traduzindo "CORNER":', 'a': 'Esquina', 'opts': ['Esquina', 'Rua', 'Centro', 'Meio'] },
  { 'd': 3, 'q': 'Traduzindo "DOWNTOWN":', 'a': 'Centro da cidade', 'opts': ['Centro da cidade', 'Bairro', 'Vila', 'Interior'] },
  { 'd': 1, 'q': 'Traduzindo "CITY":', 'a': 'Cidade', 'opts': ['Cidade', 'País', 'Estado', 'Mundo'] },
  { 'd': 2, 'q': 'Traduzindo "COUNTRY":', 'a': 'País', 'opts': ['País', 'Cidade', 'Estado', 'Continente'] },

  // =======================================================
  // COISAS DO DIA A DIA (DAILY OBJECTS) 🎒🕶️
  // =======================================================
  { 'd': 1, 'q': 'Traduzindo "MONEY":', 'a': 'Dinheiro', 'opts': ['Dinheiro', 'Cartão', 'Banco', 'Moeda'] },
  { 'd': 2, 'q': 'Traduzindo "WALLET":', 'a': 'Carteira', 'opts': ['Carteira', 'Bolsa', 'Mochila', 'Bolso'] },
  { 'd': 2, 'q': 'Traduzindo "BAG":', 'a': 'Bolsa/Mochila', 'opts': ['Bolsa/Mochila', 'Sacola', 'Carteira', 'Mala'] },
  { 'd': 1, 'q': 'Traduzindo "PHONE":', 'a': 'Telefone', 'opts': ['Telefone', 'Celular', 'Rádio', 'TV'] },
  { 'd': 1, 'q': 'Traduzindo "BOOK":', 'a': 'Livro', 'opts': ['Livro', 'Caderno', 'Revista', 'Jornal'] },
  { 'd': 2, 'q': 'Traduzindo "PAPER":', 'a': 'Papel', 'opts': ['Papel', 'Caneta', 'Lápis', 'Mesa'] },
  { 'd': 2, 'q': 'Traduzindo "BOTTLE":', 'a': 'Garrafa', 'opts': ['Garrafa', 'Copo', 'Prato', 'Jarra'] },
  { 'd': 2, 'q': 'Traduzindo "CUP":', 'a': 'Xícara/Copo', 'opts': ['Xícara/Copo', 'Garrafa', 'Prato', 'Colher'] },
  { 'd': 3, 'q': 'Traduzindo "TOWEL":', 'a': 'Toalha', 'opts': ['Toalha', 'Lençol', 'Cobertor', 'Pano'] },
  { 'd': 3, 'q': 'Traduzindo "SOAP":', 'a': 'Sabonete', 'opts': ['Sabonete', 'Shampoo', 'Creme', 'Água'] },
  
  // =======================================================
  // COMIDAS E BEBIDAS EXTRA 🥗🍲
  // =======================================================
  { 'd': 1, 'q': 'Traduzindo "WATER":', 'a': 'Água', 'opts': ['Água', 'Refri', 'Suco', 'Gelo'] },
  { 'd': 1, 'q': 'Traduzindo "MILK":', 'a': 'Leite', 'opts': ['Leite', 'Água', 'Suco', 'Chá'] },
  { 'd': 2, 'q': 'Traduzindo "JUICE":', 'a': 'Suco', 'opts': ['Suco', 'Refrigerante', 'Vinho', 'Café'] },
  { 'd': 1, 'q': 'Traduzindo "EGG":', 'a': 'Ovo', 'opts': ['Ovo', 'Pão', 'Carne', 'Queijo'] },
  { 'd': 2, 'q': 'Traduzindo "BUTTER":', 'a': 'Manteiga', 'opts': ['Manteiga', 'Queijo', 'Pão', 'Leite'] },
  { 'd': 2, 'q': 'Traduzindo "SALT":', 'a': 'Sal', 'opts': ['Sal', 'Açúcar', 'Pimenta', 'Óleo'] },
  { 'd': 3, 'q': 'Traduzindo "PEPPER":', 'a': 'Pimenta', 'opts': ['Pimenta', 'Sal', 'Papel', 'Pepino'] },
  { 'd': 2, 'q': 'Traduzindo "RICE":', 'a': 'Arroz', 'opts': ['Arroz', 'Feijão', 'Macarrão', 'Batata'] },
  { 'd': 2, 'q': 'Traduzindo "BEANS":', 'a': 'Feijão', 'opts': ['Feijão', 'Arroz', 'Ervilha', 'Milho'] },
  { 'd': 2, 'q': 'Traduzindo "PASTA":', 'a': 'Macarrão/Massa', 'opts': ['Macarrão/Massa', 'Pão', 'Bolo', 'Pizza'] },
  { 'd': 3, 'q': 'Traduzindo "VEGETABLES":', 'a': 'Legumes/Verduras', 'opts': ['Legumes/Verduras', 'Frutas', 'Doces', 'Carnes'] },
  { 'd': 1, 'q': 'Traduzindo "FRUIT":', 'a': 'Fruta', 'opts': ['Fruta', 'Frito', 'Frio', 'Forte'] }
];