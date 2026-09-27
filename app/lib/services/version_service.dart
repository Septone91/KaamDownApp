import 'dart:io';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:url_launcher/url_launcher.dart';

enum VersionStatus {
  upToDate,
  softUpdate,
  forceUpdate,
}

class VersionConfig {
  final String latestVersion;
  final String minSupportedVersion;
  final String iosStoreUrl;
  final String androidStoreUrl;
  final String releaseNotes;

  VersionConfig({
    required this.latestVersion,
    required this.minSupportedVersion,
    required this.iosStoreUrl,
    required this.androidStoreUrl,
    required this.releaseNotes,
  });

  factory VersionConfig.fromFirestore(Map<String, dynamic> data) {
    return VersionConfig(
      latestVersion: data['latest_version'] ?? '1.0.0',
      minSupportedVersion: data['min_supported_version'] ?? '1.0.0',
      iosStoreUrl: data['ios_store_url'] ?? '',
      androidStoreUrl: data['android_store_url'] ?? '',
      releaseNotes: data['release_notes'] ?? '',
    );
  }
}

class VersionService {
  static const String _lastDismissedKey = 'last_soft_update_dismissed_version';
  static VersionConfig? _remoteConfig;
  static PackageInfo? _packageInfo;

  static Future<void> init() async {
    try {
      _packageInfo = await PackageInfo.fromPlatform();
    } catch (e) {
      debugPrint('Error loading package info: $e');
    }
  }

  static String get currentVersion => _packageInfo?.version ?? '1.0.0';
  static String get currentBuild => _packageInfo?.buildNumber ?? '1';

  static Future<VersionStatus> checkForUpdate() async {
    if (_packageInfo == null) return VersionStatus.upToDate;

    try {
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
      final doc = await db.collection('app_config').doc('version').get().timeout(const Duration(seconds: 5));
      
      if (!doc.exists || doc.data() == null) {
        return VersionStatus.upToDate;
      }
      
      _remoteConfig = VersionConfig.fromFirestore(doc.data()!);
      final current = _parseVersion(currentVersion);
      final minSupported = _parseVersion(_remoteConfig!.minSupportedVersion);
      final latest = _parseVersion(_remoteConfig!.latestVersion);

      // 1. Force update check
      if (_isVersionLessThan(current, minSupported)) {
        return VersionStatus.forceUpdate;
      }

      // 2. Soft update check
      if (_isVersionLessThan(current, latest)) {
        final prefs = await SharedPreferences.getInstance();
        final lastDismissed = prefs.getString(_lastDismissedKey);
        
        // If we already dismissed this specific version in this session/device
        if (lastDismissed == _remoteConfig!.latestVersion) {
          return VersionStatus.upToDate;
        }
        return VersionStatus.softUpdate;
      }

      return VersionStatus.upToDate;
    } catch (e) {
      debugPrint('Error checking for update: $e');
      // Failsafe: don't block user if offline or error
      return VersionStatus.upToDate;
    }
  }

  static VersionConfig? get remoteConfig => _remoteConfig;

  static Future<void> markSoftUpdateDismissed() async {
    if (_remoteConfig != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastDismissedKey, _remoteConfig!.latestVersion);
    }
  }

  static Future<void> launchStore() async {
    if (_remoteConfig == null) return;
    
    final urlString = Platform.isIOS ? _remoteConfig!.iosStoreUrl : _remoteConfig!.androidStoreUrl;
    if (urlString.isEmpty) return;

    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  // Simple semver parsing (major.minor.patch)
  static List<int> _parseVersion(String version) {
    try {
      final parts = version.split('+')[0].split('.');
      return parts.map((e) => int.tryParse(e) ?? 0).toList();
    } catch (e) {
      return [0, 0, 0];
    }
  }

  static bool _isVersionLessThan(List<int> v1, List<int> v2) {
    for (int i = 0; i < 3; i++) {
      final p1 = i < v1.length ? v1[i] : 0;
      final p2 = i < v2.length ? v2[i] : 0;
      if (p1 < p2) return true;
      if (p1 > p2) return false;
    }
    return false; // they are equal
  }
}
