import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
// Importez MarketPage si le bouton doit naviguer vers cette page.
// import 'market_page.dart'; 

// Définition des couleurs pour l'uniformité (assurez-vous que ces couleurs sont définies dans main.dart ou accessibles globalement)
const Color primaryBlue = Color.fromARGB(255, 6, 143, 255);
const Color accentOrange = Color.fromARGB(255, 255, 81, 0);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView( // Permet le défilement si le contenu dépasse de l'écran
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 50), // Marge supérieure
            
            // 1. Logo SVG Centré et Dimensionné
            SizedBox(
              width: 200,
              height: 200,
              child: SvgPicture.asset(
                "assets/images/b_to_b_logo.svg",
              ),
            ),
            
            const SizedBox(height: 30), // Espacement après le logo
            
            // 2. Titre principal
            const Text(
              "B2B Market 2024",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: primaryBlue,
              ),
            ),
            
            const SizedBox(height: 10),
            
            // 3. Sous-titre
            const Text(
              "Votre marché moins cher, directement dans votre poche.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 50), // Espacement avant le bouton
            
            // 4. Bouton d'Action Modernisé
            SizedBox(
              width: double.infinity, // Bouton pleine largeur
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10), // Bords arrondis
                  ),
                  elevation: 5,
                ),
                onPressed: () {
                  // TODO: Décommenter si MarketPage est importé et doit être navigé
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(builder: (_) => const MarketPage()),
                  // );
                  
                  // Action de test si la navigation est désactivée
                  debugPrint("Naviguer vers la liste des marchés"); 
                },
                icon: const Icon(Icons.calendar_month, size: 24),
                label: const Text(
                  "Voir la Liste des Marchés",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
            
            // 5. Ajout d'un petit élément pour info/design
            Text(
              'Gérez votre planning et vos statuts en toute simplicité.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[400],
              ),
              textAlign: TextAlign.center,
            ),
            
          ],
        ),
      ),
    );
  }
}