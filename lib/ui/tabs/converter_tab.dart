import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/ad_manager.dart';
import '../../services/converter_service.dart';
import '../../services/localization_service.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../screens/settings_screen.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab> {
  String? _selectedFilePath;
  bool _isConverting = false;
  bool _isDownloading = false;
  String _conversionStatus = '';
  String? _mp3DownloadUrl; // Store MP3 download URL after conversion
  String? _originalVideoName; // Store original video name

  Future<void> _pickVideoFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFilePath = result.files.single.path;
        // Reset conversion state when new file is selected
        _mp3DownloadUrl = null;
        _originalVideoName = null;
        _conversionStatus = '';
      });
    }
  }

  Future<void> _convertVideo() async {
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            LocalizationService.translate('please_select_video_file'),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isConverting = true;
      _isDownloading = false;
      _conversionStatus = LocalizationService.translate('converting_video');
    });

    try {
      // Step 1: Convert video to MP3 via API
      final videoFileName = _selectedFilePath!.split('/').last;
      final conversionResult = await ConverterService.convertVideoToMp3(
        _selectedFilePath!,
      );

      if (!conversionResult['success']) {
        setState(() {
          _isConverting = false;
          _conversionStatus = '';
        });

        if (mounted) {
          final errorMsg = conversionResult['error'] ?? 'Conversion failed';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                errorMsg,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        }
        return;
      }

      AdManager().showInterstitialAd();
      // Step 2: Store MP3 URL for download button
      final mp3Url = conversionResult['mp3Url'] as String;

      setState(() {
        _isConverting = false;
        _isDownloading = false;
        _conversionStatus = 'Conversion successful!';
        _mp3DownloadUrl = mp3Url;
        _originalVideoName = videoFileName;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LocalizationService.translate('conversion_successful')),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      setState(() {
        _isConverting = false;
        _isDownloading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocalizationService.translate('mp4_to_mp3'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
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
                    const SizedBox(height: 20),
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.deepOrangeAccent.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.transform,
                        size: 60,
                        color: Colors.deepOrangeAccent,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      LocalizationService.translate('convert_mp4_to_mp3'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrangeAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      LocalizationService.translate('extract_audio'),
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    // File Picker Button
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
                      child: InkWell(
                        onTap: _pickVideoFile,
                        borderRadius: BorderRadius.circular(15),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.deepOrangeAccent.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.video_file,
                                  color: Colors.deepOrangeAccent,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      LocalizationService.translate(
                                        'select_video_file',
                                      ),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      _selectedFilePath != null
                                          ? _selectedFilePath!.split('/').last
                                          : LocalizationService.translate(
                                              'no_file_selected',
                                            ),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color:
                                            Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Colors.grey.shade400
                                            : Colors.grey.shade600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.grey.shade400,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Convert Button
                    ElevatedButton(
                      onPressed: (_isConverting || _mp3DownloadUrl != null)
                          ? null
                          : _convertVideo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: _isConverting || _isDownloading
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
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
                                if (_conversionStatus.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    _conversionStatus,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ],
                            )
                          : Text(
                              LocalizationService.translate('convert_to_mp3'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    // Download Button (shown after successful conversion)
                    if (_mp3DownloadUrl != null) ...[
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isDownloading ? null : _downloadMp3,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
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
                                  const SizedBox(width: 10),
                                  Text(
                                    LocalizationService.translate('downloading'),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.download, size: 24),
                                  const SizedBox(width: 10),
                                  Text(
                                    LocalizationService.translate('download_mp3'),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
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

  Future<void> _downloadMp3() async {
    if (_mp3DownloadUrl == null || _originalVideoName == null) {
      return;
    }

    setState(() {
      _isDownloading = true;
      _conversionStatus = LocalizationService.translate('downloading');
    });

    try {
      final downloadResult = await ConverterService.downloadAndSaveMp3(
        _mp3DownloadUrl!,
        _originalVideoName!,
      );

      AdManager().showInterstitialAd();

      setState(() {
        _isDownloading = false;
      });

      if (!mounted) return;

      if (downloadResult['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${LocalizationService.translate('mp3_saved')}\n${downloadResult['fileName']}',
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

        // Reset after successful download
        setState(() {
          _selectedFilePath = null;
          _conversionStatus = '';
          _mp3DownloadUrl = null;
          _originalVideoName = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              downloadResult['error'] ??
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
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
