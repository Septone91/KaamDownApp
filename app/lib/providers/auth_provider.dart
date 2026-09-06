import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:geocoding/geocoding.dart';
import 'package:app/utils/location_utils.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: '(default)',
  );

  User? _user;
  String? _activeMode; // 'client' or 'contractor'
  bool _profileCompleted = false;
  bool _isAdmin = false;

  String? _name;
  String? _city;
  String? _state;
  String? _zip;
  double? _latitude;
  double? _longitude;
  String? _profileImageUrl;

  bool _helperProfileCompleted = false;
  String? _bio;
  List<String> _skills = [];
  List<String> _portfolioUrls = [];
  bool _isAvailable = false;
  String? _facebookUrl;
  String? _gender;
  List<String> _languages = [];
  
  double _clientRating = 0.0;
  int _clientReviewCount = 0;
  double _contractorRating = 0.0;
  int _contractorReviewCount = 0;

  String? _payType;
  String? _payRate;
  String? _payRange;

  User? get user => _user;
  String? get activeMode => _activeMode;
  bool get profileCompleted => _profileCompleted;
  bool get isAdmin => _isAdmin;
  bool get isAuthenticated => _user != null;
  String? get name => _name;
  String? get city => _city;
  String? get state => _state;
  String? get zip => _zip;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get profileImageUrl => _profileImageUrl;

  bool get helperProfileCompleted => _helperProfileCompleted;
  String? get bio => _bio;
  List<String> get skills => _skills;
  List<String> get portfolioUrls => _portfolioUrls;
  bool get isAvailable => _isAvailable;
  String? get facebookUrl => _facebookUrl;
  String? get gender => _gender;
  List<String> get languages => _languages;

  double get clientRating => _clientRating;
  int get clientReviewCount => _clientReviewCount;
  double get contractorRating => _contractorRating;
  int get contractorReviewCount => _contractorReviewCount;

  String? get payType => _payType;
  String? get payRate => _payRate;
  String? get payRange => _payRange;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _user = user;
    if (user != null) {
      final tokenResult = await user.getIdTokenResult(true);
      _isAdmin = tokenResult.claims?['admin'] == true;
      await _fetchUserData(user.uid);
    } else {
      _activeMode = null;
      _isAdmin = false;
    }
    notifyListeners();
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          _activeMode = data['activeMode'] as String?;
          _profileCompleted = data['profileCompleted'] ?? false;
          _name = data['name'] as String?;
          _city = data['city'] as String?;
          _state = data['state'] as String?;
          _zip = data['zip'] as String?;
          _latitude = (data['latitude'] as num?)?.toDouble();
          _longitude = (data['longitude'] as num?)?.toDouble();
          _profileImageUrl = data['profileImageUrl'] as String?;

          _helperProfileCompleted = data['helperProfileCompleted'] ?? false;
          _bio = data['bio'] as String?;
          _facebookUrl = data['facebookUrl'] as String?;
          _skills = List<String>.from(data['skills'] ?? []);
          _portfolioUrls = List<String>.from(data['portfolioUrls'] ?? []);
          _isAvailable = data['isAvailable'] ?? false;
          _gender = data['gender'] as String?;
          _languages = List<String>.from(data['languages'] ?? []);
          _clientRating = (data['clientRating'] as num?)?.toDouble() ?? 0.0;
          _clientReviewCount = (data['clientReviewCount'] as num?)?.toInt() ?? 0;
          _contractorRating = (data['contractorRating'] as num?)?.toDouble() ?? 0.0;
          _contractorReviewCount = (data['contractorReviewCount'] as num?)?.toInt() ?? 0;
          
          _payType = data['payType'] as String?;
          _payRate = data['payRate'] as String?;
          _payRange = data['payRange'] as String?;
        }
      } else {
        if (!_isAdmin) {
          debugPrint("User document does not exist. Signing out orphaned user.");
          await _auth.signOut();
        }
      }
    } catch (e) {
      debugPrint("Error fetching user role: $e");
      if (!_isAdmin) {
        await _auth.signOut();
      }
    }
  }

  Future<void> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<bool> isEmailRegistered(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      // If we can't check due to rules or offline, we just return false
      // and let Firebase Auth catch it later.
      return false;
    }
  }

  Future<void> signUpWithEmail(
    String email,
    String password,
    String initialMode,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _firestore.collection('users').doc(credential.user!.uid).set({
        'email': email,
        'activeMode': initialMode,
        'profileCompleted': false,
        'helperProfileCompleted': false,
        'isAvailable': false,
        'clientRating': 0.0,
        'clientReviewCount': 0,
        'contractorRating': 0.0,
        'contractorReviewCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _activeMode = initialMode;
      _profileCompleted = false;
      _helperProfileCompleted = false;
      _isAvailable = false;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> switchMode(String targetMode) async {
    if (_activeMode == targetMode) return;
    _activeMode = targetMode;
    notifyListeners();
    
    // Persist preference to Firestore
    if (_user != null) {
      await _firestore.collection('users').doc(_user!.uid).update({
        'activeMode': targetMode,
      });
    }
  }

  Future<void> updateProfileDetails({
    required String name,
    required String city,
    required String state,
    required String zip,
    required String facebookUrl,
  }) async {
    if (_user == null) return;
    
    double? lat;
    double? lng;
    try {
      final loc = await LocationUtils.validateAndGeocodeAddress(
        city: city,
        state: state,
        zip: zip,
      );
      lat = loc.latitude;
      lng = loc.longitude;
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }

    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'name': name,
        'city': city,
        'state': state,
        'zip': zip,
        if (lat != null) 'latitude': lat,
        if (lng != null) 'longitude': lng,
        'facebookUrl': facebookUrl,
        'profileCompleted': true,
      }).timeout(const Duration(seconds: 10));
      _name = name;
      _city = city;
      _state = state;
      _zip = zip;
      if (lat != null) _latitude = lat;
      if (lng != null) _longitude = lng;
      _profileCompleted = true;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateName(String name) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'name': name,
      });
      _name = name;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateLocation(String city, String state, String zip) async {
    if (_user == null) return;

    double? lat;
    double? lng;
    try {
      final loc = await LocationUtils.validateAndGeocodeAddress(
        city: city,
        state: state,
        zip: zip,
      );
      lat = loc.latitude;
      lng = loc.longitude;
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }

    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'city': city,
        'state': state,
        'zip': zip,
        if (lat != null) 'latitude': lat,
        if (lng != null) 'longitude': lng,
      });
      _city = city;
      _state = state;
      _zip = zip;
      if (lat != null) _latitude = lat;
      if (lng != null) _longitude = lng;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateProfileImage(String imageUrl) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'profileImageUrl': imageUrl,
      });
      _profileImageUrl = imageUrl;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateHelperSkills({required List<String> skills}) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'skills': skills,
      }).timeout(const Duration(seconds: 10));
      _skills = skills;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateBioOnly(String newBio) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'bio': newBio,
      }).timeout(const Duration(seconds: 10));
      _bio = newBio;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateHelperBio({
    required String bio,
    required String facebookUrl,
    required String gender,
    required List<String> languages,
  }) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'bio': bio,
        'facebookUrl': facebookUrl,
        'gender': gender,
        'languages': languages,
      }).timeout(const Duration(seconds: 10));
      _bio = bio;
      _facebookUrl = facebookUrl;
      _gender = gender;
      _languages = languages;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateHelperPortfolio({required List<String> portfolioUrls}) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'portfolioUrls': portfolioUrls,
        'helperProfileCompleted': true,
      }).timeout(const Duration(seconds: 10));
      _portfolioUrls = portfolioUrls;
      _helperProfileCompleted = true;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> updateHelperProfileDetails({
    required String bio,
    required List<String> skills,
    required List<String> portfolioUrls,
  }) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'bio': bio,
        'skills': skills,
        'portfolioUrls': portfolioUrls,
        'helperProfileCompleted': true,
      }).timeout(const Duration(seconds: 10));
      _bio = bio;
      _skills = skills;
      _portfolioUrls = portfolioUrls;
      _helperProfileCompleted = true;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> toggleAvailability(bool isAvailable, {String? payType, String? payRate, String? payRange}) async {
    if (_user == null) return;
    try {
      final Map<String, dynamic> updates = {
        'isAvailable': isAvailable,
      };
      
      if (payType != null || payRate != null || payRange != null) {
        updates['payType'] = payType;
        updates['payRate'] = payRate;
        updates['payRange'] = payRange;
      }
      
      await _firestore.collection('users').doc(_user!.uid).update(updates);
      
      if (payType != null || payRate != null || payRange != null) {
        _payType = payType;
        _payRate = payRate;
        _payRange = payRange;
      }

      if (isAvailable) {
        // Sync vital details to an unauthenticated list exclusively for fast Client fetching
        await _firestore
            .collection('available_contractors')
            .doc(_user!.uid)
            .set({
              'name': _name,
              'city': _city,
              'state': _state,
              'zip': _zip,
              'latitude': _latitude,
              'longitude': _longitude,
              'bio': _bio,
              'skills': _skills,
              'gender': _gender,
              'languages': _languages,
              'payType': _payType,
              'payRate': _payRate,
              'payRange': _payRange,
              'contractorRating': _contractorRating,
              'contractorReviewCount': _contractorReviewCount,
              'timestamp': FieldValue.serverTimestamp(),
            });
      } else {
        // Drop them from the fast index explicitly
        await _firestore
            .collection('available_contractors')
            .doc(_user!.uid)
            .delete();
      }

      _isAvailable = isAvailable;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> deleteAccount() async {
    if (_user == null) return;
    try {
      final uid = _user!.uid;

      // 1. Delete active jobs
      final jobsSnapshot = await _firestore
          .collection('jobs')
          .where('employerId', isEqualTo: uid)
          .get();
      for (final doc in jobsSnapshot.docs) {
        final status = doc.data()['status'];
        if (status != 'completed' && status != 'historical') {
          await doc.reference.delete();
        }
      }

      // 2. Delete available_contractors document (if any)
      try {
        await _firestore.collection('available_contractors').doc(uid).delete();
      } catch (_) {}

      // 3. Delete user document
      try {
        await _firestore.collection('users').doc(uid).delete();
      } catch (_) {}

      // 4. Delete Auth user
      try {
        await _user!.delete();
      } catch (e) {
        // If delete fails (e.g., requires-recent-login), sign them out to force re-auth
        await _auth.signOut();
        _user = null;
        notifyListeners();
        throw Exception('Data deleted, but Auth deletion failed: $e. Please log in again to fully delete your account.');
      }

      // Sign out and clear local state
      try {
        await _auth.signOut();
      } catch (_) {}

      _user = null;
      _activeMode = null;
      _isAdmin = false;
      _profileCompleted = false;
      _name = null;
      _city = null;
      _state = null;
      _zip = null;
      _latitude = null;
      _longitude = null;
      _profileImageUrl = null;
      _helperProfileCompleted = false;
      _bio = null;
      _skills = [];
      _portfolioUrls = [];
      _isAvailable = false;
      _gender = null;
      _languages = [];
      _payType = null;
      _payRate = null;
      _payRange = null;
      _clientRating = 0.0;
      _clientReviewCount = 0;
      _contractorRating = 0.0;
      _contractorReviewCount = 0;
      
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
