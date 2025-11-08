import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:viddownloader/ui/screens/settings_screen.dart';
import '../../services/ad_manager.dart';
import '../../services/like_service.dart';
import '../../services/localization_service.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../tabs/video_player_screen.dart';
import '../tabs/audio_player_screen.dart';

class LikeScreen extends StatefulWidget {
  const LikeScreen({super.key});

  @override
  State<LikeScreen> createState() => LikeScreenState();
}

class LikeScreenState extends State<LikeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<File> _likedVideos = [];
  List<File> _likedAudios = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLikes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLikes() async {
    setState(() {
      _isLoading = true;
    });

    final videos = await LikeService.getLikedVideoFiles();
    final audios = await LikeService.getLikedAudioFiles();

    setState(() {
      _likedVideos = videos;
      _likedAudios = audios;
      _isLoading = false;
    });
  }

  // Public method to refresh likes from outside
  void refresh() {
    _loadLikes();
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
          LocalizationService.translate('liked_media'),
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
                      child: _likedVideos.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite_border,
                                    size: 80,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    LocalizationService.translate(
                                      'no_liked_videos',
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
                              onRefresh: _loadLikes,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: _likedVideos.length,
                                itemBuilder: (context, index) {
                                  final video = _likedVideos[index];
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
                                              Icons.favorite,
                                              color: Colors.red,
                                            ),
                                            onPressed: () async {
                                              await LikeService.removeLikeVideo(
                                                video.path,
                                              );
                                              _loadLikes();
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
                      child: _likedAudios.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite_border,
                                    size: 80,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    LocalizationService.translate(
                                      'no_liked_audios',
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
                              onRefresh: _loadLikes,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: _likedAudios.length,
                                itemBuilder: (context, index) {
                                  final audio = _likedAudios[index];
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
                                              Icons.favorite,
                                              color: Colors.red,
                                            ),
                                            onPressed: () async {
                                              await LikeService.removeLikeAudio(
                                                audio.path,
                                              );
                                              _loadLikes();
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
