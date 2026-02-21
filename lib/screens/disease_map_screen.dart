import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; // The Map Widget
import 'package:latlong2/latlong.dart'; // Coordinates
import 'package:cloud_firestore/cloud_firestore.dart'; // Database

class DiseaseMapScreen extends StatefulWidget {
  const DiseaseMapScreen({super.key});

  @override
  State<DiseaseMapScreen> createState() => _DiseaseMapScreenState();
}

class _DiseaseMapScreenState extends State<DiseaseMapScreen> {
  // Center of Kerala (Change this to your preferred start location)
  final LatLng _initialCenter = const LatLng(9.5916, 76.5222);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Disease Outbreaks"),
        backgroundColor: Colors.redAccent,
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: 9.0,
            ),
            children: [
              // 1. The Map Tiles (OpenStreetMap)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),

              // 2. The Real-Time Circles from Firebase
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('disease_zones')
                    .snapshots(),
                builder: (context, snapshot) {
                  // Handle Loading
                  if (!snapshot.hasData) {
                    return const SizedBox.shrink();
                  }

                  // Convert Database Documents to Map Circles
                  List<CircleMarker> zones = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    return CircleMarker(
                      point: LatLng(
                        data['latitude'] ?? 0.0,
                        data['longitude'] ?? 0.0,
                      ),
                      color: _getZoneColor(
                        data['status'],
                      ).withOpacity(0.4), // Transparent fill
                      borderColor: _getZoneColor(
                        data['status'],
                      ), // Solid border
                      borderStrokeWidth: 2,
                      useRadiusInMeter:
                          true, // IMPORTANT: Radius creates a real geographic zone
                      radius: (data['radius'] ?? 1000)
                          .toDouble(), // Default 1km if missing
                    );
                  }).toList();

                  return CircleLayer(circles: zones);
                },
              ),
            ],
          ),

          // 3. A Floating Legend
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black26)],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Zone Status:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(Icons.circle, color: Colors.red, size: 15),
                      Text(" High Risk"),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.circle, color: Colors.orange, size: 15),
                      Text(" Moderate"),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.circle, color: Colors.yellow, size: 15),
                      Text(" Warning"),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper to pick colors based on admin selection
  Color _getZoneColor(String? status) {
    switch (status) {
      case 'red':
        return Colors.red;
      case 'orange':
        return Colors.orange;
      case 'yellow':
        return Colors.yellow;
      default:
        return Colors.green;
    }
  }
}
