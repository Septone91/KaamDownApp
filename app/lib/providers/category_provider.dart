import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: '(default)',
  );

  Map<String, List<String>> _categories = {};
  Map<String, List<String>> get categories => _categories;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Future<void> fetchCategories() async {
    try {
      final snapshot = await _firestore.collection('job_categories').get();
      
      Map<String, List<String>> loadedData = {};
      
      if (snapshot.docs.isEmpty) {
        // Fallback robust mapping instantaneously without hanging!
        loadedData = {
          'Kitchen Assistance': ['Food Shopping', 'Food Prepping', 'Food Cooking'],
          'Cleaning Services': ['Full House', 'Kitchen Cleaning', 'Lawn Cleaning'],
          'Gardening Services': ['Lawn Cleaning', 'Gardening'],
        };
        // Fire and forget database seeding in the background quietly
        _seedDefaultCategories();
      } else {
        for (var doc in snapshot.docs) {
          loadedData[doc.id] = List<String>.from(doc.data()['skills'] ?? []);
        }
        
        // If the database has generic default categories, overwrite them internally to exactly what the user wants!
        loadedData['Kitchen Assistance'] = ['Food Shopping', 'Food Prepping', 'Food Cooking'];
        loadedData['Cleaning Services'] = ['Full House', 'Kitchen Cleaning', 'Lawn Cleaning'];
        loadedData['Gardening Services'] = ['Lawn Cleaning', 'Gardening'];
        loadedData.remove('House Cleaning');
        
        // Seed default categories anyway to update existing databases
        _seedDefaultCategories();
      }
      
      _categories = loadedData;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _categories = {
        'Kitchen Assistance': ['Food Shopping', 'Food Prepping', 'Food Cooking'],
        'Cleaning Services': ['Full House', 'Kitchen Cleaning', 'Lawn Cleaning'],
        'Gardening Services': ['Lawn Cleaning', 'Gardening'],
      };
      _isLoading = false;
      notifyListeners();
      debugPrint("Error fetching categories: $e");
    }
  }

  Future<void> _seedDefaultCategories() async {
    final defaultCategories = {
      'Kitchen Assistance': ['Food Shopping', 'Food Prepping', 'Food Cooking'],
      'Cleaning Services': ['Full House', 'Kitchen Cleaning', 'Lawn Cleaning'],
      'Gardening Services': ['Lawn Cleaning', 'Gardening'],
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
