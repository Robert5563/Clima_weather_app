import 'package:flutter/material.dart';
import 'dart:async';
import 'current_weather_screen.dart';
import 'package:clima/services/videobackground.dart';
import '../services/weather.dart';
import 'search_screen.dart';
import '../services/location.dart';
import '../services/networking.dart';

/// Main weather screen that displays current weather, hourly forecast, and 7-day forecast
/// Features video backgrounds, location button, and search functionality
class WeatherHomePage extends StatefulWidget {
  final Map<String, dynamic> weatherData;
  final Map<String, dynamic> forecastData;
  final String cityName;

  const WeatherHomePage({
    super.key,
    required this.weatherData,
    required this.forecastData,
    required this.cityName,
  });

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  // Weather data state variables
  late Map<String, dynamic> weatherData;
  late Map<String, dynamic> forecastData;
  late String cityName;
  
  // Timer for auto-refresh functionality
  Timer? _refreshTimer;
  
  // Flag to prevent multiple navigation attempts
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    // Initialize state with passed data
    weatherData = widget.weatherData;
    forecastData = widget.forecastData;
    cityName = widget.cityName;
    
    // Start auto-refresh timer (every 2 hours)
    _refreshTimer = Timer.periodic(const Duration(hours: 2), (timer) {
      _refreshWeatherData();
    });
  }

  @override
  void dispose() {
    // Clean up timer when widget is disposed
    _refreshTimer?.cancel();
    super.dispose();
  }

  /// Refreshes weather data for the current location
  /// Called automatically every 2 hours to keep data fresh
  Future<void> _refreshWeatherData() async {
    try {
      // Get current device location
      final location = await LocationService().getCurrentLocation();
      if (location != null) {
        // Fetch fresh weather data
        final newWeatherData = await WeatherService().fetchCurrentWeather(
          location.latitude,
          location.longitude,
        );
        final newForecastData = await WeatherService().fetchForecast(
          location.latitude,
          location.longitude,
        );

        // Update state with fresh data if widget is still mounted
        if (mounted) {
          setState(() {
            weatherData = newWeatherData;
            forecastData = newForecastData;
            cityName = 'Lagos'; // Keep the hardcoded name
          });
        }
      }
    } catch (e) {
      print('Auto-refresh failed: $e');
    }
  }

  /// Navigates to current location weather
  /// Handles location permissions, API calls, and navigation with proper state management
  Future<void> _goToCurrentLocation() async {
    if (_isNavigating || !mounted) return;
    
    // Set navigating state to prevent multiple taps
    setState(() {
      _isNavigating = true;
    });

    try {
      // Get current device location
      final location = await LocationService().getCurrentLocation();
      if (location != null && mounted) {
        // Fetch weather data for current location
        final newWeatherData = await WeatherService().fetchCurrentWeather(
          location.latitude, 
          location.longitude
        );
        final newForecastData = await WeatherService().fetchForecast(
          location.latitude, 
          location.longitude
        );
        
        // Navigate to new weather screen if still mounted
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => WeatherHomePage(
                weatherData: newWeatherData,
                forecastData: newForecastData,
                cityName: 'Lagos', // Hardcode to avoid API returning neighborhood names
              ),
            ),
            (route) => false, // Remove all previous routes
          );
        }
      }
    } catch (e) {
      // Handle errors and show user feedback
      print('Error going to current location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get current location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Reset navigating state
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Extract weather condition code for video background
    final conditionCode = weatherData['current']['condition']['code'];
    final videoAsset = WeatherModel.getVideoPath(conditionCode);
    
    // Extract daily forecast data
    final List<dynamic> daily = forecastData['forecast']['forecastday'];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Video background based on weather condition
          VideoBackground(videoAsset: videoAsset, forceEnableVideo: true),
          
          // Main weather content
          CurrentWeatherScreen(
            currentData: weatherData,
            forecastData: forecastData,
            daily: daily,
            cityName: cityName,
          ),
          
          // Location button in top left
          _buildLocationButton(),
          
          // Search button in top right
          _buildSearchButton(),
        ],
      ),
    );
  }

  /// Builds the location button with loading state
  Widget _buildLocationButton() {
    return Positioned(
      top: 40,
      left: 20,
      child: Material(
        color: Colors.transparent,
        child: IconButton(
          icon: _isNavigating 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.my_location, color: Colors.white, size: 32),
          onPressed: _isNavigating ? null : _goToCurrentLocation,
          tooltip: 'Go to current location',
        ),
      ),
    );
  }

  /// Builds the search button
  Widget _buildSearchButton() {
    return Positioned(
      top: 40,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: IconButton(
          icon: const Icon(Icons.search, color: Colors.white, size: 32),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchScreen()),
            );
          },
          tooltip: 'Search for another city',
        ),
      ),
    );
  }
}
