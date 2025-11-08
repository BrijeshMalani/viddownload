import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/ad_manager.dart';
import '../../services/media_scanner.dart';
import '../../services/localization_service.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../screens/settings_screen.dart';
import 'audio_player_screen.dart';

class Mp3Tab extends StatefulWidget {
  const Mp3Tab({super.key});

  @override
  State<Mp3Tab> createState() => _Mp3TabState();
}

class _Mp3TabState extends State<Mp3Tab> {
  List<File> _audioFiles = [];
  bool _isLoading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _loadAudioFiles();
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
                    ? 'To access and display audio files from your device, this app needs storage permission. This allows the app to scan and list all audio files on your device.'
                    : 'To access and display audio files from your device, this app needs access to your media library.',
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

  Future<void> _loadAudioFiles() async {
    setState(() {
      _isLoading = true;
      _audioFiles = [];
    });

    try {
      // Check current permission status first
      bool hasPermission = false;
      if (Platform.isAndroid) {
        final audioStatus = await Permission.audio.status;
        final videosStatus = await Permission.videos.status;
        final storageStatus = await Permission.storage.status;
        final photosStatus = await Permission.photos.status;
        final manageStorageStatus =
            await Permission.manageExternalStorage.status;

        hasPermission =
            audioStatus.isGranted ||
            videosStatus.isGranted ||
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
        final audioStatus = await Permission.audio.status;
        final videosStatus = await Permission.videos.status;
        final storageStatus = await Permission.storage.status;
        final photosStatus = await Permission.photos.status;
        final manageStorageStatus =
            await Permission.manageExternalStorage.status;

        hasPermission =
            audioStatus.isGranted ||
            videosStatus.isGranted ||
            storageStatus.isGranted ||
            photosStatus.isGranted ||
            manageStorageStatus.isGranted;
      }

      setState(() {
        _hasPermission = hasPermission;
      });

      if (hasPermission) {
        // Scan audio files with longer timeout for comprehensive scan
        final audioFiles = await MediaScanner.scanAudioFiles().timeout(
          const Duration(minutes: 5),
          onTimeout: () {
            print('Audio scan timed out');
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
          _audioFiles = audioFiles;
          _isLoading = false;
        });

        print('Loaded ${_audioFiles.length} audio files');

        // Show success message if files found
        if (mounted && _audioFiles.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Found ${_audioFiles.length} audio file(s)'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (mounted && _audioFiles.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(LocalizationService.translate('no_audios_found')),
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
                'Permission denied. Please grant storage permission to view audio files.',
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
      print('Error loading audio files: $e');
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

  Future<void> _pickAudioFile() async {
    try {
      // Pick audio file - Use FileType.custom for audio extensions
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: Platform.isIOS ? FileType.custom : FileType.custom,
        allowMultiple: true, // Allow selecting multiple files
        withData: false,
        withReadStream: false,
        allowedExtensions: [
          'mp3',
          'm4a',
          'wav',
          'aac',
          'flac',
          'ogg',
          'wma',
          'amr',
          'm4p',
        ],
      );

      if (result != null && result.files.isNotEmpty) {
        List<File> newFiles = [];

        for (final pickedFile in result.files) {
          String? filePath;

          if (pickedFile.path != null) {
            filePath = pickedFile.path;
          } else if (pickedFile.bytes != null) {
            // iOS: File loaded as bytes, save to temp directory
            try {
              final tempDir = await getTemporaryDirectory();
              final tempPath = '${tempDir.path}/${pickedFile.name}';
              final tempFile = File(tempPath);
              await tempFile.writeAsBytes(pickedFile.bytes!);
              filePath = tempPath;
              print('Saved iOS audio file to temp: $filePath');
            } catch (e) {
              print('Error saving iOS audio file to temp: $e');
              continue;
            }
          }

          if (filePath != null) {
            final file = File(filePath);
            if (await file.exists()) {
              // Check if file is already in the list
              final isDuplicate = _audioFiles.any((f) => f.path == filePath);
              if (!isDuplicate) {
                newFiles.add(file);
              }
            }
          }
        }

        if (newFiles.isNotEmpty) {
          setState(() {
            _audioFiles.addAll(newFiles);
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Added ${newFiles.length} audio file(s)'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Error picking audio file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting file: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _shareAudioFile(File audioFile) async {
    try {
      // Verify file exists and is accessible
      if (!await audioFile.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File not found: ${audioFile.path}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Determine MIME type based on file extension
      String mimeType = 'audio/mpeg'; // default
      final extension = audioFile.path.split('.').last.toLowerCase();
      switch (extension) {
        case 'mp3':
          mimeType = 'audio/mpeg';
          break;
        case 'm4a':
          mimeType = 'audio/mp4';
          break;
        case 'wav':
          mimeType = 'audio/wav';
          break;
        case 'aac':
          mimeType = 'audio/aac';
          break;
        case 'flac':
          mimeType = 'audio/flac';
          break;
        case 'ogg':
          mimeType = 'audio/ogg';
          break;
        case 'wma':
          mimeType = 'audio/x-ms-wma';
          break;
        default:
          mimeType = 'audio/*';
      }

      // Create XFile with proper MIME type for iOS
      final xFile = XFile(
        audioFile.path,
        mimeType: mimeType,
        name: audioFile.path.split('/').last,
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
        text: audioFile.path.split('/').last,
        subject: 'Audio File',
        sharePositionOrigin: sharePositionOrigin,
      );
    } catch (e) {
      print('Error sharing audio file: $e');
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
          LocalizationService.translate('audios'),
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
            icon: const Icon(Icons.add),
            onPressed: _pickAudioFile,
            tooltip: 'Add Audio Files',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAudioFiles,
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
                          LocalizationService.translate('scanning_audios'),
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
                                  final audioStatus =
                                      await Permission.audio.status;
                                  final storageStatus =
                                      await Permission.storage.status;
                                  if (audioStatus.isPermanentlyDenied ||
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
                                  _loadAudioFiles();
                                }
                              } else {
                                // Permission granted, load audio files
                                _loadAudioFiles();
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
                : _audioFiles.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.music_off,
                            size: 80,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            LocalizationService.translate('no_audios'),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            LocalizationService.translate(
                              'audio_files_will_appear',
                            ),
                            style: TextStyle(color: Colors.grey.shade600),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton.icon(
                            onPressed: _pickAudioFile,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Audio Files'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrangeAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30,
                                vertical: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadAudioFiles,
                    color: Colors.deepOrangeAccent,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _audioFiles.length,
                      itemBuilder: (context, index) {
                        final audioFile = _audioFiles[index];
                        final fileName = _getFileName(audioFile.path);
                        final fileSize = _formatFileSize(
                          audioFile.lengthSync(),
                        );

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
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.deepOrangeAccent.shade200,
                                    Colors.purple.shade400,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.music_note,
                                color: Colors.white,
                                size: 30,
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
                                  onPressed: () => _shareAudioFile(audioFile),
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
                                      AudioPlayerScreen(audioFile: audioFile),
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
