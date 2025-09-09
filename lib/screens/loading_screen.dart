import 'package:clima/services/networking.dart';
import 'package:flutter/material.dart';
import '../services/location.dart';
import 'weather_home_page.dart';

/// Loading screen that appears when the app starts
/// Handles location permissions, fetches initial weather data, and shows loading state
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  // Service instances for weather data and location
  final WeatherService _weatherService = WeatherService();
  
  // State variables to track loading and error states
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Start fetching weather data when the screen initializes
    _fetchWeatherData();
  }

  /// Fetches weather data for the current location
  /// Handles location permissions, API calls, and navigation to main screen
  Future<void> _fetchWeatherData() async {
    try {
      // Set loading state and clear any previous errors
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      // Get current device location
      final location = await LocationService().getCurrentLocation();

      // Check if location was successfully obtained
      if (location?.latitude == null || location?.longitude == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Unable to get location. Please check your location permissions.';
        });
        return;
      }

      // Fetch current weather data for the location
      final weatherData = await _weatherService.fetchCurrentWeather(
        location!.latitude,
        location.longitude,
      );

      // Fetch 7-day forecast data for the location
      final forecastData = await _weatherService.fetchForecast(
        location.latitude,
        location.longitude,
      );

      // Use hardcoded city name to avoid API returning neighborhood names
      const cityName = 'Lagos';

      // Navigate to main weather screen if widget is still mounted
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => WeatherHomePage(
              weatherData: weatherData,
              forecastData: forecastData,
              cityName: cityName,
            ),
          ),
        );
      }
    } catch (e) {
      // Handle any errors during data fetching
      debugPrint('Failed to load weather data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load weather data. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Beautiful gradient background for the loading screen
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E3A8A), // Deep blue
              Color(0xFF3B82F6), // Medium blue
              Color(0xFF60A5FA), // Light blue
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Weather icon with glassmorphism effect
                  _buildWeatherIcon(),
                  
                  const SizedBox(height: 32),
                  
                  // App title
                  _buildAppTitle(),
                  
                  const SizedBox(height: 12),
                  
                  // Subtitle
                  _buildSubtitle(),
                  
                  const SizedBox(height: 48),
                  
                  // Loading or error state
                  _buildLoadingOrErrorState(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the weather icon with glassmorphism styling
  Widget _buildWeatherIcon() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: const Icon(
        Icons.wb_sunny,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  /// Builds the app title with proper styling
  Widget _buildAppTitle() {
    return const Text(
      'CLIMA',
      style: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: 4,
      ),
    );
  }

  /// Builds the subtitle text
  Widget _buildSubtitle() {
    return const Text(
      'Weather Updates',
      style: TextStyle(
        fontSize: 18,
        color: Colors.white70,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  /// Builds the loading indicator or error message based on current state
  Widget _buildLoadingOrErrorState() {
    if (_isLoading) {
      return Column(
        children: [
          const CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          const Text(
            'Getting your location...',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      );
    } else if (_errorMessage.isNotEmpty) {
      return _buildErrorContainer();
    }
    
    return const SizedBox.shrink();
  }

  /// Builds the error message container with retry functionality
  Widget _buildErrorContainer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchWeatherData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
