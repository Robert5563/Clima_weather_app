/// Weather model class that maps weather condition codes to icons, descriptions, and videos
/// Provides static methods to retrieve weather-related assets based on condition codes
/// Uses WeatherAPI.com condition codes for mapping
class WeatherModel {
  /// Comprehensive mapping of weather condition codes to their visual representations
  /// Each condition code maps to an icon emoji, description, and video file
  /// Based on WeatherAPI.com condition codes
  static final Map<int, Map<String, String>> _weatherConditions = {
    // Clear conditions
    1000: {
      'icon': '☀️',
      'description': 'Clear',
      'video': 'clearsky.mp4',
    },
    
    // Partly cloudy conditions
    1003: {
      'icon': '🌤️',
      'description': 'Partly Cloudy',
      'video': 'partlycloudy.mp4',
    },
    
    // Cloudy conditions
    1006: {
      'icon': '☁️',
      'description': 'Cloudy',
      'video': 'Cloudy.mp4',
    },
    
    // Overcast and fog conditions
    1009: {
      'icon': '🌫️',
      'description': 'Overcast',
      'video': 'fog.mp4',
    },
    1030: {
      'icon': '🌫️',
      'description': 'Mist',
      'video': 'fog.mp4',
    },
    
    // Rain conditions
    1063: {
      'icon': '🌦️',
      'description': 'Patchy rain possible',
      'video': 'Rain.mp4',
    },
    1066: {
      'icon': '🌨️',
      'description': 'Patchy snow possible',
      'video': 'snow.mp4',
    },
    1069: {
      'icon': '🌧️❄️',
      'description': 'Patchy sleet possible',
      'video': 'Rain.mp4',
    },
    1072: {
      'icon': '🌧️',
      'description': 'Patchy freezing drizzle possible',
      'video': 'Rain.mp4',
    },
    
    // Thunderstorm conditions
    1087: {
      'icon': '⛈️',
      'description': 'Thundery outbreaks possible',
      'video': 'Thunderstorm.mp4',
    },
    
    // Snow conditions
    1114: {
      'icon': '🌬️🌨️',
      'description': 'Blowing snow',
      'video': 'snow.mp4',
    },
    1117: {
      'icon': '🌨️🌪️',
      'description': 'Blizzard',
      'video': 'snow.mp4',
    },
    
    // Fog conditions
    1135: {
      'icon': '🌫️',
      'description': 'Fog',
      'video': 'fog.mp4',
    },
    1147: {
      'icon': '🌫️❄️',
      'description': 'Freezing fog',
      'video': 'fog.mp4',
    },
    
    // Drizzle conditions
    1150: {
      'icon': '🌧️',
      'description': 'Patchy light drizzle',
      'video': 'Rain.mp4',
    },
    1153: {
      'icon': '🌧️',
      'description': 'Light drizzle',
      'video': 'Rain.mp4',
    },
    1168: {
      'icon': '🌧️❄️',
      'description': 'Freezing drizzle',
      'video': 'Rain.mp4',
    },
    1171: {
      'icon': '🌧️❄️',
      'description': 'Heavy freezing drizzle',
      'video': 'Rain.mp4',
    },
    
    // Rain conditions (continued)
    1180: {
      'icon': '🌦️',
      'description': 'Patchy light rain',
      'video': 'Rain.mp4',
    },
    1183: {
      'icon': '🌦️',
      'description': 'Light rain',
      'video': 'Rain.mp4',
    },
    1186: {
      'icon': '🌧️',
      'description': 'Moderate rain at times',
      'video': 'Rain.mp4',
    },
    1189: {
      'icon': '🌧️',
      'description': 'Moderate rain',
      'video': 'Rain.mp4',
    },
    1192: {
      'icon': '🌧️',
      'description': 'Heavy rain at times',
      'video': 'Rain.mp4',
    },
    1195: {
      'icon': '🌧️',
      'description': 'Heavy rain',
      'video': 'Rain.mp4',
    },
    1198: {
      'icon': '🌧️❄️',
      'description': 'Light freezing rain',
      'video': 'Rain.mp4',
    },
    1201: {
      'icon': '🌧️❄️',
      'description': 'Moderate or heavy freezing rain',
      'video': 'Rain.mp4',
    },
    
    // Sleet conditions
    1204: {
      'icon': '🌧️❄️',
      'description': 'Light sleet',
      'video': 'snow.mp4',
    },
    1207: {
      'icon': '🌧️❄️',
      'description': 'Moderate or heavy sleet',
      'video': 'snow.mp4',
    },
    
    // Snow conditions (continued)
    1210: {
      'icon': '🌨️',
      'description': 'Patchy light snow',
      'video': 'snow.mp4',
    },
    1213: {
      'icon': '🌨️',
      'description': 'Light snow',
      'video': 'snow.mp4',
    },
    1216: {
      'icon': '🌨️',
      'description': 'Patchy moderate snow',
      'video': 'snow.mp4',
    },
    1219: {
      'icon': '🌨️',
      'description': 'Moderate snow',
      'video': 'snow.mp4',
    },
    1222: {
      'icon': '🌨️',
      'description': 'Patchy heavy snow',
      'video': 'snow.mp4',
    },
    1225: {
      'icon': '🌨️',
      'description': 'Heavy snow',
      'video': 'snow.mp4',
    },
    
    // Ice pellet conditions
    1237: {
      'icon': '🌧️❄️',
      'description': 'Ice pellets',
      'video': 'snow.mp4',
    },
    
    // Rain shower conditions
    1240: {
      'icon': '🌦️',
      'description': 'Light rain shower',
      'video': 'Rain.mp4',
    },
    1243: {
      'icon': '🌧️',
      'description': 'Moderate or heavy rain shower',
      'video': 'Rain.mp4',
    },
    1246: {
      'icon': '🌧️',
      'description': 'Torrential rain shower',
      'video': 'Rain.mp4',
    },
    
    // Sleet shower conditions
    1249: {
      'icon': '🌧️❄️',
      'description': 'Light sleet showers',
      'video': 'Rain.mp4',
    },
    1252: {
      'icon': '🌧️❄️',
      'description': 'Moderate or heavy sleet showers',
      'video': 'snow.mp4',
    },
    
    // Snow shower conditions
    1255: {
      'icon': '🌨️',
      'description': 'Light snow showers',
      'video': 'snow.mp4',
    },
    1258: {
      'icon': '🌨️',
      'description': 'Moderate or heavy snow showers',
      'video': 'snow.mp4',
    },
    
    // Ice pellet shower conditions
    1261: {
      'icon': '🌧️❄️',
      'description': 'Light showers of ice pellets',
      'video': 'snow.mp4',
    },
    1264: {
      'icon': '🌧️❄️',
      'description': 'Moderate or heavy showers of ice pellets',
      'video': 'snow.mp4',
    },
    
    // Thunderstorm with precipitation conditions
    1273: {
      'icon': '⛈️🌦️',
      'description': 'Patchy light rain with thunder',
      'video': 'Thunderstorm.mp4',
    },
    1276: {
      'icon': '⛈️🌧️',
      'description': 'Moderate or heavy rain with thunder',
      'video': 'Thunderstorm.mp4',
    },
    1279: {
      'icon': '⛈️🌨️',
      'description': 'Patchy light snow with thunder',
      'video': 'Thunderstorm.mp4',
    },
    1282: {
      'icon': '⛈️🌨️',
      'description': 'Moderate or heavy snow with thunder',
      'video': 'Thunderstorm.mp4',
    },
  };

  /// Gets the weather icon emoji for a given condition code
  /// 
  /// [code] - The weather condition code from the API
  /// Returns the corresponding emoji icon, or '❓' if code not found
  static String getWeatherIcon(int code) {
    return _weatherConditions[code]?['icon'] ?? '❓';
  }

  /// Gets the weather description for a given condition code
  /// 
  /// [code] - The weather condition code from the API
  /// Returns the human-readable description, or 'Unknown' if code not found
  static String getWeatherDescription(int code) {
    return _weatherConditions[code]?['description'] ?? 'Unknown';
  }

  /// Gets the video filename for a given condition code
  /// 
  /// [code] - The weather condition code from the API
  /// Returns the video filename, or 'default.mp4' if code not found
  static String getWeatherVideo(int code) {
    return _weatherConditions[code]?['video'] ?? 'default.mp4';
  }

  /// Gets the full video path for a given condition code
  /// Constructs the complete asset path for video backgrounds
  /// 
  /// [code] - The weather condition code from the API
  /// Returns the full path to the video asset in the assets/videos/ directory
  static String getVideoPath(int code) {
    final file = getWeatherVideo(code);
    return 'assets/videos/$file';
  }
}
