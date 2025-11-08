import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkService {
  static const String _bookmarkedVideosKey = 'bookmarked_videos';
  static const String _bookmarkedAudiosKey = 'bookmarked_audios';

  // Add video to bookmarks
  static Future<bool> addBookmarkVideo(String videoPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkedVideosKey) ?? [];
    if (!bookmarks.contains(videoPath)) {
      bookmarks.add(videoPath);
      await prefs.setStringList(_bookmarkedVideosKey, bookmarks);
      return true;
    }
    return false;
  }

  // Remove video from bookmarks
  static Future<bool> removeBookmarkVideo(String videoPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkedVideosKey) ?? [];
    bookmarks.remove(videoPath);
    await prefs.setStringList(_bookmarkedVideosKey, bookmarks);
    return true;
  }

  // Check if video is bookmarked
  static Future<bool> isVideoBookmarked(String videoPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkedVideosKey) ?? [];
    return bookmarks.contains(videoPath);
  }

  // Get all bookmarked videos
  static Future<List<String>> getBookmarkedVideos() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_bookmarkedVideosKey) ?? [];
  }

  // Get bookmarked video files
  static Future<List<File>> getBookmarkedVideoFiles() async {
    final paths = await getBookmarkedVideos();
    final files = <File>[];
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) {
        files.add(file);
      }
    }
    return files;
  }

  // Add audio to bookmarks
  static Future<bool> addBookmarkAudio(String audioPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkedAudiosKey) ?? [];
    if (!bookmarks.contains(audioPath)) {
      bookmarks.add(audioPath);
      await prefs.setStringList(_bookmarkedAudiosKey, bookmarks);
      return true;
    }
    return false;
  }

  // Remove audio from bookmarks
  static Future<bool> removeBookmarkAudio(String audioPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkedAudiosKey) ?? [];
    bookmarks.remove(audioPath);
    await prefs.setStringList(_bookmarkedAudiosKey, bookmarks);
    return true;
  }

  // Check if audio is bookmarked
  static Future<bool> isAudioBookmarked(String audioPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkedAudiosKey) ?? [];
    return bookmarks.contains(audioPath);
  }

  // Get all bookmarked audios
  static Future<List<String>> getBookmarkedAudios() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_bookmarkedAudiosKey) ?? [];
  }

  // Get bookmarked audio files
  static Future<List<File>> getBookmarkedAudioFiles() async {
    final paths = await getBookmarkedAudios();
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

