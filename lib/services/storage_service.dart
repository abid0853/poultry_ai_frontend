import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  // Save a new scan result
  Future<void> saveScan(Map<String, dynamic> result) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Get existing list
    List<String> history = prefs.getStringList('scan_history') ?? [];
    
    // 2. Add new result (add timestamp so we know when it happened)
    result['date'] = DateTime.now().toIso8601String();
    history.add(jsonEncode(result));
    
    // 3. Save back to phone
    await prefs.setStringList('scan_history', history);
  }

  // Get total number of scans
  Future<int> getScanCount() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('scan_history') ?? [];
    return history.length;
  }
  
  // Get all scans (for a list view later)
  Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> rawHistory = prefs.getStringList('scan_history') ?? [];
    
    return rawHistory.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
  }
}