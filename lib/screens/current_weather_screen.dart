import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/weather.dart';

/// Current weather screen that displays detailed weather information
/// Shows current conditions, hourly forecast, and 7-day forecast
class CurrentWeatherScreen extends StatelessWidget {
  final Map<String, dynamic> currentData;
  final Map<String, dynamic> forecastData;
  final List<dynamic> daily;
  final String cityName;

  const CurrentWeatherScreen({
    super.key,
    required this.currentData,
    required this.forecastData,
    required this.daily,
    required this.cityName,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    // Extract current weather data
    final conditionCode = currentData['current']['condition']['code'];
    final icon = WeatherModel.getWeatherIcon(conditionCode);
    final description = WeatherModel.getWeatherDescription(conditionCode);
    final temp = currentData['current']['temp_c'];
    // Extract hourly forecast data for the current day
    final hourly = forecastData['forecast']['forecastday'][0]['hour'];
    // Debug: Print hourly data info for troubleshooting
    if (kDebugMode) {
      print('Hourly forecast for $cityName:');
      print('Number of hours:  [33m${hourly.length} [0m');
      if (hourly.isNotEmpty) {
        print('First hour: ${hourly[0]['time']} - ${hourly[0]['temp_c']}°C');
        print('Last hour: ${hourly[hourly.length - 1]['time']} - ${hourly[hourly.length - 1]['temp_c']}°C');
      }
    }
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04, // ~16 on 400px
          vertical: screenHeight * 0.03,  // ~24 on 800px
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // City name header
            _buildCityHeader(screenWidth),
            SizedBox(height: screenHeight * 0.02),
            // Weather icon
            _buildWeatherIcon(icon, screenWidth),
            // Temperature display
            _buildTemperatureDisplay(temp, screenWidth),
            // Weather description
            _buildWeatherDescription(description, screenWidth),
            SizedBox(height: screenHeight * 0.03),
            // Weather details container
            _buildWeatherDetails(screenWidth, screenHeight),
            SizedBox(height: screenHeight * 0.03),
            // Hourly forecast section
            _buildHourlyForecast(hourly, screenWidth, screenHeight),
            SizedBox(height: screenHeight * 0.03),
            // 7-day forecast section
            _buildWeeklyForecast(screenWidth, screenHeight),
          ],
        ),
      ),
    );
  }

  /// Builds the city name header
  Widget _buildCityHeader(double screenWidth) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        cityName,
        style: TextStyle(
          fontSize: screenWidth * 0.08, // ~32 on 400px
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Builds the weather icon display
  Widget _buildWeatherIcon(String icon, double screenWidth) {
    return Center(
      child: Text(icon, style: TextStyle(fontSize: screenWidth * 0.12)), // ~48 on 400px
    );
  }

  /// Builds the temperature display with description
  Widget _buildTemperatureDisplay(double temp, double screenWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        SizedBox(width: screenWidth * 0.18), // ~70 on 400px
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${temp.toStringAsFixed(1)}°C',
            style: TextStyle(
              fontSize: screenWidth * 0.12, // ~48 on 400px
              fontWeight: FontWeight.w300,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.02), // ~8 on 400px
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '(${_getTemperatureDescription(temp)})',
            style: TextStyle(
              fontSize: screenWidth * 0.04, // ~16 on 400px
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the weather description text
  Widget _buildWeatherDescription(String description, double screenWidth) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        description,
        style: TextStyle(
          fontSize: screenWidth * 0.05, // ~20 on 400px
          fontStyle: FontStyle.italic,
          color: Colors.white70,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Builds the weather details container with current conditions
  Widget _buildWeatherDetails(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04), // ~16 on 400px
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Left column with 3 weather details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(Icons.thermostat, 'Feels Like', '${currentData['current']['feelslike_c']}°C', screenWidth),
                SizedBox(height: screenHeight * 0.01),
                _buildDetailRow(Icons.wb_sunny, 'UV Index', '${currentData['current']['uv']}', screenWidth),
                SizedBox(height: screenHeight * 0.01),
                _buildDetailRow(Icons.speed, 'Pres.', '${currentData['current']['pressure_mb']} mb', screenWidth),
              ],
            ),
          ),
          // Vertical divider
          Container(
            width: 1,
            height: screenHeight * 0.09, // ~72 on 800px
            color: Colors.white24,
            margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
          ),
          // Right column with 3 weather details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(Icons.air, 'Wind', '${currentData['current']['wind_kph']} kph', screenWidth),
                SizedBox(height: screenHeight * 0.01),
                _buildDetailRow(Icons.remove_red_eye, 'Visibility', '${currentData['current']['vis_km']} km', screenWidth),
                SizedBox(height: screenHeight * 0.01),
                _buildDetailRow(Icons.water_drop, 'Humidity', '${currentData['current']['humidity']}%', screenWidth),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the hourly forecast section
  Widget _buildHourlyForecast(List<dynamic> hourly, double screenWidth, double screenHeight) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Hourly Forecast',
            style: TextStyle(fontSize: screenWidth * 0.05, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: screenHeight * 0.015),
        SizedBox(
          height: screenHeight * 0.15, // ~120 on 800px
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: hourly.where((hour) {
              final hourTime = DateTime.parse(hour['time']);
              final cityLocalTime = DateTime.parse(currentData['location']['localtime']);
              return hourTime.isAfter(cityLocalTime.subtract(const Duration(hours: 1)));
            }).length,
            itemBuilder: (context, index) {
              return _buildHourlyItem(hourly, index, screenWidth, screenHeight);
            },
          ),
        ),
      ],
    );
  }

  /// Builds an individual hourly forecast item
  Widget _buildHourlyItem(List<dynamic> hourly, int index, double screenWidth, double screenHeight) {
    final filteredHourly = hourly.where((hour) {
      final hourTime = DateTime.parse(hour['time']);
      final cityLocalTime = DateTime.parse(currentData['location']['localtime']);
      return hourTime.isAfter(cityLocalTime.subtract(const Duration(hours: 1)));
    }).toList();
    final hourData = filteredHourly[index];
    final hourTime = DateTime.parse(hourData['time']);
    final cityLocalTime = DateTime.parse(currentData['location']['localtime']);
    final hourTemp = hourData['temp_c'];
    final hourCode = hourData['condition']['code'];
    final hourIcon = WeatherModel.getWeatherIcon(hourCode);
    // Format time for display - show "Now" for city's current hour
    String time;
    if (hourTime.hour == cityLocalTime.hour && hourTime.day == cityLocalTime.day) {
      time = 'Now';
    } else if (hourTime.hour == 0) {
      time = '12AM';
    } else if (hourTime.hour == 12) {
      time = '12PM';
    } else if (hourTime.hour > 12) {
      time = '${hourTime.hour - 12}PM';
    } else {
      time = '${hourTime.hour}AM';
    }
    return Container(
      width: screenWidth * 0.2, // ~80 on 400px
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
      padding: EdgeInsets.all(screenWidth * 0.02),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              hourIcon,
              style: TextStyle(fontSize: screenWidth * 0.05),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              style: TextStyle(color: Colors.white, fontSize: screenWidth * 0.035),
              textAlign: TextAlign.center,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$hourTemp°C',
              style: TextStyle(color: Colors.white, fontSize: screenWidth * 0.035),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the 7-day forecast section
  Widget _buildWeeklyForecast(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '7-Day Forecast',
              style: TextStyle(fontSize: screenWidth * 0.05, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          SizedBox(
            height: screenHeight * 0.31, // ~250 on 800px
            child: ListView.builder(
              itemCount: daily.length,
              itemBuilder: (context, index) {
                return _buildDailyItem(daily[index], screenWidth, screenHeight);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an individual daily forecast item
  Widget _buildDailyItem(Map<String, dynamic> day, double screenWidth, double screenHeight) {
    final date = day['date'];
    final avgTemp = day['day']['avgtemp_c'];
    final conditionCode = day['day']['condition']['code'];
    final icon = WeatherModel.getWeatherIcon(conditionCode);
    // Parse date and get weekday label
    final parsedDate = DateTime.parse(date);
    final now = DateTime.now();
    String dayLabel;
    if (parsedDate.year == now.year && parsedDate.month == now.month && parsedDate.day == now.day) {
      dayLabel = 'Today';
    } else if (parsedDate.year == now.year && parsedDate.month == now.month && parsedDate.day == now.add(const Duration(days: 1)).day) {
      dayLabel = 'Tomorrow';
    } else {
      dayLabel = [
        'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
      ][parsedDate.weekday - 1];
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.005),
      child: Row(
        children: [
          // Day label (left)
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                dayLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w400
                ),
                textAlign: TextAlign.left,
              ),
            ),
          ),
          // Weather icon (center)
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  icon,
                  style: TextStyle(fontSize: screenWidth * 0.07),
                ),
              ),
            ),
          ),
          // Temperature (right)
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$avgTemp°C',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.055,
                  fontWeight: FontWeight.w400
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a detail row with icon, label, and value
  Widget _buildDetailRow(IconData icon, String label, String value, double screenWidth) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: screenWidth * 0.06),
        SizedBox(width: screenWidth * 0.03),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$label: $value',
              style: TextStyle(color: Colors.white, fontSize: screenWidth * 0.04),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
      ],
    );
  }

  /// Returns a temperature description based on the temperature value
  String _getTemperatureDescription(double temp) {
    if (temp >= 30) return 'Hot';
    if (temp >= 20) return 'Warm';
    if (temp >= 10) return 'Cool';
    if (temp >= 0) return 'Cold';
    return 'Freezing';
  }
}
