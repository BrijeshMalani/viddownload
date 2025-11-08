import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/ad_manager.dart';
import '../../services/media_scanner.dart';
import '../../services/localization_service.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../screens/settings_screen.dart';
import 'video_player_screen.dart';

class VideoTab extends StatefulWidget {
  const VideoTab({super.key});

  @override
  State<VideoTab> createState() => _VideoTabState();
}

class _VideoTabState extends State<VideoTab> {
  List<File> _videos = [];
  bool _isLoading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<bool?> _showPermissionDialog() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.perm_device_information,
                color: Colors.deepOrangeAccent,
              ),
              const SizedBox(width: 10),
              Text(
                LocalizationService.translate('permission_required'),
                style: const TextStyle(fontSize: 20),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Platform.isAndroid
                    ? 'To access and display video files from your device, this app needs storage permission. This allows the app to scan and list all video files on your device.'
                    : 'To access and display video files from your device, this app needs access to your media library.',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.deepOrangeAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your files are safe and remain on your device.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.deepOrangeAccent.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                LocalizationService.translate('cancel'),
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(LocalizationService.translate('allow')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isLoading = true;
      _videos = [];
    });

    try {
      // Check current permission status first
      bool hasPermission = false;
      if (Platform.isAndroid) {
        final videosStatus = await Permission.videos.status;
        final audioStatus = await Permission.audio.status;
        final storageStatus = await Permission.storage.status;
        final photosStatus = await Permission.photos.status;
        final manageStorageStatus =
            await Permission.manageExternalStorage.status;

        hasPermission =
            videosStatus.isGranted ||
            audioStatus.isGranted ||
            storageStatus.isGranted ||
            photosStatus.isGranted ||
            manageStorageStatus.isGranted;
      } else {
        // iOS - permissions are handled automatically
        hasPermission = true;
      }

      // If permission not granted, show dialog first
      if (!hasPermission) {
        final shouldRequest = await _showPermissionDialog();
        if (shouldRequest != true) {
          setState(() {
            _isLoading = false;
            _hasPermission = false;
          });
          return;
        }
      }

      // Request permission (will handle already granted case)
      hasPermission = await MediaScanner.requestStoragePermission(
        showDialog: false,
      );

      // Re-check permission status after request
      if (!hasPermission && Platform.isAndroid) {
        final videosStatus = await Permission.videos.status;
        final audioStatus = await Permission.audio.status;
        final storageStatus = await Permission.storage.status;
        final photosStatus = await Permission.photos.status;
        final manageStorageStatus =
            await Permission.manageExternalStorage.status;

        hasPermission =
            videosStatus.isGranted ||
            audioStatus.isGranted ||
            storageStatus.isGranted ||
            photosStatus.isGranted ||
            manageStorageStatus.isGranted;
      }

      setState(() {
        _hasPermission = hasPermission;
      });

      if (hasPermission) {
        // Show progress - scan in background
        // Scan videos with longer timeout for comprehensive scan
        final videos = await MediaScanner.scanVideos().timeout(
          const Duration(minutes: 5),
          onTimeout: () {
            print('Video scan timed out');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    LocalizationService.translate('scan_timed_out'),
                  ),
                  backgroundColor: Colors.orange,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
            return <File>[];
          },
        );

        setState(() {
          _videos = videos;
          _isLoading = false;
        });

        print('Loaded ${_videos.length} videos');

        // Show success message if files found
        if (mounted && _videos.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Found ${_videos.length} video(s)'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (mounted && _videos.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(LocalizationService.translate('no_videos_found')),
              backgroundColor: Colors.blue,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        setState(() {
          _isLoading = false;
        });

        // Show error message if permission not granted
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Permission denied. Please grant storage permission to view videos.',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Settings',
                textColor: Colors.white,
                onPressed: () async {
                  await openAppSettings();
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading videos: $e');
      setState(() {
        _isLoading = false;
        _hasPermission = false;
      });
    }
  }

  String _getFileName(String path) {
    return path.split('/').last;
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _shareVideoFile(File videoFile) async {
    try {
      // Verify file exists and is accessible
      if (!await videoFile.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File not found: ${videoFile.path}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Determine MIME type based on file extension
      String mimeType = 'video/mp4'; // default
      final extension = videoFile.path.split('.').last.toLowerCase();
      switch (extension) {
        case 'mp4':
          mimeType = 'video/mp4';
          break;
        case 'mov':
          mimeType = 'video/quicktime';
          break;
        case 'avi':
          mimeType = 'video/x-msvideo';
          break;
        case 'mkv':
          mimeType = 'video/x-matroska';
          break;
        case 'wmv':
          mimeType = 'video/x-ms-wmv';
          break;
        case 'flv':
          mimeType = 'video/x-flv';
          break;
        case 'webm':
          mimeType = 'video/webm';
          break;
        case '3gp':
          mimeType = 'video/3gpp';
          break;
        case 'm4v':
          mimeType = 'video/x-m4v';
          break;
        default:
          mimeType = 'video/*';
      }

      // Create XFile with proper MIME type for iOS
      final xFile = XFile(
        videoFile.path,
        mimeType: mimeType,
        name: videoFile.path.split('/').last,
      );

      // Share with text for better iOS compatibility
      // For iOS/iPad, we need sharePositionOrigin for the popover
      final screenSize = MediaQuery.of(context).size;
      final sharePositionOrigin = Rect.fromLTWH(
        screenSize.width / 2 - 100,
        screenSize.height / 2 - 100,
        200,
        200,
      );

      await Share.shareXFiles(
        [xFile],
        text: videoFile.path.split('/').last,
        subject: 'Video File',
        sharePositionOrigin: sharePositionOrigin,
      );
    } catch (e) {
      print('Error sharing video file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing file: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocalizationService.translate('videos'),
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
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVideos,
            tooltip: LocalizationService.translate('refresh'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          color: Colors.deepOrangeAccent,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          LocalizationService.translate('scanning_videos'),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          LocalizationService.translate('please_wait'),
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : !_hasPermission
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline,
                            size: 80,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            LocalizationService.translate(
                              'storage_permission_required',
                            ),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            LocalizationService.translate(
                              'please_grant_permission',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () async {
                              // Show permission dialog first
                              final shouldRequest =
                                  await _showPermissionDialog();
                              if (shouldRequest != true) {
                                return;
                              }

                              // Request permission
                              final hasPermission =
                                  await MediaScanner.requestStoragePermission();
                              if (!hasPermission) {
                                // Check if permanently denied
                                bool shouldOpenSettings = false;
                                if (Platform.isAndroid) {
                                  final videosStatus =
                                      await Permission.videos.status;
                                  final storageStatus =
                                      await Permission.storage.status;
                                  if (videosStatus.isPermanentlyDenied ||
                                      storageStatus.isPermanentlyDenied) {
                                    shouldOpenSettings = true;
                                  }
                                }

                                if (shouldOpenSettings && mounted) {
                                  // Show dialog to open settings
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(
                                        LocalizationService.translate(
                                          'permission_required',
                                        ),
                                      ),
                                      content: Text(
                                        LocalizationService.translate(
                                          'please_grant_permission',
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: Text(
                                            LocalizationService.translate(
                                              'cancel',
                                            ),
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            Navigator.pop(context);
                                            await openAppSettings();
                                          },
                                          child: Text(
                                            LocalizationService.translate(
                                              'open_settings',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                } else {
                                  // Try again
                                  _loadVideos();
                                }
                              } else {
                                // Permission granted, load videos
                                _loadVideos();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrangeAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30,
                                vertical: 15,
                              ),
                            ),
                            child: Text(
                              LocalizationService.translate('grant_permission'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : _videos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.video_library_outlined,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          LocalizationService.translate('no_videos'),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          LocalizationService.translate('videos_will_appear'),
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadVideos,
                    color: Colors.deepOrangeAccent,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _videos.length,
                      itemBuilder: (context, index) {
                        final video = _videos[index];
                        final fileName = _getFileName(video.path);
                        final fileSize = _formatFileSize(video.lengthSync());

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.deepOrangeAccent.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.play_circle_filled,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                            title: Text(
                              fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.insert_drive_file,
                                      size: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      fileSize,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.share,
                                    color: Colors.deepOrangeAccent,
                                    size: 22,
                                  ),
                                  onPressed: () => _shareVideoFile(video),
                                  tooltip: 'Share',
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.deepOrangeAccent,
                                ),
                              ],
                            ),
                            onTap: () {
                              AdManager().showInterstitialAd();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VideoPlayerScreen(videoFile: video),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ),

          const WorkingNativeAdWidget(),
        ],
      ),
    );
  }
}
