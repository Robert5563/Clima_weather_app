import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Service class for handling location-related operations
/// Provides methods to get current location, city names, and coordinates
class LocationService {
  /// Gets the current device location with proper permission handling
  /// Checks location services, requests permissions, and returns position data
  /// 
  /// Returns a Position object with latitude and longitude, or null if unavailable
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled.');
        return null;
      }

      // Check current location permission status
      LocationPermission permission = await Geolocator.checkPermission();
      
      // Request permission if denied
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permissions are denied.');
          return null;
        }
      }
      
      // Handle permanently denied permissions
      if (permission == LocationPermission.deniedForever) {
        print('Location permissions are permanently denied.');
        return null;
      }

      // Get current position with timeout and high accuracy
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  /// Gets the city name for given coordinates using reverse geocoding
  /// Filters out unwanted neighborhood names and provides fallback options
  /// 
  /// [lat] - Latitude coordinate
  /// [lon] - Longitude coordinate
  /// Returns the city name as a String, or null if unavailable
  Future<String?> getCityName(double lat, double lon) async {
    try {
      print('Getting city name for coordinates: $lat, $lon at ${DateTime.now()}');
      
      // Get placemark data from coordinates
      List<Placemark> marks = await placemarkFromCoordinates(lat, lon);
      if (marks.isNotEmpty) {
        final placemark = marks.first;
        
        // Debug: Print geocoding results
        print('Geocoding result:');
        print('Locality: ${placemark.locality}');
        print('AdministrativeArea: ${placemark.administrativeArea}');
        print('SubAdministrativeArea: ${placemark.subAdministrativeArea}');
        print('Country: ${placemark.country}');
        
        // List of neighborhood names to avoid
        final avoidNeighborhoods = ['makoko'];
        
        // Return locality if it's not a neighborhood we want to avoid
        if (placemark.locality != null && 
            !avoidNeighborhoods.contains(placemark.locality!.toLowerCase())) {
          print('Returning locality: ${placemark.locality}');
          return placemark.locality;
        }
        
        // Prefer administrative area (usually the city)
        if (placemark.administrativeArea != null) {
          print('Returning administrative area: ${placemark.administrativeArea}');
          return placemark.administrativeArea;
        }
        
        // Fallback to sub-administrative area
        if (placemark.subAdministrativeArea != null) {
          print('Returning sub-administrative area: ${placemark.subAdministrativeArea}');
          return placemark.subAdministrativeArea;
        }
        
        // Last resort: return locality even if it's a neighborhood
        print('Returning locality as fallback: ${placemark.locality}');
        return placemark.locality;
      }
    } catch (e) {
      print('Geocoding error: $e');
    }
    return null;
  }

  /// Gets coordinates for a given city name using forward geocoding
  /// Converts city name to latitude and longitude coordinates
  /// 
  /// [city] - The name of the city to get coordinates for
  /// Returns a Position object with coordinates, or null if unavailable
  Future<Position?> getCoordinatesFromCity(String city) async {
    try {
      // Get location data from city name
      final locations = await locationFromAddress(city);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        
        // Create and return a Position object
        return Position(
          latitude: loc.latitude,
          longitude: loc.longitude,
          timestamp: DateTime.now(),
          accuracy: 1.0,
          altitude: 0.0,
          altitudeAccuracy: 1.0,
          heading: 0.0,
          headingAccuracy: 1.0,
          speed: 0.0,
          speedAccuracy: 1.0,
        );
      }
    } catch (e) {
      print('Error getting coordinates from city: $e');
    }
    return null;
  }
}
