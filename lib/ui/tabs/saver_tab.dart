import 'package:flutter/material.dart';
import '../../services/ad_manager.dart';
import '../../services/video_downloader_service.dart';
import '../../services/localization_service.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../screens/settings_screen.dart';

class SaverTab extends StatefulWidget {
  const SaverTab({super.key});

  @override
  State<SaverTab> createState() => SaverTabState();
}

class SaverTabState extends State<SaverTab> {
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  bool _isDownloading = false;
  Map<String, dynamic>? _videoData;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _urlController.addListener(() {
      setState(() {
        _hasText = _urlController.text.isNotEmpty;
      });
    });
  }

  // Method to reset/clear all data when tab is revisited
  void reset() {
    if (mounted) {
      setState(() {
        _urlController.clear();
        _videoData = null;
        _isLoading = false;
        _isDownloading = false;
        _hasText = false;
      });
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocalizationService.translate('video_saver'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            tooltip: LocalizationService.translate('settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).brightness == Brightness.dark
                        ? Colors.deepOrangeAccent.shade700.withOpacity(0.3)
                        : Colors.deepOrangeAccent.shade100,
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.deepOrangeAccent.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.download,
                        size: 60,
                        color: Colors.deepOrangeAccent,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      LocalizationService.translate('video_saver'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrangeAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      LocalizationService.translate('download_insta_reels'),
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.deepOrangeAccent.shade700
                            : Colors.deepOrangeAccent.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      LocalizationService.translate('paste_video_url'),
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    // URL Input
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(
                              Theme.of(context).brightness == Brightness.dark
                                  ? 0.3
                                  : 0.2,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _urlController,
                        decoration: InputDecoration(
                          hintText: LocalizationService.translate(
                            'enter_video_url',
                          ),
                          hintStyle: TextStyle(
                            color:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                          prefixIcon: const Icon(
                            Icons.link,
                            color: Colors.deepOrangeAccent,
                          ),
                          suffixIcon: _hasText
                              ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              _urlController.clear();
                              setState(() {
                                _videoData =
                                null; // Clear video data when clearing URL
                              });
                            },
                          )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                        ),
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black,
                        ),
                        keyboardType: TextInputType.url,
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Download Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _fetchVideo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                          : Text(
                        LocalizationService.translate('fetch_video'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Video Result (Thumbnail + GET Button)
                    if (_videoData != null) ...[
                      const SizedBox(height: 30),
                      _buildVideoResult(),
                    ],
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),

          const WorkingNativeAdWidget(),
        ],
      ),
    );
  }

  Future<void> _fetchVideo() async {
    if (_urlController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            LocalizationService.translate('please_enter_video_url'),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _videoData = null;
    });

    try {
      final result = await VideoDownloaderService.fetchInstagramVideo(
        _urlController.text.trim(),
      );

      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      if (result['success'] == true) {
        AdManager().showInterstitialAd();
        // Ensure videoUrl exists for download
        if (result['videoUrl'] == null ||
            result['videoUrl'].toString().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                LocalizationService.translate('video_url_not_found'),
              ),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        setState(() {
          _videoData = result;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(LocalizationService.translate('video_data_fetched')),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ??
                  LocalizationService.translate('failed_to_fetch_video'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildVideoResult() {
    final thumbnail = _videoData!['thumbnail'] as String?;
    final videoUrl = _videoData!['videoUrl'] as String?;
    final username = _videoData!['username'] as String?;
    final likeCount = _videoData!['likeCount'];
    final commentCount = _videoData!['commentCount'];
    final caption = _videoData!['caption'] as String?;
    final dimensions = _videoData!['dimensions'] as Map<String, dynamic>?;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thumbnail - Always show if available
            if (thumbnail != null && thumbnail.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  thumbnail,
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 300,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                          color: Colors.deepOrangeAccent,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 300,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200,
                      child: Icon(
                        Icons.error_outline,
                        size: 50,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade400
                            : Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            // Video Info
            if (username != null && username.isNotEmpty)
              Text(
                '@$username',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (caption != null && caption.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                caption,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade300
                      : Colors.grey.shade700,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (likeCount != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.red, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    _formatNumber(likeCount),
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade300
                          : Colors.grey.shade700,
                    ),
                  ),
                  if (commentCount != null) ...[
                    const SizedBox(width: 16),
                    const Icon(Icons.comment, color: Colors.blue, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      _formatNumber(commentCount),
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (dimensions != null &&
                dimensions['width'] != null &&
                dimensions['height'] != null) ...[
              const SizedBox(height: 4),
              Text(
                '${dimensions['width']} x ${dimensions['height']}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            // GET Button - Only enable if videoUrl exists
            ElevatedButton(
              onPressed:
              (_isDownloading || videoUrl == null || videoUrl.isEmpty)
                  ? null
                  : _downloadVideo,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                disabledBackgroundColor: Colors.grey,
              ),
              child: _isDownloading
                  ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    LocalizationService.translate('downloading'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.download, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    LocalizationService.translate('get'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadVideo() async {
    AdManager().showInterstitialAd();
    final videoUrl = _videoData!['videoUrl'] as String?;
    final shortcode = _videoData!['shortcode'] as String?;
    final mediaId = _videoData!['mediaId'] as String?;

    if (videoUrl == null || videoUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LocalizationService.translate('video_url_not_found')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isDownloading = true;
    });

    try {
      // Generate appropriate file name based on platform
      String fileName;
      final url = _urlController.text.trim().toLowerCase();

      if (url.contains('tiktok.com') || url.contains('tiktok')) {
        fileName = mediaId != null ? 'tiktok_${mediaId}_' : 'tiktok_video_';
      } else if (url.contains('facebook.com') || url.contains('fb.com')) {
        fileName = shortcode != null
            ? 'facebook_${shortcode}_'
            : 'facebook_video_';
      } else if (url.contains('twitter.com') || url.contains('x.com')) {
        fileName = shortcode != null
            ? 'twitter_${shortcode}_'
            : 'twitter_video_';
      } else if (url.contains('instagram.com') || url.contains('instagr.am')) {
        fileName = shortcode != null
            ? 'instagram_${shortcode}_'
            : 'instagram_video_';
      } else {
        fileName = 'video_';
      }

      final result = await VideoDownloaderService.downloadAndSaveVideo(
        videoUrl,
        fileName,
      );

      setState(() {
        _isDownloading = false;
      });

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${LocalizationService.translate('video_saved')}\n${result['fileName']}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: LocalizationService.translate('ok'),
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ??
                  LocalizationService.translate('download_failed'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${LocalizationService.translate('download_failed')}: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatNumber(dynamic number) {
    if (number == null) return '0';
    final n = number is int ? number : int.tryParse(number.toString()) ?? 0;
    if (n >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    } else if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}K';
    }
    return n.toString();
  }
}
