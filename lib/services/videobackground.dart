import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// Widget that provides video backgrounds for weather conditions
/// Handles video initialization, playback, and fallback to gradient backgrounds
/// Automatically disables videos on emulators to prevent MediaCodec crashes
class VideoBackground extends StatefulWidget {
  final String videoAsset;
  final bool forceEnableVideo; // Parameter for testing videos on emulator

  const VideoBackground({
    super.key, 
    required this.videoAsset,
    this.forceEnableVideo = false, // Default to false for safety
  });

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> with WidgetsBindingObserver {
  // Video player controller for managing video playback
  VideoPlayerController? _controller;
  
  // Flag to indicate if fallback background should be used
  bool _useFallback = false;
  
  // Flag to indicate if video is currently initializing
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    // Add observer for app lifecycle changes
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
  }

  @override
  void dispose() {
    // Remove observer and dispose video controller
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    print('VideoBackground disposed and controller released');
    super.dispose();
  }

  /// Safely disposes the video controller with error handling
  void _disposeController() {
    try {
      _controller?.pause();
      _controller?.dispose();
      _controller = null;
    } catch (e) {
      print("Error disposing video controller: $e");
    }
  }

  /// Handles app lifecycle state changes to pause/resume video
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null) return;
    try {
      if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
        _controller!.pause();
      } else if (state == AppLifecycleState.resumed) {
        _controller!.play();
      }
    } catch (e) {
      print("Error handling app lifecycle state: $e");
    }
  }

  /// Initializes the video player with proper error handling
  /// Skips video on debug mode (emulator) to avoid MediaCodec issues
  Future<void> _initializeVideo() async {
    if (!mounted) return;
    
    // Set initial state
    setState(() {
      _isInitializing = true;
      _useFallback = false;
    });

    // Skip video on debug mode (emulator) to avoid MediaCodec issues
    // Unless forceEnableVideo is true for testing
    if (kDebugMode && !widget.forceEnableVideo) {
      print("Skipping video background in debug mode to avoid MediaCodec issues");
      print("Videos will work on real devices and release builds");
      print("Set forceEnableVideo: true to test videos on emulator");
      setState(() {
        _useFallback = true;
        _isInitializing = false;
      });
      return;
    }

    try {
      // Dispose any existing controller
      _disposeController();
      
      // Add delay to allow memory to be reclaimed
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

      // Create new video controller with asset
      _controller = VideoPlayerController.asset(widget.videoAsset);

      // Initialize video with timeout
      await _controller!.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Video initialization timeout');
        },
      );

      if (!mounted) return;

      // Configure video settings
      _controller!
        ..setLooping(true)
        ..setVolume(0);

      // Start playing the video
      await _controller!.play();

      if (mounted) {
        setState(() {
          _useFallback = false;
          _isInitializing = false;
        });
      }
    } catch (e) {
      print("Error initializing video: $e");
      _disposeController();
      
      if (mounted) {
        setState(() {
          _useFallback = true;
          _isInitializing = false;
        });
      }
    }
  }

  /// Handles widget updates when video asset or force enable setting changes
  @override
  void didUpdateWidget(VideoBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.videoAsset != oldWidget.videoAsset || 
        widget.forceEnableVideo != oldWidget.forceEnableVideo) {
      _initializeVideo();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use fallback on debug mode (emulator) to avoid MediaCodec issues
    if (_useFallback || _isInitializing) {
      return _buildFallbackBackground();
    }

    // Show video if controller is initialized
    if (_controller != null && _controller!.value.isInitialized) {
      try {
        return SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.size.width,
              height: _controller!.value.size.height,
              child: VideoPlayer(_controller!),
            ),
          ),
        );
      } catch (e) {
        print("Error building video player: $e");
        return _buildFallbackBackground();
      }
    }

    return _buildFallbackBackground();
  }

  /// Builds a beautiful gradient fallback background
  /// Used when video is unavailable or disabled
  Widget _buildFallbackBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blue[900]!,
            Colors.blue[700]!,
            Colors.blue[500]!,
          ],
        ),
      ),
    );
  }
}
