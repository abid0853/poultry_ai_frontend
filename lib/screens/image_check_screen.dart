import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ImageCheckScreen extends StatefulWidget {
  const ImageCheckScreen({Key? key}) : super(key: key);

  @override
  State<ImageCheckScreen> createState() => _ImageCheckScreenState();
}

class _ImageCheckScreenState extends State<ImageCheckScreen> {
  // The image captured by the camera
  File? _selectedImage;
  // Loading state for the API call
  bool _isAnalyzing = false;
  // Results from the AI
  String? _predictionStatus;
  String? _confidenceScore;

  final ImagePicker _picker = ImagePicker();

  // --- 1. Function to Take a Photo ---
  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 600, // Resize to speed up upload
      );
      if (photo != null) {
        setState(() {
          _selectedImage = File(photo.path);
          // Reset previous results when a new photo is taken
          _predictionStatus = null;
          _confidenceScore = null;
        });
      }
    } catch (e) {
      _showErrorSnackBar("Error opening camera: $e");
    }
  }

  // --- 2. Function to Send Photo to Backend ---
  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // 🟢 REPLACE WITH YOUR ACTUAL RENDER URL 🟢
      // Use http://10.0.2.2:5000 if testing locally on emulator
      final uri = Uri.parse("https://iedc-backend-1.onrender.com/predict-image");

      var request = http.MultipartRequest('POST', uri);
      
      // Add the image file to the request ('image' matches app.py)
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        _selectedImage!.path,
      ));

      print("📡 Sending image to API...");
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _predictionStatus = data['status'];
          _confidenceScore = data['confidence'];
        });
      } else {
        _showErrorSnackBar("Server Error: ${response.statusCode}. Try again.");
      }
    } catch (e) {
      print("Error: $e");
      _showErrorSnackBar("Connection failed. Check internet or server URL.");
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // --- 3. The UI Layout ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Visual Health Check"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Image Preview Area ---
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: _selectedImage == null
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt,
                                size: 60, color: Colors.grey),
                            SizedBox(height: 10),
                            Text("No image captured yet"),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
              const SizedBox(height: 25),

              // --- Action Buttons ---
              // Disable buttons while analyzing
              IgnorePointer(
                ignoring: _isAnalyzing,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _takePhoto,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.camera),
                      label: Text(
                          _selectedImage == null ? "Take Photo" : "Retake Photo"),
                    ),
                    const SizedBox(height: 15),
                    
                    // Only show Analyze button if an image is selected
                    if (_selectedImage != null)
                      ElevatedButton.icon(
                        onPressed: _analyzeImage,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: Colors.orangeAccent,
                          foregroundColor: Colors.white,
                        ),
                        icon: _isAnalyzing
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.analytics),
                        label: Text(_isAnalyzing ? "Analyzing..." : "Analyze Health"),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // --- Result Display ---
              if (_predictionStatus != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _predictionStatus == "Healthy"
                        ? Colors.green[50]
                        : Colors.red[50],
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: _predictionStatus == "Healthy"
                          ? Colors.green
                          : Colors.red,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _predictionStatus == "Healthy"
                            ? Icons.check_circle
                            : Icons.warning_amber_rounded,
                        size: 50,
                        color: _predictionStatus == "Healthy"
                            ? Colors.green
                            : Colors.redAccent,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Status: $_predictionStatus",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _predictionStatus == "Healthy"
                              ? Colors.green[800]
                              : Colors.red[800],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "AI Confidence: $_confidenceScore",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}