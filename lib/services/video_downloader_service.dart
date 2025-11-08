import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';

class VideoDownloaderService {
  static const String apiUrl = 'https://shatars.com/download.php';

  // Fetch video data from multiple platforms (Instagram, X/Twitter, TikTok, Facebook, etc.)
  static Future<Map<String, dynamic>> fetchInstagramVideo(String url) async {
    try {
      print('Fetching video data for URL: $url');

      // Validate URL format
      final trimmedUrl = url.trim();
      if (trimmedUrl.isEmpty) {
        return {'success': false, 'error': 'URL cannot be empty'};
      }

      final uri = Uri.tryParse(trimmedUrl);
      if (uri == null || !uri.hasScheme) {
        return {'success': false, 'error': 'Invalid URL format'};
      }

      // Create POST request with JSON body
      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode({'url': trimmedUrl}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException('Request timeout');
            },
          );

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final jsonResponse = json.decode(response.body);

          if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
            final videoData = jsonResponse['data'];

            // Map API response fields to app format
            return {
              'success': true,
              'thumbnail': videoData['thumbnail'] ?? '',
              'videoUrl': videoData['video_url'] ?? '',
              'caption': videoData['caption'] ?? '',
              'username': videoData['username'] ?? '',
              'likeCount': videoData['like_count'],
              'commentCount': videoData['comment_count'],
              'timestamp': videoData['timestamp'] ?? '',
              'mediaId': videoData['media_id'] ?? videoData['shortcode'] ?? '',
              'shortcode': videoData['shortcode'] ?? '',
              'dimensions': videoData['dimensions'],
              'message':
                  jsonResponse['message'] ?? 'Video data fetched successfully',
            };
          } else {
            return {
              'success': false,
              'error':
                  jsonResponse['message']?.toString() ??
                  jsonResponse['error']?.toString() ??
                  'Failed to fetch video data',
            };
          }
        } catch (e) {
          print('JSON parse error: $e');
          print('Response body: ${response.body}');
          return {'success': false, 'error': 'Invalid response from server'};
        }
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'error': 'Request timeout. Please check your connection and try again.',
      };
    } catch (e) {
      print('Error fetching video: $e');
      return {'success': false, 'error': 'Error: ${e.toString()}'};
    }
  }

  // Download video from URL and save to gallery
  static Future<Map<String, dynamic>> downloadAndSaveVideo(
    String videoUrl,
    String fileName,
  ) async {
    try {
      // Request storage permission
      if (Platform.isAndroid) {
        final status = await Permission.storage.status;
        if (status.isDenied) {
          await Permission.storage.request();
        }

        // Also request video permission for Android 13+
        final videoStatus = await Permission.videos.status;
        if (videoStatus.isDenied) {
          await Permission.videos.request();
        }
      }

      print('Downloading video from: $videoUrl');

      // Download file
      final response = await http.get(Uri.parse(videoUrl));

      if (response.statusCode == 200) {
        // Generate file name
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final saveFileName = '$fileName$timestamp.mp4';

        // Get save directory
        Directory? saveDir;

        if (Platform.isAndroid) {
          // Android: Save to Download folder
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            // Try /storage/emulated/0/Download first
            final downloadPaths = [
              path.join('/storage/emulated/0', 'VidDownload'),
              path.join(externalDir.parent.parent.path, 'VidDownload'),
              path.join(externalDir.path, 'VidDownload'),
            ];

            Directory? downloadDir;
            for (final downloadPath in downloadPaths) {
              final dir = Directory(downloadPath);
              if (await dir.exists()) {
                downloadDir = dir;
                break;
              }
            }

            // If Download folder doesn't exist, create it
            if (downloadDir == null) {
              downloadDir = Directory(downloadPaths[0]);
              if (!await downloadDir.exists()) {
                await downloadDir.create(recursive: true);
              }
            }

            saveDir = downloadDir;
          }
        } else if (Platform.isIOS) {
          // iOS: Save to app documents
          saveDir = await getApplicationDocumentsDirectory();
        }

        if (saveDir == null) {
          return {'success': false, 'error': 'Unable to get save directory'};
        }

        // Save file
        final filePath = path.join(saveDir.path, saveFileName);
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        print('Video saved to: $filePath');

        return {
          'success': true,
          'filePath': filePath,
          'fileName': saveFileName,
        };
      } else {
        return {
          'success': false,
          'error': 'Download failed: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('Download error: $e');
      return {'success': false, 'error': 'Download error: $e'};
    }
  }
}
