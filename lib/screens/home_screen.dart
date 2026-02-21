import 'package:flutter/material.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:poultry_shield_ai/services/audio_service.dart';
import 'package:poultry_shield_ai/screens/result_screen.dart';
import 'package:poultry_shield_ai/services/storage_service.dart';
import 'package:poultry_shield_ai/screens/chat_screen.dart';
import 'package:poultry_shield_ai/screens/web_map_screen.dart';
import 'package:poultry_shield_ai/screens/visual_scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioService _audioService = AudioService();
  bool _isRecording = false;
  int _scanCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() async {
    int count = await StorageService().getScanCount();
    setState(() {
      _scanCount = count;
    });
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Poultry Shield AI',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // 1. HEADER TEXT
            Text(
              _isRecording ? "Listening..." : "Tap to Analyze",
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: _isRecording ? Colors.redAccent : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Detect respiratory issues early",
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),

            const SizedBox(height: 40),

            // 2. MICROPHONE BUTTON (AUDIO)
            AvatarGlow(
              animate: _isRecording,
              glowColor: Colors.red,
              endRadius: 100.0,
              duration: const Duration(milliseconds: 2000),
              repeat: true,
              child: GestureDetector(
                onTap: () async {
                  if (_isRecording) {
                    String? filePath = await _audioService.stopRecording();
                    setState(() => _isRecording = false);

                    if (filePath != null) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ResultScreen(filePath: filePath),
                        ),
                      );
                      _loadStats();
                    }
                  } else {
                    await _audioService.startRecording();
                    setState(() => _isRecording = true);
                  }
                },
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording ? Colors.redAccent : Colors.teal,
                    boxShadow: [
                      const BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording ? Icons.mic : Icons.mic_none,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 3. ACTION BUTTONS (Visual Scan & Map)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // --- VISUAL SCAN BUTTON ---
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.camera_alt,
                      label: "Visual Scan",
                      color: Colors.orangeAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          // 🔴 REMOVED 'const' HERE
                          MaterialPageRoute(
                            builder: (context) => VisualScanScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 15),

                  // --- LIVE MAP BUTTON ---
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.public,
                      label: "Live Map",
                      color: Colors.blueAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          // 🔴 REMOVED 'const' HERE
                          MaterialPageRoute(
                            builder: (context) => WebMapScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 4. STATS CARDS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoCard(Icons.history, "History", "$_scanCount Scans"),
                _buildInfoCard(Icons.health_and_safety, "Flock Status", "Safe"),
              ],
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      // 5. CHAT BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatScreen()),
          );
        },
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
        label: Text(
          "Ask AI Vet",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 3,
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.teal, size: 30),
          const SizedBox(height: 10),
          Text(title, style: GoogleFonts.poppins(color: Colors.grey[500])),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
