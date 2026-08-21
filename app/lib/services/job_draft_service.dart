import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DraftJob {
  String? title;
  String? category;
  String? description;
  String? city;
  String? state;
  String? zip;
  String? timingWindow;
  String? budgetType;
  String? budgetAmount;
  List<String> photoUrls;
  List<String> subcategories;
  List<String> preferredLanguages;
  String? preferredGender;

  DraftJob({
    this.title,
    this.category,
    this.description,
    this.city,
    this.state,
    this.zip,
    this.timingWindow,
    this.budgetType,
    this.budgetAmount,
    this.photoUrls = const [],
    this.subcategories = const [],
    this.preferredLanguages = const [],
    this.preferredGender,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'description': description,
      'city': city,
      'state': state,
      'zip': zip,
      'timingWindow': timingWindow,
      'budgetType': budgetType,
      'budgetAmount': budgetAmount,
      'photoUrls': photoUrls,
      'subcategories': subcategories,
      'preferredLanguages': preferredLanguages,
      'preferredGender': preferredGender,
    };
  }

  factory DraftJob.fromJson(Map<String, dynamic> json) {
    return DraftJob(
      title: json['title'],
      category: json['category'],
      description: json['description'],
      city: json['city'],
      state: json['state'],
      zip: json['zip'],
      timingWindow: json['timingWindow'],
      budgetType: json['budgetType'],
      budgetAmount: json['budgetAmount'],
      photoUrls: List<String>.from(json['photoUrls'] ?? []),
      subcategories: List<String>.from(json['subcategories'] ?? []),
      preferredLanguages: List<String>.from(json['preferredLanguages'] ?? []),
      preferredGender: json['preferredGender'],
    );
  }
}

class JobDraftService {
  static const String _draftKey = 'job_draft';

  Future<void> saveDraft(DraftJob draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(draft.toJson()));
  }

  Future<DraftJob?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_draftKey);
    if (jsonStr != null) {
      try {
        final data = jsonDecode(jsonStr);
        return DraftJob.fromJson(data);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }
}
