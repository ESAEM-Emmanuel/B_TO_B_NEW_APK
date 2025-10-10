import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:logger/logger.dart';
import '../edit_status_page.dart';
// NOTE: Ces couleurs doivent être définies dans main.dart ou accessibles globalement
const Color primaryBlue = Color.fromARGB(255, 6, 143, 255);
const Color accentOrange = Color.fromARGB(255, 255, 81, 0);

class CameraPage extends StatefulWidget {
  final List<CameraDescription> cameras;

  const CameraPage({super.key, required this.cameras});

  @override
  _CameraPageState createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  final Logger _logger = Logger();
  int _selectedCamera = 0; // Index de la caméra actuellement sélectionnée
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    if (widget.cameras.isNotEmpty) {
      _initializeCamera(_selectedCamera);
    }
  }

  // Initialisation de la caméra
  void _initializeCamera(int cameraIndex) {
    if (_controller != null) {
      _controller!.dispose();
    }
    
    _controller = CameraController(
      widget.cameras[cameraIndex],
      ResolutionPreset.high,
      enableAudio: true, // Activer l'audio pour la vidéo
    );
    
    // Initialisation et mise à jour de l'avenir
    _initializeControllerFuture = _controller?.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  // Basculer entre les caméras (avant/arrière)
  void _toggleCamera() {
    if (widget.cameras.length > 1) {
      setState(() {
        _selectedCamera = (_selectedCamera == 0) ? 1 : 0;
        _initializeCamera(_selectedCamera);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Une seule caméra disponible')),
      );
    }
  }

  // Prendre une photo
  Future<void> _takePicture(BuildContext context) async {
    try {
      await _initializeControllerFuture;
      final XFile file = await _controller!.takePicture();
      if (!mounted) return;
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditStatusPage(imagePath: file.path),
        ),
      );
    } catch (e) {
      _logger.e('Erreur lors de la prise de photo: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    }
  }

  // Enregistrer ou arrêter la vidéo
  Future<void> _recordVideo(BuildContext context) async {
    if (_isRecording) {
      try {
        final XFile file = await _controller!.stopVideoRecording();
        setState(() {
          _isRecording = false;
        });

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditStatusPage(imagePath: file.path),
          ),
        );
      } catch (e) {
        _logger.e('Erreur lors de l\'arrêt de la vidéo: $e');
      }
    } else {
      try {
        await _initializeControllerFuture;
        await _controller!.startVideoRecording();
        setState(() {
          _isRecording = true;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enregistrement vidéo démarré 🔴')),
        );
      } catch (e) {
        _logger.e('Erreur lors du démarrage de la vidéo: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur vidéo: ${e.toString()}')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    // Calculer le ratio pour que la caméra remplisse l'écran
    final size = MediaQuery.of(context).size;
    final double scale = size.aspectRatio * _controller!.value.aspectRatio;
    final double verticalPadding = (scale < 1) ? (size.height - size.width / _controller!.value.aspectRatio) / 2 : 0;
    
    return Scaffold(
      body: Stack(
        children: [
          // 1. Vue de la Caméra (Doit remplir l'écran)
          Positioned.fill(
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            ),
          ),

          // 2. Boutons de Contrôle
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                // Fond semi-transparent noir pour les contrôles
                color: Colors.black.withOpacity(0.4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Bouton pour basculer entre les caméras
                  _buildSideButton(
                    icon: Icons.switch_camera_outlined,
                    onPressed: _toggleCamera,
                    tooltip: 'Basculer caméra',
                  ),
                  
                  // Bouton de Capture PRINCIPALE (Photo)
                  GestureDetector(
                    onTap: () => _takePicture(context),
                    onLongPress: () => _recordVideo(context),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Cercle extérieur (blanc)
                        const Icon(
                          Icons.circle,
                          color: Colors.white,
                          size: 80,
                        ),
                        // Cercle intérieur (couleur accent)
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: _isRecording ? Colors.red : accentOrange,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: _isRecording 
                            ? const Icon(Icons.stop, color: Colors.white, size: 30)
                            : null, // Pas d'icône pour la photo
                        ),
                      ],
                    ),
                  ),

                  // Bouton pour la Vidéo (Action alternative)
                   _buildSideButton(
                    icon: _isRecording ? Icons.fiber_manual_record : Icons.videocam_outlined,
                    onPressed: () => _recordVideo(context),
                    tooltip: _isRecording ? 'Arrêter la vidéo' : 'Démarrer la vidéo',
                    color: _isRecording ? Colors.red : Colors.white,
                  ),
                ],
              ),
            ),
          ),
          
          // Indicateur d'enregistrement (en haut)
          if (_isRecording)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.fiber_manual_record, color: Colors.white, size: 12),
                    SizedBox(width: 5),
                    Text('REC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  // Widget utilitaire pour les petits boutons latéraux
  Widget _buildSideButton({required IconData icon, required VoidCallback onPressed, required String tooltip, Color color = Colors.white}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 30),
      ),
    );
  }
}