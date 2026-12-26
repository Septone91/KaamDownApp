import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:geocoding/geocoding.dart';
import 'package:app/utils/location_utils.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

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
  String? _status;

  bool _helperProfileCompleted = false;
  String? _bio;
  List<String> _skills = [];
  List<String> _portfolioUrls = [];
  bool _isAvailable = false;
  bool _isFacebookVerified = false;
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
  String? get status => _status;

  bool get helperProfileCompleted => _helperProfileCompleted;
  String? get bio => _bio;
  List<String> get skills => _skills;
  List<String> get portfolioUrls => _portfolioUrls;
  bool get isAvailable => _isAvailable;
  bool get isFacebookVerified => _isFacebookVerified;
  bool get isFacebookUser => _user?.providerData.any((p) => p.providerId == 'facebook.com') ?? false;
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
      _profileCompleted = false;
      _name = null;
      _city = null;
      _state = null;
      _zip = null;
      _latitude = null;
      _longitude = null;
      _profileImageUrl = null;
      _status = null;
      _helperProfileCompleted = false;
      _bio = null;
      _skills = [];
      _portfolioUrls = [];
      _isAvailable = false;
      _isFacebookVerified = false;
      _facebookUrl = null;
      _gender = null;
      _languages = [];
      _clientRating = 0.0;
      _clientReviewCount = 0;
      _contractorRating = 0.0;
      _contractorReviewCount = 0;
      _payType = null;
      _payRate = null;
      _payRange = null;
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
          _status = data['status'] as String?;

          _helperProfileCompleted = data['helperProfileCompleted'] ?? false;
          _bio = data['bio'] as String?;
          _isFacebookVerified = data['isFacebookVerified'] ?? false;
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
          .get()
          .timeout(const Duration(seconds: 5));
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

  Future<void> signUpAndCompleteProfile({
    required String email,
    required String password,
    required String role,
    required String name,
    required String city,
    required String state,
    required String zip,
    required bool isFacebookVerified,
    required String facebookUrl,
  }) async {
    try {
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

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _firestore.collection('users').doc(credential.user!.uid).set({
        'email': email,
        'activeMode': role,
        'name': name,
        'city': city,
        'state': state,
        'zip': zip,
        if (lat != null) 'latitude': lat,
        if (lng != null) 'longitude': lng,
        'isFacebookVerified': isFacebookVerified,
        'facebookUrl': facebookUrl,
        'profileCompleted': true, // All users have completed this step
        'helperProfileCompleted': false,
        'isAvailable': false,
        'clientRating': 0.0,
        'clientReviewCount': 0,
        'contractorRating': 0.0,
        'contractorReviewCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _activeMode = role;
      _name = name;
      _city = city;
      _state = state;
      _zip = zip;
      if (lat != null) _latitude = lat;
      if (lng != null) _longitude = lng;
      _isFacebookVerified = isFacebookVerified;
      _facebookUrl = facebookUrl;
      _profileCompleted = true;
      _helperProfileCompleted = false;
      _isAvailable = false;
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> createFirestoreProfileIfMissing(String role) async {
    if (_user == null) return;
    
    _firestore.collection('users').doc(_user!.uid).set({
      'email': _user!.email ?? '',
      'activeMode': role,
      'profileCompleted': false,
      'helperProfileCompleted': false,
      'isAvailable': false,
      'clientRating': 0.0,
      'clientReviewCount': 0,
      'contractorRating': 0.0,
      'contractorReviewCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _activeMode = role;
    _profileCompleted = false;
    _helperProfileCompleted = false;
    _isAvailable = false;
    notifyListeners();
  }

  Future<void> signInWithFacebook(String initialMode) async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final OAuthCredential credential = FacebookAuthProvider.credential(result.accessToken!.tokenString);
        final UserCredential userCredential = await _auth.signInWithCredential(credential);
        
        final userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
        if (!userDoc.exists) {
          final userData = await FacebookAuth.instance.getUserData(fields: "name");
          await _firestore.collection('users').doc(userCredential.user!.uid).set({
            'email': userCredential.user!.email ?? '',
            'name': userData['name'],
            'activeMode': initialMode,
            'profileCompleted': false,
            'helperProfileCompleted': false,
            'isAvailable': false,
            'clientRating': 0.0,
            'clientReviewCount': 0,
            'contractorRating': 0.0,
            'contractorReviewCount': 0,
            'isFacebookVerified': true,
            'facebookUrl': 'https://facebook.com/${userData['id']}',
            'createdAt': FieldValue.serverTimestamp(),
          });
          _activeMode = initialMode;
          _profileCompleted = false;
          _helperProfileCompleted = false;
          _isAvailable = false;
          _isFacebookVerified = true;
          _facebookUrl = 'https://facebook.com/${userData['id']}';
          _name = userData['name'] as String?;
        }
        notifyListeners();
      } else {
        throw Exception(result.message ?? 'Facebook login failed');
      }
    } catch (e) {
      throw Exception('Facebook Login Error: $e');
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

  Future<String?> linkFacebookAccount() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData(fields: "id,name");
        final String fbId = userData['id'];
        return 'https://facebook.com/$fbId';
      } else {
        throw Exception(result.message ?? 'Facebook login failed');
      }
    } catch (e) {
      throw Exception('Facebook Login Error: $e');
    }
  }

  Future<void> updateProfileDetails({
    required String name,
    required String city,
    required String state,
    required String zip,
    required bool isFacebookVerified,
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
        'isFacebookVerified': isFacebookVerified,
        'facebookUrl': facebookUrl,
        'profileCompleted': true,
      }).timeout(const Duration(seconds: 10));
      _name = name;
      _city = city;
      _state = state;
      _zip = zip;
      if (lat != null) _latitude = lat;
      if (lng != null) _longitude = lng;
      _isFacebookVerified = isFacebookVerified;
      _facebookUrl = facebookUrl;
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
    required bool isFacebookVerified,
    required String facebookUrl,
    required String gender,
    required List<String> languages,
  }) async {
    if (_user == null) return;
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'bio': bio,
        'isFacebookVerified': isFacebookVerified,
        'facebookUrl': facebookUrl,
        'gender': gender,
        'languages': languages,
      }).timeout(const Duration(seconds: 10));
      _bio = bio;
      _isFacebookVerified = isFacebookVerified;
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
    
    if (_status == 'suspended') {
      throw Exception('Account is suspended. You cannot turn on availability until the issue is resolved.');
    }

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

  Future<void> deleteAccount({String? password}) async {
    final uid = _user?.uid;
    if (uid == null) return;

    try {
      // 1. Re-authenticate
      if (isFacebookUser) {
        final LoginResult result = await FacebookAuth.instance.login();
        if (result.status == LoginStatus.success) {
          final OAuthCredential credential = FacebookAuthProvider.credential(result.accessToken!.tokenString);
          await _user!.reauthenticateWithCredential(credential);
        } else {
          throw Exception('Facebook re-authentication failed.');
        }
      } else {
        if (password == null || password.isEmpty) {
          throw Exception('Password is required for account deletion.');
        }
        AuthCredential credential = EmailAuthProvider.credential(
          email: _user!.email!,
          password: password,
        );
        await _user!.reauthenticateWithCredential(credential);
      }

      // 2. Call Cloud Function to delete
      final callable = FirebaseFunctions.instance.httpsCallable('deleteAccount');
      await callable.call();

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
    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}
    await _auth.signOut();
  }
}
