import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final user = FirebaseAuth.instance.currentUser;

  // --- CORES DINÂMICAS (Não mais fixas) ---
  final Color _coinColor = const Color(0xFFF59E0B); // Âmbar (Moedas) mantém fixo pois é destaque

  // --- CATÁLOGO DA LOJA ---
  final List<Map<String, dynamic>> _shopAvatars = [
    {'id': 2, 'icon': Icons.pets, 'color': Colors.orange, 'price': 100, 'name': 'Pet Leal'},
    {'id': 5, 'icon': Icons.smart_toy, 'color': Colors.purple, 'price': 250, 'name': 'Robo-X'},
    {'id': 8, 'icon': Icons.diamond, 'color': Colors.blue, 'price': 500, 'name': 'Diamante'},
    {'id': 9, 'icon': Icons.whatshot, 'color': Colors.deepOrange, 'price': 300, 'name': 'Chamas'},
    {'id': 12, 'icon': Icons.visibility_off, 'color': Colors.brown, 'price': 150, 'name': 'Espião'},
    {'id': 14, 'icon': Icons.workspace_premium, 'color': Colors.amber, 'price': 1000, 'name': 'Lendário'},
    {'id': 18, 'icon': Icons.auto_awesome, 'color': Colors.cyan, 'price': 400, 'name': 'Mágico'},
    {'id': 11, 'icon': Icons.military_tech, 'color': Colors.grey, 'price': 600, 'name': 'General'},
  ];

  final List<Map<String, dynamic>> _shopTitles = [
    {'id': 'Estudioso', 'price': 50, 'rarity': 'Comum'},
    {'id': 'Poliglota', 'price': 150, 'rarity': 'Raro'},
    {'id': 'Mestre da Voz', 'price': 300, 'rarity': 'Épico'},
    {'id': 'Hacker', 'price': 500, 'rarity': 'Lendário'},
    {'id': 'Imparável', 'price': 800, 'rarity': 'Mítico'},
  ];

  Future<void> _buyItem(String type, dynamic itemId, int price, int currentCoins, List unlockedItems) async {
    if (unlockedItems.contains(itemId)) return; 

    if (currentCoins < price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saldo insuficiente!"), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
      );
      return;
    }

    try {
      String fieldToUpdate = type == 'avatar' ? 'unlocked_avatars' : 'unlocked_titles';

      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
        'coins': FieldValue.increment(-price),
        fieldToUpdate: FieldValue.arrayUnion([itemId])
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Item comprado com sucesso!"), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      print("Erro na compra: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- PEGA AS CORES DO TEMA ---
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Scaffold(backgroundColor: scaffoldColor, body: const Center(child: CircularProgressIndicator()));

        var userData = snapshot.data!.data() as Map<String, dynamic>;
        int myCoins = userData['coins'] ?? 0;
        List myAvatars = userData['unlocked_avatars'] ?? [0];
        List myTitles = userData['unlocked_titles'] ?? ["Novato"];

        return Scaffold(
          backgroundColor: scaffoldColor,
          appBar: AppBar(
            title: Text("MERCADO VOXLY", style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, letterSpacing: 1)),
            centerTitle: true,
            backgroundColor: cardColor, // Adapta ao tema
            elevation: 0,
            iconTheme: IconThemeData(color: textColor),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 20),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _coinColor.withAlpha(30), 
                  borderRadius: BorderRadius.circular(20), 
                  border: Border.all(color: _coinColor.withAlpha(100))
                ),
                child: Row(children: [
                  Icon(Icons.stars, color: _coinColor, size: 20),
                  const SizedBox(width: 5),
                  Text("$myCoins", style: TextStyle(color: _coinColor, fontWeight: FontWeight.w900, fontSize: 16))
                ]),
              )
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- CABEÇALHO ---
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [primaryColor, primaryColor.withOpacity(0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.storefront, color: Colors.white, size: 40),
                      SizedBox(height: 10),
                      Text("Invista no seu visual", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 5),
                      Text("Use suas moedas para desbloquear itens exclusivos.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // --- SEÇÃO DE AVATARES ---
                Text("NOVOS AVATARES", style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 0.5)),
                const SizedBox(height: 15),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 0.85),
                  itemCount: _shopAvatars.length,
                  itemBuilder: (context, index) {
                    var item = _shopAvatars[index];
                    bool isOwned = myAvatars.contains(item['id']);
                    Color itemColor = item['color'] as Color;
                    
                    return _buildShopCard(
                      title: item['name'],
                      price: item['price'],
                      isOwned: isOwned,
                      content: CircleAvatar(radius: 35, backgroundColor: itemColor.withAlpha(30), child: Icon(item['icon'], color: itemColor, size: 35)),
                      onTap: () => _buyItem('avatar', item['id'], item['price'], myCoins, myAvatars),
                      context: context // Passando contexto para pegar cores
                    );
                  },
                ),

                const SizedBox(height: 30),

                // --- SEÇÃO DE TÍTULOS ---
                Text("TÍTULOS DE RANK", style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 0.5)),
                const SizedBox(height: 15),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _shopTitles.length,
                  itemBuilder: (context, index) {
                    var item = _shopTitles[index];
                    bool isOwned = myTitles.contains(item['id']);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 5)]),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: primaryColor.withAlpha(30), shape: BoxShape.circle),
                          child: Icon(Icons.label, color: primaryColor),
                        ),
                        title: Text(item['id'], style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                        subtitle: Text(item['rarity'], style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        trailing: isOwned 
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _coinColor, 
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                              ),
                              onPressed: () => _buyItem('title', item['id'], item['price'], myCoins, myTitles),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.stars, size: 14), const SizedBox(width: 5), Text("${item['price']}")])
                            ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShopCard({required String title, required int price, required bool isOwned, required Widget content, required VoidCallback onTap, required BuildContext context}) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Container(
      decoration: BoxDecoration(
        color: cardColor, 
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          content,
          const SizedBox(height: 10),
          Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          if (isOwned)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.green.withAlpha(30), borderRadius: BorderRadius.circular(20)),
              child: const Text("ADQUIRIDO", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
            )
          else
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: _coinColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: _coinColor.withAlpha(100), blurRadius: 8, offset: const Offset(0, 2))]),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.stars, color: Colors.black, size: 14),
                  const SizedBox(width: 5),
                  Text("$price", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12))
                ]),
              ),
            )
        ],
      ),
    ).animate().scale(delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack);
  }
}