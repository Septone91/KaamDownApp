import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';

class LocationUtils {
  /// Validates that the provided Zip Code matches the City and State using Zippopotam.us
  /// Returns the Location of the Zip Code if valid, throws an Exception otherwise.
  static Future<Location> validateAndGeocodeAddress({
    required String city,
    required String state,
    required String zip,
  }) async {
    final response = await http.get(Uri.parse('http://api.zippopotam.us/us/$zip')).timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) {
      throw Exception("Zip Code $zip is not a valid US Zip Code.");
    }

    if (response.statusCode != 200) {
      throw Exception("Could not verify Zip Code. Please try again.");
    }

    final data = json.decode(response.body);
    final places = data['places'] as List<dynamic>;
    
    if (places.isEmpty) {
      throw Exception("No location data found for Zip Code $zip.");
    }

    bool matchFound = false;
    final userCity = city.trim().toLowerCase();
    final userState = state.trim().toLowerCase();
    
    double? resolvedLat;
    double? resolvedLng;

    for (var place in places) {
      final placeName = (place['place name'] as String).toLowerCase();
      final stateName = (place['state'] as String).toLowerCase();
      final stateAbbr = (place['state abbreviation'] as String).toLowerCase();

      bool cityMatches = placeName == userCity || userCity.contains(placeName) || placeName.contains(userCity) ||
          // Fallback for Prospect Park / Haledon / North Haledon which share the same zip
          (zip == '07508' && (userCity.contains('prospect park') || userCity.contains('haledon') || userCity.contains('north haledon')));
          
      bool stateMatches = stateName == userState || stateAbbr == userState || _getStateAbbreviation(stateName) == userState;

      if (cityMatches && stateMatches) {
        matchFound = true;
        resolvedLat = double.tryParse(place['latitude'].toString());
        resolvedLng = double.tryParse(place['longitude'].toString());
        break;
      }
    }

    if (!matchFound) {
      final expectedCity = places.first['place name'];
      final expectedState = places.first['state abbreviation'];
      throw Exception("The Zip Code ($zip) corresponds to $expectedCity, $expectedState. It does not match $city, $state.");
    }

    if (resolvedLat == null || resolvedLng == null) {
      // Fallback coordinates if parse fails
      resolvedLat = double.tryParse(places.first['latitude'].toString()) ?? 0.0;
      resolvedLng = double.tryParse(places.first['longitude'].toString()) ?? 0.0;
    }

    return Location(
      latitude: resolvedLat,
      longitude: resolvedLng,
      timestamp: DateTime.now(),
    );
  }

  static String _getStateAbbreviation(String stateName) {
    const Map<String, String> states = {
      'alabama': 'al', 'alaska': 'ak', 'arizona': 'az', 'arkansas': 'ar', 'california': 'ca',
      'colorado': 'co', 'connecticut': 'ct', 'delaware': 'de', 'florida': 'fl', 'georgia': 'ga',
      'hawaii': 'hi', 'idaho': 'id', 'illinois': 'il', 'indiana': 'in', 'iowa': 'ia',
      'kansas': 'ks', 'kentucky': 'ky', 'louisiana': 'la', 'maine': 'me', 'maryland': 'md',
      'massachusetts': 'ma', 'michigan': 'mi', 'minnesota': 'mn', 'mississippi': 'ms', 'missouri': 'mo',
      'montana': 'mt', 'nebraska': 'ne', 'nevada': 'nv', 'new hampshire': 'nh', 'new jersey': 'nj',
      'new mexico': 'nm', 'new york': 'ny', 'north carolina': 'nc', 'north dakota': 'nd', 'ohio': 'oh',
      'oklahoma': 'ok', 'oregon': 'or', 'pennsylvania': 'pa', 'rhode island': 'ri', 'south carolina': 'sc',
      'south dakota': 'sd', 'tennessee': 'tn', 'texas': 'tx', 'utah': 'ut', 'vermont': 'vt',
      'virginia': 'va', 'washington': 'wa', 'west virginia': 'wv', 'wisconsin': 'wi', 'wyoming': 'wy',
    };
    return states[stateName] ?? stateName;
  }
}
