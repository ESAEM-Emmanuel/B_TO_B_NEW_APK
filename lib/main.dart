import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Importez vos pages ici
import 'pages/camera_page.dart';
import 'pages/market_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // S'assurer que les caméras sont disponibles, sinon passer une liste vide.
  List<CameraDescription> cameras = [];
  try {
    cameras = await availableCameras();
  } on CameraException catch (e) {
    // Gérer l'erreur si aucune caméra n'est disponible ou permission refusée
    debugPrint('Erreur lors de l\'initialisation des caméras: $e');
  }
  
  runApp(MyApp(cameras: cameras));
}

// Définition des couleurs pour la modernisation
const Color primaryBlue = Color.fromARGB(255, 6, 143, 255);
const Color accentOrange = Color.fromARGB(255, 255, 81, 0);

class MyApp extends StatefulWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.cameras});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _currentIndex = 0;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    setState(() {
      _isLoggedIn = isLoggedIn;
    });
  }

  void setCurrentIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _login() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    setState(() {
      _isLoggedIn = true;
    });
  }

  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'B-to-B App',
      theme: ThemeData( // Modernisation du thème
        primaryColor: primaryBlue,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryBlue,
          elevation: 0, // App Bar plate
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: accentOrange,
        ),
        // Utilisation de Material 3 pour un look plus moderne si votre Flutter le supporte
        useMaterial3: true, 
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
            .copyWith(secondary: accentOrange),
      ),
      home: _isLoggedIn ? _buildMainScreen() : LoginPage(onLogin: _login),
    );
  }

  Widget _buildMainScreen() {
    final List<String> titles = [
      "Accueil",
      "Liste des Marchés",
      "Statut (Caméra)",
    ];

    final List<Widget> pages = [
      const HomePage(),
      const MarketPage(),
      CameraPage(cameras: widget.cameras),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]), // Titre dynamique
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setCurrentIndex(index),
        selectedItemColor: accentOrange, // Orange accent
        unselectedItemColor: Colors.grey.shade600, // Gris plus contrasté
        backgroundColor: Colors.white, // Fond blanc pour un look plus épuré
        iconSize: 24, // Taille légèrement augmentée
        elevation: 10, // Ombre plus légère
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Planing",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt), // Icône plus moderne
            label: "Statut",
          ),
        ],
      ),
    );
  }
}