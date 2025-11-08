import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';

class MediaScanner {
  static Future<bool> requestStoragePermission({bool showDialog = true}) async {
    if (Platform.isAndroid) {
      // Android 13+ uses different permissions
      if (await _isAndroid13OrAbove()) {
        print('Android 13+ detected - requesting granular permissions');

        // Request video permission
        PermissionStatus videosStatus = await Permission.videos.status;
        print('Videos permission status: $videosStatus');
        if (videosStatus.isDenied || videosStatus.isLimited) {
          videosStatus = await Permission.videos.request();
          print('Videos permission requested: $videosStatus');
          // Wait a bit for permission to be processed
          await Future.delayed(const Duration(milliseconds: 300));
          // Re-check status
          videosStatus = await Permission.videos.status;
          print('Videos permission status after request: $videosStatus');
        }

        // Request audio permission
        PermissionStatus audioStatus = await Permission.audio.status;
        print('Audio permission status: $audioStatus');
        if (audioStatus.isDenied || audioStatus.isLimited) {
          audioStatus = await Permission.audio.request();
          print('Audio permission requested: $audioStatus');
          // Wait a bit for permission to be processed
          await Future.delayed(const Duration(milliseconds: 300));
          // Re-check status
          audioStatus = await Permission.audio.status;
          print('Audio permission status after request: $audioStatus');
        }

        // Also try photos permission for media access
        PermissionStatus photosStatus = await Permission.photos.status;
        print('Photos permission status: $photosStatus');
        if (photosStatus.isDenied || photosStatus.isLimited) {
          photosStatus = await Permission.photos.request();
          print('Photos permission requested: $photosStatus');
          // Wait a bit for permission to be processed
          await Future.delayed(const Duration(milliseconds: 300));
          // Re-check status
          photosStatus = await Permission.photos.status;
          print('Photos permission status after request: $photosStatus');
        }

        // If permanently denied, open settings
        if (videosStatus.isPermanentlyDenied ||
            audioStatus.isPermanentlyDenied) {
          if (showDialog) {
            print('Permission permanently denied, should open settings');
          }
          return false;
        }

        final videosGranted = videosStatus.isGranted;
        final audioGranted = audioStatus.isGranted;
        final photosGranted = photosStatus.isGranted;

        print(
          'Permission results - Videos: $videosGranted, Audio: $audioGranted, Photos: $photosGranted',
        );

        // Return true if any permission is granted
        if (videosGranted || audioGranted || photosGranted) {
          return true;
        }

        // If all are denied but not permanently, try manage external storage as fallback
        if (await _isAndroid11OrAbove()) {
          final manageStorageStatus =
              await Permission.manageExternalStorage.status;
          if (manageStorageStatus.isDenied) {
            await Permission.manageExternalStorage.request();
            // Wait a bit for permission to be processed
            await Future.delayed(const Duration(milliseconds: 300));
          }
          final manageStorageGranted =
              await Permission.manageExternalStorage.isGranted;

          if (manageStorageGranted) {
            print('Manage external storage granted');
            return true;
          }
        }

        // Also accept limited permissions for Android 13+
        if (videosStatus.isLimited ||
            audioStatus.isLimited ||
            photosStatus.isLimited) {
          print('Limited permission granted - allowing access');
          return true;
        }

        return false;
      } else {
        // Android 12 and below - use storage permission
        print('Android 12 or below - requesting storage permission');
        PermissionStatus storageStatus = await Permission.storage.status;
        print('Storage permission status: $storageStatus');

        if (storageStatus.isDenied) {
          storageStatus = await Permission.storage.request();
          print('Storage permission requested: $storageStatus');
          // Wait a bit for permission to be processed
          await Future.delayed(const Duration(milliseconds: 300));
          // Re-check status
          storageStatus = await Permission.storage.status;
          print('Storage permission status after request: $storageStatus');
        }

        // For Android 11+ (API 30+), also try manage external storage
        if (await _isAndroid11OrAbove()) {
          final manageStorageStatus =
              await Permission.manageExternalStorage.status;
          if (manageStorageStatus.isDenied) {
            await Permission.manageExternalStorage.request();
            // Wait a bit for permission to be processed
            await Future.delayed(const Duration(milliseconds: 300));
            // Re-check status
            final recheckStatus = await Permission.manageExternalStorage.status;
            if (recheckStatus.isGranted) {
              print('Manage external storage granted');
              return true;
            }
          }
          final manageStorageGranted =
              await Permission.manageExternalStorage.isGranted;

          if (manageStorageGranted) {
            print('Manage external storage granted');
            return true;
          }
        }

        if (storageStatus.isPermanentlyDenied) {
          if (showDialog) {
            print('Permission permanently denied, should open settings');
          }
          return false;
        }

        final granted = storageStatus.isGranted;
        print('Storage permission granted: $granted');
        return granted;
      }
    }
    return true; // iOS permissions handled by Info.plist
  }

