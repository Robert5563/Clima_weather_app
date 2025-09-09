import 'package:flutter/material.dart';
import 'weather_home_page.dart';
import '../services/networking.dart';

/// Search screen that allows users to search for weather in different cities
/// Features a beautiful map background, search suggestions, and city search functionality
class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // Controller for the search text field
  final TextEditingController _controller = TextEditingController();
  
  // Service instance for weather API calls
  final WeatherService _weatherService = WeatherService();

  // State variables for UI and search functionality
  bool _isLoading = false;
  String? _error;
  List<String> _suggestions = [];
  bool _showSuggestions = false;

  // Popular cities list for search suggestions
  // These cities will appear as suggestions when user types
  final List<String> _popularCities = [
    'Lagos, Nigeria',
    'Abuja, Nigeria',
    'Kano, Nigeria',
    'Ibadan, Nigeria',
    'Port Harcourt, Nigeria',
    'London, UK',
    'New York, USA',
    'Tokyo, Japan',
    'Paris, France',
    'Berlin, Germany',
    'Moscow, Russia',
    'Beijing, China',
    'Mumbai, India',
    'Sydney, Australia',
    'Toronto, Canada',
    'São Paulo, Brazil',
    'Mexico City, Mexico',
    'Cairo, Egypt',
    'Johannesburg, South Africa',
    'Nairobi, Kenya',
  ];

  @override
  void initState() {
    super.initState();
    // Add listener to text field for real-time suggestions
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    // Clean up resources when widget is disposed
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  /// Handles text changes in the search field
  /// Filters popular cities based on user input and shows suggestions
  void _onTextChanged() {
    final query = _controller.text.toLowerCase().trim();
    
    if (query.isEmpty) {
      // Clear suggestions if search field is empty
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
    } else {
      // Filter popular cities based on search query
      final filtered = _popularCities
          .where((city) => city.toLowerCase().contains(query))
          .take(8) // Limit to 8 suggestions for better UX
          .toList();
      
      setState(() {
        _suggestions = filtered;
        _showSuggestions = true;
      });
    }
  }

  /// Searches for weather data for the entered city
  /// Handles API calls, loading states, and navigation to weather screen
  Future<void> _searchCity() async {
    final city = _controller.text.trim();
    if (city.isEmpty) return;

    // Set loading state and clear previous errors
    setState(() {
      _isLoading = true;
      _error = null;
      _showSuggestions = false;
    });

    try {
      // Fetch weather data for the searched city
      final weatherData = await _weatherService.fetchWeatherByCityName(city);
      final forecastData = await _weatherService.fetchForecastByCityName(city);
      
      // Extract city name from API response
      final cityName = weatherData['location']['name'];

      // Navigate to weather screen with fetched data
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
    } catch (e) {
      // Handle search errors
      setState(() {
        _error = 'City not found or network error.';
        _isLoading = false;
      });
    }
  }

  /// Handles selection of a suggestion from the list
  /// Sets the selected city in the search field and triggers search
  void _selectSuggestion(String city) {
    _controller.text = city;
    _searchCity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map background with gradient overlay
          _buildMapBackground(),
          
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Custom app bar
                _buildAppBar(),
                
                // Centered search section
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Search icon with glow effect
                          _buildSearchIcon(),
                          const SizedBox(height: 32),
                          
                          // Search text field
                          _buildSearchField(),
                          // Suggestions section appears right below the search field
                          if (_showSuggestions && _suggestions.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildSuggestionsSection(),
                          ],
                          const SizedBox(height: 24),
                          
                          // Search button
                          _buildSearchButton(),
                          
                          // Error message
                          if (_error != null) _buildErrorMessage(),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Suggestions section
                // if (_showSuggestions && _suggestions.isNotEmpty)
                //   _buildSuggestionsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the map background with gradient overlay
  Widget _buildMapBackground() {
    return Stack(
      children: [
        // Map background container
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1E3A8A), // Deep blue
                Color(0xFF3B82F6), // Medium blue
                Color(0xFF60A5FA), // Light blue
              ],
            ),
          ),
          child: CustomPaint(
            painter: MapBackgroundPainter(),
            size: Size.infinite,
          ),
        ),
        
        // Gradient overlay for better readability
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.3),
                Colors.black.withOpacity(0.1),
                Colors.black.withOpacity(0.4),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the custom app bar with back button and title
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Back button with glassmorphism effect
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          
          // Centered title
          const Expanded(
            child: Text(
              'Search City',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    color: Colors.black26,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Spacer to balance the back button
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  /// Builds the search icon with glow effect
  Widget _buildSearchIcon() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: const Icon(
        Icons.search,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  /// Builds the search text field with enhanced styling
  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: const InputDecoration(
          hintText: 'Enter city name...',
          hintStyle: TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 18,
          ),
          prefixIcon: Icon(
            Icons.location_city,
            color: Colors.white70,
            size: 24,
          ),
        ),
        onSubmitted: (_) => _searchCity(),
      ),
    );
  }

  /// Builds the search button with enhanced styling
  Widget _buildSearchButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _searchCity,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.2),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          shadowColor: Colors.black.withOpacity(0.2),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Text(
                'Search',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  /// Builds the error message container
  Widget _buildErrorMessage() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.red.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _error!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the suggestions section with enhanced styling
  Widget _buildSuggestionsSection() {
    return Container(
      height: 320,
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Suggestions header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Popular Cities',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 2,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Suggestions list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _suggestions.length,
              itemBuilder: (context, index) {
                final city = _suggestions[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  child: ListTile(
                    title: Text(
                      city,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_city,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    onTap: () => _selectSuggestion(city),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for map background pattern
/// Creates a subtle grid pattern and city markers to simulate a map
class MapBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Paint for grid lines
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw vertical grid lines
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    // Draw horizontal grid lines
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }

    // Paint for city markers
    final cityPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Define city positions on the map
    final cities = [
      Offset(size.width * 0.2, size.height * 0.3),
      Offset(size.width * 0.8, size.height * 0.4),
      Offset(size.width * 0.4, size.height * 0.7),
      Offset(size.width * 0.7, size.height * 0.8),
      Offset(size.width * 0.3, size.height * 0.2),
    ];

    // Draw city markers
    for (final city in cities) {
      canvas.drawCircle(city, 3, cityPaint);
      canvas.drawCircle(city, 8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
