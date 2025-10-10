import 'package:flutter/material.dart';
import 'package:b_to_b/pages/add_market_page.dart'; // Assurez-vous d'utiliser le nom de fichier correct pour MarketForm
import 'package:b_to_b/models/market_model.dart';
import 'package:b_to_b/models/db_helper.dart';

// Définition des couleurs pour l'uniformité
const Color primaryBlue = Color.fromARGB(255, 6, 143, 255);
const Color accentOrange = Color.fromARGB(255, 255, 81, 0);

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  late Future<List<Market>> markets;
  final DBHelper dbHelper = DBHelper();

  @override
  void initState() {
    super.initState();
    _fetchMarkets();
  }

  // Fonction pour recharger la liste des marchés
  void _fetchMarkets() {
    setState(() {
      markets = dbHelper.getMarkets();
    });
  }

  // Modernisation du Dialogue de Détail
  Future<void> showMarketDetailDialog(Market market) async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            market.description,
            style: const TextStyle(fontWeight: FontWeight.bold, color: primaryBlue),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Image d'Avatar (avec des coins arrondis pour moderniser)
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    "assets/images/${market.avatar}.png",
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Détails stylisés
                _buildDetailRow(
                  icon: Icons.person_outline,
                  label: "Propriétaire",
                  value: market.owner,
                ),
                _buildDetailRow(
                  icon: Icons.access_time,
                  label: "Heures",
                  value: market.hours,
                ),
                _buildDetailRow(
                  icon: Icons.info_outline,
                  label: "Description",
                  value: market.description,
                ),
              ],
            ),
          ),
          actions: <Widget>[
            // Bouton de validation (style Material TextButton)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Votre marché est en cours de validation..."),
                    backgroundColor: primaryBlue,
                  ),
                );
              },
              child: const Text("Valider", style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold)),
            ),
            
            // Bouton Ajouter Calendrier (style ElevatedButton)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Ajouté à votre agenda!"),
                    backgroundColor: accentOrange,
                  ),
                );
              },
              icon: const Icon(Icons.calendar_month_outlined, size: 20),
              label: const Text("Ajouter à l'agenda"),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
          actionsAlignment: MainAxisAlignment.end,
        );
      },
    );
  }

  // Widget utilitaire pour les détails
  Widget _buildDetailRow({required IconData icon, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryBlue, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dialogue de Création (conservé pour la fonctionnalité)
  Future<void> showMarketCreateDialog() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Ajouter un marché", style: TextStyle(color: primaryBlue)),
          content: MarketForm(onSave: _fetchMarkets), // Utilise la nouvelle fonction
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Market>>(
        future: markets,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryBlue));
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 40),
                  const SizedBox(height: 10),
                  Text('Erreur de chargement: ${snapshot.error}', textAlign: TextAlign.center),
                  TextButton.icon(
                    onPressed: _fetchMarkets,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  )
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store_mall_directory_outlined, color: Colors.grey, size: 60),
                  SizedBox(height: 10),
                  Text('Aucun marché disponible.', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  Text('Cliquez sur le "+" pour en ajouter un.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          } else {
            // Affichage de la liste modernisée
            return ListView.builder(
              padding: const EdgeInsets.only(top: 8.0, bottom: 80.0), // Marge pour le FAB
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final market = snapshot.data![index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Card(
                    elevation: 4, // Ombre plus prononcée
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15), // Coins arrondis
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.asset(
                          "assets/images/${market.avatar}.png",
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.business, size: 50, color: primaryBlue);
                          },
                        ),
                      ),
                      title: Text(
                        market.description,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(market.owner, style: const TextStyle(color: Colors.black54)),
                          Text(
                            'Heures : ${market.hours}',
                            style: const TextStyle(color: accentOrange, fontSize: 12),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        onPressed: () => showMarketDetailDialog(market),
                        icon: const Icon(Icons.arrow_forward_ios, size: 18, color: primaryBlue),
                      ),
                      onTap: () => showMarketDetailDialog(market),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: showMarketCreateDialog,
        backgroundColor: accentOrange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}