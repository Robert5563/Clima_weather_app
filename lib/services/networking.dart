import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service class for handling weather API calls
/// Provides methods to fetch current weather and forecast data
class WeatherService {
  // WeatherAPI.com API key for authentication
  final String _apiKey = 'd376bfb3a46f4d7d97792819251107';
  
  // Base URL for the WeatherAPI.com service
  final String _baseUrl = 'https://api.weatherapi.com/v1';

  /// Fetches current weather data for a specific location using coordinates
  /// Used by LoadingScreen for current location weather
  /// 
  /// [latitude] - The latitude coordinate of the location
  /// [longitude] - The longitude coordinate of the location
  /// Returns a Map containing current weather data
  Future<Map<String, dynamic>> fetchCurrentWeather(double latitude, double longitude) async {
    try {
      // Construct API URL with coordinates
      final url = Uri.parse('$_baseUrl/current.json?key=$_apiKey&q=$latitude,$longitude');
      
      // Make HTTP GET request with timeout
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      // Check if request was successful
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch current weather: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching current weather: $e');
      rethrow;
    }
  }

  /// Fetches 7-day forecast data for a specific location using coordinates
  /// Used by LoadingScreen for current location forecast
  /// 
  /// [latitude] - The latitude coordinate of the location
  /// [longitude] - The longitude coordinate of the location
  /// Returns a Map containing forecast data
  Future<Map<String, dynamic>> fetchForecast(double latitude, double longitude) async {
    try {
      // Construct API URL with coordinates and forecast parameters
      final url = Uri.parse('$_baseUrl/forecast.json?key=$_apiKey&q=$latitude,$longitude&days=7&aqi=no&alerts=no');
      
      // Make HTTP GET request with timeout
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      // Check if request was successful
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch forecast: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching forecast: $e');
      rethrow;
    }
  }

  /// Fetches current weather data for a specific city by name
  /// Used by SearchScreen for city search functionality
  /// 
  /// [cityName] - The name of the city to search for
  /// Returns a Map containing current weather data
  Future<Map<String, dynamic>> fetchWeatherByCityName(String cityName) async {
    try {
      // Construct API URL with city name
      final url = Uri.parse('$_baseUrl/current.json?key=$_apiKey&q=$cityName');
      
      // Make HTTP GET request with timeout
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      // Check if request was successful
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch weather by city: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching weather by city: $e');
      rethrow;
    }
  }

  /// Fetches 7-day forecast data for a specific city by name
  /// Used by SearchScreen for city search functionality
  /// 
  /// [cityName] - The name of the city to search for
  /// Returns a Map containing forecast data
  Future<Map<String, dynamic>> fetchForecastByCityName(String cityName) async {
    try {
      // Construct API URL with city name and forecast parameters
      final url = Uri.parse('$_baseUrl/forecast.json?key=$_apiKey&q=$cityName&days=7&aqi=no&alerts=no');
      
      // Make HTTP GET request with timeout
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      // Check if request was successful
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch forecast by city: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching forecast by city: $e');
      rethrow;
    }
  }
}
