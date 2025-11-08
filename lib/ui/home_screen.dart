import 'package:flutter/material.dart';
import 'package:viddownloader/ui/screens/bookmark_screen.dart';
import 'package:viddownloader/ui/screens/like_screen.dart';
import '../Utils/common.dart';
import 'tabs/video_tab.dart';
import 'tabs/mp3_tab.dart';
import 'tabs/saver_tab.dart';
import 'tabs/converter_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<BookmarkScreenState> _bookmarkKey = GlobalKey();
  final GlobalKey<LikeScreenState> _likeKey = GlobalKey();

  List<Widget> get _tabs {
    return [
      const VideoTab(),
      const Mp3Tab(),
      if (Common.urlshow == "2") const SaverTab(),
      const ConverterTab(),
      BookmarkScreen(key: _bookmarkKey),
      LikeScreen(key: _likeKey),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            // Calculate actual bookmark and like indices based on urlshow condition
            // Tabs array: Video(0), MP3(1), [Saver(2) if urlshow=="2"], Converter(2 or 3), Bookmark(3 or 4), Like(4 or 5)
            final bookmarkTabIndex = Common.urlshow == "2" ? 4 : 3;
            final likeTabIndex = Common.urlshow == "2" ? 5 : 4;

            // Refresh bookmark and like screens when their tabs are selected
            // Also refresh if clicking the same tab again (to update after bookmark/like actions)
            if (index == bookmarkTabIndex) {
              // Refresh bookmark screen
              _bookmarkKey.currentState?.refresh();
            } else if (index == likeTabIndex) {
              // Refresh like screen
              _likeKey.currentState?.refresh();
            }

            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.deepOrangeAccent,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.video_library),
              label: 'Video',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.music_note),
              label: 'MP3',
            ),
            if (Common.urlshow == "2")
              const BottomNavigationBarItem(
                icon: Icon(Icons.download),
                label: 'Saver',
              ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.transform),
              label: 'Converter',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.bookmark),
              label: 'Bookmark',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'Like',
            ),
          ],
        ),
      ),
    );
  }
}