  static Future<bool> _isAndroid11OrAbove() async {
    if (!Platform.isAndroid) return false;
    try {
      // Check if manageExternalStorage permission is available (Android 11+)
      await Permission.manageExternalStorage.status;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Note: Use openAppSettings() from permission_handler directly in UI

  static Future<bool> _isAndroid13OrAbove() async {
    if (!Platform.isAndroid) return false;
    // For better compatibility, try both permission types
    // Android 13+ uses granular permissions
    try {
      await Permission.videos.status;
      return true; // Assume Android 13+ if videos permission is available
    } catch (e) {
      return false;
    }
  }

  static Future<List<File>> scanVideos() async {
    print('Starting video scan...');
    final hasPermission = await requestStoragePermission();
    print('Permission status: $hasPermission');

    if (!hasPermission) {
      print('No permission granted');
      return [];
    }

    List<File> videoFiles = [];
    final videoExtensions = [
      '.mp4',
      '.avi',
      '.mkv',
      '.mov',
      '.3gp',
      '.webm',
      '.flv',
      '.wmv',
      '.m4v',
    ];

    try {
      if (Platform.isAndroid) {
        final externalDir = await getExternalStorageDirectory();
        print('External dir: ${externalDir?.path}');

        if (externalDir != null) {
          final basePath = externalDir.parent.parent.path;
          print('Base path: $basePath');

          // Try multiple storage paths
          final List<String> possibleStoragePaths = [
            '/storage/emulated/0',
            basePath,
            '/sdcard',
            '/storage/sdcard0',
            externalDir.parent.parent.parent.path,
          ];

          // Detect actual storage path
          String? storagePath;
          for (final path in possibleStoragePaths) {
            try {
              final testDir = Directory(path);
              if (await testDir.exists()) {
                storagePath = path;
                print('Found storage path: $storagePath');
                break;
              }
            } catch (e) {
              continue;
            }
          }

          if (storagePath == null) {
            storagePath = '/storage/emulated/0'; // Fallback
            print('Using fallback storage path: $storagePath');
          }

          // List of common video directories - prioritize most common
          final List<String> videoDirectories = [
            // Most common locations first
            '$storagePath/DCIM/Camera',
            '$storagePath/DCIM',
            '$storagePath/Download',
            '$storagePath/Movies',
            '$basePath/DCIM/Camera',
            '$basePath/DCIM',
            '$basePath/Download',
            '$basePath/Movies',
            // Additional locations
            '$storagePath/Video',
            '$storagePath/Videos',
            '$basePath/Video',
            '$basePath/Videos',
            // WhatsApp videos
            '$storagePath/WhatsApp/Media/WhatsApp Video',
            '$storagePath/WhatsApp/Media/Sent',
            '$storagePath/WhatsApp/Media/.Statuses',
            // Telegram videos
            '$storagePath/Telegram/Telegram Video',
            // Instagram videos
            '$storagePath/Instagram',
            // Android/media - scan subdirectories
            '$storagePath/Android/media',
            // Additional common paths
            '$storagePath/Pictures',
            '$storagePath/ScreenRecorder',
            '$storagePath/Recordings',
            // Scan entire storage recursively (with limits)
            '$storagePath',
          ];

          print('Scanning ${videoDirectories.length} directories...');

          // Scan all directories with timeout
          for (final dirPath in videoDirectories) {
            try {
              final dir = Directory(dirPath);
              if (await dir.exists()) {
                print('Scanning: $dirPath');
                final files = await _scanDirectory(dir, videoExtensions)
                    .timeout(
                      const Duration(seconds: 30),
                      onTimeout: () {
                        print('Timeout scanning: $dirPath');
                        return <File>[];
                      },
                    );
                print('Found ${files.length} videos in $dirPath');
                videoFiles.addAll(files);
              }
            } catch (e) {
              print('Error accessing $dirPath: $e');
              // Continue with next directory
            }
          }

          print('Total videos found: ${videoFiles.length}');
        } else {
          print('External directory is null');
        }
      } else if (Platform.isIOS) {
        // iOS: Scan multiple locations
        try {
          // Documents directory
          final appDocDir = await getApplicationDocumentsDirectory();
          videoFiles.addAll(await _scanDirectory(appDocDir, videoExtensions));

          // Downloads folder (if accessible)
          final downloadsPath = appDocDir.path.replaceAll(
            '/Documents',
            '/Downloads',
          );
          final downloadsDir = Directory(downloadsPath);
          if (await downloadsDir.exists()) {
            videoFiles.addAll(
              await _scanDirectory(downloadsDir, videoExtensions),
            );
          }
        } catch (e) {
          print('iOS scanning error: $e');
        }
      }
    } catch (e) {
      print('Error scanning videos: $e');
    }

    // Remove duplicates
    final uniqueVideos = <String, File>{};
    for (final file in videoFiles) {
      uniqueVideos[file.path] = file;
    }

    return uniqueVideos.values.toList();
  }

  static Future<List<File>> scanAudioFiles() async {
    print('Starting audio scan...');
    final hasPermission = await requestStoragePermission();
    print('Permission status: $hasPermission');

    if (!hasPermission) {
      print('No permission granted');
      return [];
    }

    List<File> audioFiles = [];
    final audioExtensions = [
      '.mp3',
      '.m4a',
      '.wav',
      '.aac',
      '.flac',
      '.ogg',
      '.wma',
      '.amr',
      '.m4p',
    ];

    try {
      if (Platform.isAndroid) {
        final externalDir = await getExternalStorageDirectory();
        print('External dir: ${externalDir?.path}');

        if (externalDir != null) {
          final basePath = externalDir.parent.parent.path;
          print('Base path: $basePath');

          // Try multiple storage paths
          final List<String> possibleStoragePaths = [
            '/storage/emulated/0',
            basePath,
            '/sdcard',
            '/storage/sdcard0',
            externalDir.parent.parent.parent.path,
          ];

          // Detect actual storage path
          String? storagePath;
          for (final path in possibleStoragePaths) {
            try {
              final testDir = Directory(path);
              if (await testDir.exists()) {
                storagePath = path;
                print('Found storage path: $storagePath');
                break;
              }
            } catch (e) {
              continue;
            }
          }

          if (storagePath == null) {
            storagePath = '/storage/emulated/0'; // Fallback
            print('Using fallback storage path: $storagePath');
          }

          // List of common audio directories - prioritize most common
          final List<String> audioDirectories = [
            // Most common locations first
            '$storagePath/Music',
            '$storagePath/Audio',
            '$storagePath/Download',
            '$basePath/Music',
            '$basePath/Audio',
            '$basePath/Download',
            // Additional locations
            '$storagePath/Podcasts',
            '$storagePath/Audiobooks',
            '$basePath/Podcasts',
            '$basePath/Audiobooks',
            // WhatsApp audio
            '$storagePath/WhatsApp/Media/WhatsApp Audio',
            '$storagePath/WhatsApp/Media/Sent',
            '$storagePath/WhatsApp/Media/.Statuses',
            // Telegram audio
            '$storagePath/Telegram/Telegram Audio',
            // Other common locations
            '$storagePath/Android/media',
            '$storagePath/Ringtones',
            '$storagePath/Notifications',
            '$storagePath/Alarms',
            // Additional paths
            '$storagePath/Sounds',
            '$storagePath/Media',
            // Scan entire storage recursively (with limits)
            '$storagePath',
          ];

          print('Scanning ${audioDirectories.length} directories...');

          // Scan all directories with timeout
          for (final dirPath in audioDirectories) {
            try {
              final dir = Directory(dirPath);
              if (await dir.exists()) {
                print('Scanning: $dirPath');
                final files = await _scanDirectory(dir, audioExtensions)
                    .timeout(
                      const Duration(seconds: 30),
                      onTimeout: () {
                        print('Timeout scanning: $dirPath');
                        return <File>[];
                      },
                    );
                print('Found ${files.length} audio files in $dirPath');
                audioFiles.addAll(files);
              }
            } catch (e) {
              print('Error accessing $dirPath: $e');
              // Continue with next directory
            }
          }

          print('Total audio files found: ${audioFiles.length}');
        } else {
          print('External directory is null');
        }
      } else if (Platform.isIOS) {
        // iOS: Scan multiple locations
        try {
          // Documents directory
          final appDocDir = await getApplicationDocumentsDirectory();
          audioFiles.addAll(await _scanDirectory(appDocDir, audioExtensions));

          // Downloads folder (if accessible)
          final downloadsPath = appDocDir.path.replaceAll(
            '/Documents',
            '/Downloads',
          );
          final downloadsDir = Directory(downloadsPath);
          if (await downloadsDir.exists()) {
            audioFiles.addAll(
              await _scanDirectory(downloadsDir, audioExtensions),
            );
          }
        } catch (e) {
          print('iOS audio scanning error: $e');
        }
      }
    } catch (e) {
      print('Error scanning audio: $e');
    }

    // Remove duplicates
    final uniqueAudios = <String, File>{};
    for (final file in audioFiles) {
      uniqueAudios[file.path] = file;
    }

    return uniqueAudios.values.toList();
  }

  static Future<List<File>> _scanDirectory(
    Directory directory,
    List<String> extensions,
  ) async {
    List<File> files = [];
    final counter = _ScanCounter();
    const int maxFilesToCheck = 50000; // Increased limit for comprehensive scan
    const int maxDepth = 10; // Limit recursion depth

    try {
      // Check if directory exists and is accessible
      if (!await directory.exists()) {
        return files;
      }

      await _scanDirectoryRecursive(
        directory,
        extensions,
        files,
        counter,
        maxFilesToCheck,
        0,
        maxDepth,
      );

      print(
        'Scanned directory ${directory.path}, found ${files.length} matching files',
      );
    } catch (e) {
      print('Error scanning directory ${directory.path}: $e');
    }

    return files;
  }

  static Future<void> _scanDirectoryRecursive(
    Directory directory,
    List<String> extensions,
    List<File> files,
    _ScanCounter counter,
    int maxFilesToCheck,
    int depth,
    int maxDepth,
  ) async {
    if (depth > maxDepth || counter.value >= maxFilesToCheck) {
      return;
    }

    try {
      if (!await directory.exists()) {
        return;
      }

      final stream = directory.list(followLinks: false);

      await for (var entity in stream) {
        if (counter.value >= maxFilesToCheck) {
          print('Reached max files limit');
          break;
        }

        try {
          if (entity is File) {
            counter.increment();
            try {
              final ext = path.extension(entity.path).toLowerCase();
              if (extensions.contains(ext)) {
                // Check if file exists and is readable
                if (await entity.exists()) {
                  // Verify file is not empty
                  try {
                    final stat = await entity.stat();
                    if (stat.size > 0) {
                      files.add(entity);
                      if (files.length % 100 == 0) {
                        print('Found ${files.length} files so far...');
                      }
                    }
                  } catch (e) {
                    // Skip file if can't read stats
                    continue;
                  }
                }
              }
            } catch (e) {
              // Skip file if there's an error
              continue;
            }
          } else if (entity is Directory) {
            // Skip system directories and hidden directories
            final dirName = path.basename(entity.path);
            if (dirName.startsWith('.') ||
                dirName == 'Android' ||
                dirName == 'Lost+Found' ||
                dirName == 'System Volume Information') {
              continue;
            }

            // Recursively scan subdirectories
            await _scanDirectoryRecursive(
              entity,
              extensions,
              files,
              counter,
              maxFilesToCheck,
              depth + 1,
              maxDepth,
            );
          }
        } catch (e) {
          // Skip entity if there's an error accessing it
          continue;
        }
      }
    } catch (e) {
      // Skip directory if there's an error
      print('Error accessing ${directory.path}: $e');
    }
  }
}

// Helper class to track scan counter
class _ScanCounter {
  int _value = 0;
  int get value => _value;
  void increment() => _value++;
}
