// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:video_player/video_player.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../services/api_service.dart';
//
// class VideoPlayerScreen extends StatefulWidget {
//   final String movieId;
//   final String title;
//
//   const VideoPlayerScreen({
//     Key? key,
//     required this.movieId,
//     required this.title,
//   }) : super(key: key);
//
//   @override
//   State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
// }
//
// class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
//   VideoPlayerController? _videoController;
//   bool _isLoading = true;
//   bool _hasError = false;
//   String? _errorMessage;
//   bool _showControls = true;
//   final ApiService _apiService = ApiService();
//
//   @override
//   void initState() {
//     super.initState();
//     _initializePlayer();
//     _hideControlsAfterDelay();
//   }
//
//   @override
//   void dispose() {
//     _videoController?.dispose();
//     SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//     super.dispose();
//   }
//
//   Future<void> _initializePlayer() async {
//     try {
//       // For demonstration, we'll use a sample video URL
//       // In a real implementation, you would get the stream URL from Vidsrc
//       const sampleVideoUrl = 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';
//
//       _videoController = VideoPlayerController.networkUrl(
//         Uri.parse(sampleVideoUrl),
//       );
//
//       await _videoController!.initialize();
//
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//         _videoController!.play();
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _hasError = true;
//           _errorMessage = e.toString();
//         });
//       }
//     }
//   }
//
//   void _hideControlsAfterDelay() {
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted && _showControls) {
//         setState(() {
//           _showControls = false;
//         });
//       }
//     });
//   }
//
//   void _toggleControls() {
//     setState(() {
//       _showControls = !_showControls;
//     });
//
//     if (_showControls) {
//       _hideControlsAfterDelay();
//     }
//   }
//
//   void _togglePlayPause() {
//     if (_videoController != null) {
//       if (_videoController!.value.isPlaying) {
//         _videoController!.pause();
//       } else {
//         _videoController!.play();
//       }
//       setState(() {});
//     }
//   }
//
//   void _toggleFullscreen() {
//     if (MediaQuery.of(context).orientation == Orientation.portrait) {
//       SystemChrome.setPreferredOrientations([
//         DeviceOrientation.landscapeLeft,
//         DeviceOrientation.landscapeRight,
//       ]);
//     } else {
//       SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//     }
//   }
//
//   Future<void> _openInBrowser() async {
//     final streamUrl = await _apiService.getStreamUrl(widget.movieId);
//     final uri = Uri.parse(streamUrl);
//
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Could not open video in browser'),
//           ),
//         );
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: _showControls
//           ? AppBar(
//         title: Text(
//           widget.title,
//           style: const TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Colors.black54,
//         iconTheme: const IconThemeData(color: Colors.white),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.open_in_browser),
//             onPressed: _openInBrowser,
//             tooltip: 'Open in Browser',
//           ),
//         ],
//       )
//           : null,
//       body: _buildBody(),
//     );
//   }
//
//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(color: Colors.white),
//             SizedBox(height: 16),
//             Text(
//               'Loading video...',
//               style: TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_hasError) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(
//               Icons.error_outline,
//               color: Colors.white,
//               size: 64,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Failed to load video',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 18,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Unknown error',
//               style: const TextStyle(
//                 color: Colors.white70,
//                 fontSize: 14,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 24),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 ElevatedButton(
//                   onPressed: () {
//                     setState(() {
//                       _isLoading = true;
//                       _hasError = false;
//                     });
//                     _initializePlayer();
//                   },
//                   child: const Text('Retry'),
//                 ),
//                 const SizedBox(width: 16),
//                 ElevatedButton(
//                   onPressed: _openInBrowser,
//                   child: const Text('Open in Browser'),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_videoController == null || !_videoController!.value.isInitialized) {
//       return const Center(
//         child: CircularProgressIndicator(color: Colors.white),
//       );
//     }
//
//     return GestureDetector(
//       onTap: _toggleControls,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           // Video Player
//           Center(
//             child: AspectRatio(
//               aspectRatio: _videoController!.value.aspectRatio,
//               child: VideoPlayer(_videoController!),
//             ),
//           ),
//
//           // Controls Overlay
//           if (_showControls) _buildControlsOverlay(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildControlsOverlay() {
//     return Container(
//       color: Colors.black26,
//       child: Stack(
//         children: [
//           // Center Play/Pause Button
//           Center(
//             child: GestureDetector(
//               onTap: _togglePlayPause,
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   borderRadius: BorderRadius.circular(50),
//                 ),
//                 child: Icon(
//                   _videoController!.value.isPlaying
//                       ? Icons.pause
//                       : Icons.play_arrow,
//                   color: Colors.white,
//                   size: 32,
//                 ),
//               ),
//             ),
//           ),
//
//           // Bottom Controls
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.transparent,
//                     Colors.black.withOpacity(0.7),
//                   ],
//                 ),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Progress Bar
//                   VideoProgressIndicator(
//                     _videoController!,
//                     allowScrubbing: true,
//                     colors: const VideoProgressColors(
//                       playedColor: Colors.red,
//                       bufferedColor: Colors.grey,
//                       backgroundColor: Colors.white24,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//
//                   // Time and Fullscreen
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         _formatDuration(_videoController!.value.position),
//                         style: const TextStyle(color: Colors.white),
//                       ),
//                       Text(
//                         _formatDuration(_videoController!.value.duration),
//                         style: const TextStyle(color: Colors.white),
//                       ),
//                       IconButton(
//                         onPressed: _toggleFullscreen,
//                         icon: const Icon(
//                           Icons.fullscreen,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatDuration(Duration duration) {
//     String twoDigits(int n) => n.toString().padLeft(2, '0');
//     String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
//     String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
//
//     if (duration.inHours > 0) {
//       return '${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds';
//     } else {
//       return '$twoDigitMinutes:$twoDigitSeconds';
//     }
//   }
// }

/*import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String movieId;
  final String title;

  const VideoPlayerScreen({
    Key? key,
    required this.movieId,
    required this.title,
  }) : super(key: key);

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    final videoUrl = "https://vidsrc.to/embed/movie/${widget.movieId}";

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _webViewController?.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri(videoUrl),
              headers: {
                "Referer": "https://vidsrc.to/",
                "User-Agent":
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    "(KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
              },
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
              useHybridComposition: true, // better video rendering on Android
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
            onLoadStart: (controller, url) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            },
            onLoadStop: (controller, url) {
              setState(() => _isLoading = false);
            },
            onLoadError: (controller, url, code, message) {
              setState(() {
                _isLoading = false;
                _hasError = true;
              });
            },
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
          if (_hasError)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Failed to load video.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _webViewController?.reload(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String movieId;
  final String title;

  const VideoPlayerScreen({
    Key? key,
    required this.movieId,
    required this.title,
  }) : super(key: key);

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _openVideoInBrowser();
  }

  Future<void> _openVideoInBrowser() async {
    try {
      final streamUrl = await _apiService.getStreamUrl(widget.movieId);
      final uri = Uri.parse(streamUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      } else {
        setState(() {
          _errorMessage = 'Could not launch video URL.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to get video URL: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _closeScreen() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _isLoading
            ? const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Fetching video URL...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _closeScreen,
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
