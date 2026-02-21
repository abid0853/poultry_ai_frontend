import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:poultry_shield_ai/services/api_service.dart'; // Ensure this file exists
import 'package:poultry_shield_ai/services/storage_service.dart';

class ResultScreen extends StatefulWidget {
  final String audioPath;

  const ResultScreen({super.key, required this.audioPath});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _analysisResult;

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  // Send file to Python Backend
  void _startAnalysis() async {
    var result = await _apiService.uploadAudio(widget.audioPath);

    if (result != null) {
      // SAVE TO STORAGE
      await StorageService().saveScan(result);
    }

    if (mounted) {
      setState(() {
        _analysisResult = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Analysis Report",
          style: GoogleFonts.poppins(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading ? _buildLoading() : _buildResult(),
    );
  }

  // 1. LOADING VIEW
  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.teal),
          const SizedBox(height: 20),
          Text(
            "Uploading Audio...",
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
          ),
          Text(
            "Consulting AI Model...",
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  // 2. RESULT VIEW
  Widget _buildResult() {
    // If server failed, show error
    if (_analysisResult == null || _analysisResult!.containsKey('error')) {
      return Center(
        child: Text(
          "Analysis Failed. Check Server.",
          style: GoogleFonts.poppins(),
        ),
      );
    }

    String status = _analysisResult!['status'];
    String confidence = _analysisResult!['confidence'];

    // Determine Color: Green if Healthy, Red if Sick
    bool isHealthy = status == "Healthy";
    Color statusColor = isHealthy ? Colors.green : Colors.red;
    IconData statusIcon = isHealthy
        ? Icons.check_circle_outline
        : Icons.warning_amber_rounded;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Status Icon
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor.withOpacity(0.1),
            ),
            child: Icon(statusIcon, size: 80, color: statusColor),
          ),
          const SizedBox(height: 20),

          Text(
            status,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Confidence: $confidence",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700]),
          ),

          const SizedBox(height: 30),

          // Advice Card
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: statusColor.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "RECOMMENDATION:",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 10),
                isHealthy
                    ? _buildActionItem(
                        Icons.thumb_up,
                        "Flock sounds normal.",
                        statusColor,
                      )
                    : Column(
                        children: [
                          _buildActionItem(
                            Icons.medical_services,
                            "Isolate affected bird.",
                            statusColor,
                          ),
                          _buildActionItem(
                            Icons.water_drop,
                            "Check water/ventilation.",
                            statusColor,
                          ),
                        ],
                      ),
              ],
            ),
          ),

          const Spacer(),

          // Back Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "Scan Another",
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 14))),
        ],
      ),
    );
  }
}
