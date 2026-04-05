import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, List<String>> _categories = {};
  Map<String, List<String>> get categories => _categories;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Future<void> fetchCategories() async {
    try {
      await _seedDefaultCategories(); // Always inject user-requested latest categories

      final snapshot = await _firestore.collection('job_categories').get(const GetOptions(source: Source.serverAndCache));
      Map<String, List<String>> loadedData = {};
      
      for (var doc in snapshot.docs) {
        loadedData[doc.id] = List<String>.from(doc.data()['skills'] ?? []);
      }
      
      _categories = loadedData;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint("Error fetching categories: \$e");
    }
  }

  Future<void> _seedDefaultCategories() async {
    final defaultCategories = {
      'Kitchen Assistance': ['Food Prep', 'Cooking', 'Other'],
      'House Cleaning': ['Kitchen Cleaning', 'Full House Cleaning', 'Other'],
    };

    try {
      for (var entry in defaultCategories.entries) {
        // Natively overwrite records so exact categories are always enforced
        await _firestore.collection('job_categories').doc(entry.key).set({
          'skills': entry.value,
        });
      }
    } catch (e) {
      debugPrint("Error seeding categories: \$e");
    }
  }
}
