import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class LikeService {
  static const String _likedVideosKey = 'liked_videos';
  static const String _likedAudiosKey = 'liked_audios';

  // Add video to likes
  static Future<bool> addLikeVideo(String videoPath) async {
    final prefs = await SharedPreferences.getInstance();
    final likes = prefs.getStringList(_likedVideosKey) ?? [];
    if (!likes.contains(videoPath)) {
      likes.add(videoPath);
      await prefs.setStringList(_likedVideosKey, likes);
      return true;
    }
    return false;
  }

  // Remove video from likes
  static Future<bool> removeLikeVideo(String videoPath) async {
    final prefs = await SharedPreferences.getInstance();
    final likes = prefs.getStringList(_likedVideosKey) ?? [];
    likes.remove(videoPath);
    await prefs.setStringList(_likedVideosKey, likes);
    return true;
  }

  // Check if video is liked
  static Future<bool> isVideoLiked(String videoPath) async {
    final prefs = await SharedPreferences.getInstance();
    final likes = prefs.getStringList(_likedVideosKey) ?? [];
    return likes.contains(videoPath);
  }

  // Get all liked videos
  static Future<List<String>> getLikedVideos() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_likedVideosKey) ?? [];
  }

  // Get liked video files
  static Future<List<File>> getLikedVideoFiles() async {
    final paths = await getLikedVideos();
    final files = <File>[];
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) {
        files.add(file);
      }
    }
    return files;
  }

  // Add audio to likes
  static Future<bool> addLikeAudio(String audioPath) async {
    final prefs = await SharedPreferences.getInstance();
    final likes = prefs.getStringList(_likedAudiosKey) ?? [];
    if (!likes.contains(audioPath)) {
      likes.add(audioPath);
      await prefs.setStringList(_likedAudiosKey, likes);
      return true;
    }
    return false;
  }

  // Remove audio from likes
  static Future<bool> removeLikeAudio(String audioPath) async {
    final prefs = await SharedPreferences.getInstance();
    final likes = prefs.getStringList(_likedAudiosKey) ?? [];
    likes.remove(audioPath);
    await prefs.setStringList(_likedAudiosKey, likes);
    return true;
  }

  // Check if audio is liked
  static Future<bool> isAudioLiked(String audioPath) async {
    final prefs = await SharedPreferences.getInstance();
    final likes = prefs.getStringList(_likedAudiosKey) ?? [];
    return likes.contains(audioPath);
  }

  // Get all liked audios
  static Future<List<String>> getLikedAudios() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_likedAudiosKey) ?? [];
  }

  // Get liked audio files
  static Future<List<File>> getLikedAudioFiles() async {
    final paths = await getLikedAudios();
    final files = <File>[];
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) {
        files.add(file);
      }
    }
    return files;
  }
}

