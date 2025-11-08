import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:viddownloader/ui/screens/settings_screen.dart';
import '../../services/ad_manager.dart';
import '../../services/bookmark_service.dart';
import '../../services/localization_service.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../tabs/video_player_screen.dart';
import '../tabs/audio_player_screen.dart';

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => BookmarkScreenState();
}

class BookmarkScreenState extends State<BookmarkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<File> _bookmarkedVideos = [];
  List<File> _bookmarkedAudios = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBookmarks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    setState(() {
      _isLoading = true;
    });

    final videos = await BookmarkService.getBookmarkedVideoFiles();
    final audios = await BookmarkService.getBookmarkedAudioFiles();

    setState(() {
      _bookmarkedVideos = videos;
      _bookmarkedAudios = audios;
      _isLoading = false;
    });
  }

  // Public method to refresh bookmarks from outside
  void refresh() {
    _loadBookmarks();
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
      final xFile = XFile(videoFile.path);
      await Share.shareXFiles([xFile], text: videoFile.path.split('/').last);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _shareAudioFile(File audioFile) async {
    try {
      final xFile = XFile(audioFile.path);
      await Share.shareXFiles([xFile], text: audioFile.path.split('/').last);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing file: $e'),
            backgroundColor: Colors.red,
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
          LocalizationService.translate('bookmarked_media'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(
              icon: const Icon(Icons.video_library),
              text: LocalizationService.translate('videos_tab'),
            ),
            Tab(
              icon: const Icon(Icons.music_note),
              text: LocalizationService.translate('audios_tab'),
            ),
          ],
        ),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Videos Tab
                Column(
                  children: [
                    Expanded(
                      child: _bookmarkedVideos.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.bookmark_border,
                                    size: 80,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    LocalizationService.translate(
                                      'no_bookmarked_videos',
                                    ),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadBookmarks,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: _bookmarkedVideos.length,
                                itemBuilder: (context, index) {
                                  final video = _bookmarkedVideos[index];
                                  final fileName = _getFileName(video.path);
                                  final fileSize = _formatFileSize(
                                    video.lengthSync(),
                                  );

                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    child: ListTile(
                                      leading: Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: Colors.deepOrangeAccent.shade100,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.play_circle_filled,
                                          color: Colors.deepOrangeAccent,
                                          size: 40,
                                        ),
                                      ),
                                      title: Text(
                                        fileName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Text(fileSize),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.share,
                                              color: Colors.deepOrangeAccent,
                                              size: 22,
                                            ),
                                            onPressed: () =>
                                                _shareVideoFile(video),
                                            tooltip: 'Share',
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.bookmark,
                                              color: Colors.deepOrangeAccent,
                                            ),
                                            onPressed: () async {
                                              await BookmarkService.removeBookmarkVideo(
                                                video.path,
                                              );
                                              _loadBookmarks();
                                            },
                                          ),
                                        ],
                                      ),
                                      onTap: () {
                                        AdManager().showInterstitialAd();
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                VideoPlayerScreen(
                                                  videoFile: video,
                                                ),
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

                // Audios Tab
                Column(
                  children: [
                    Expanded(
                      child: _bookmarkedAudios.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.bookmark_border,
                                    size: 80,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    LocalizationService.translate(
                                      'no_bookmarked_audios',
                                    ),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadBookmarks,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: _bookmarkedAudios.length,
                                itemBuilder: (context, index) {
                                  final audio = _bookmarkedAudios[index];
                                  final fileName = _getFileName(audio.path);
                                  final fileSize = _formatFileSize(
                                    audio.lengthSync(),
                                  );

                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    child: ListTile(
                                      leading: Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.deepOrangeAccent.shade400,
                                              Colors.purple.shade400,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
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
                                      ),
                                      subtitle: Text(fileSize),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.share,
                                              color: Colors.deepOrangeAccent,
                                              size: 22,
                                            ),
                                            onPressed: () =>
                                                _shareAudioFile(audio),
                                            tooltip: 'Share',
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.bookmark,
                                              color: Colors.deepOrangeAccent,
                                            ),
                                            onPressed: () async {
                                              await BookmarkService.removeBookmarkAudio(
                                                audio.path,
                                              );
                                              _loadBookmarks();
                                            },
                                          ),
                                        ],
                                      ),
                                      onTap: () {
                                        AdManager().showInterstitialAd();
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                AudioPlayerScreen(
                                                  audioFile: audio,
                                                ),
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
              ],
            ),
    );
  }
}
