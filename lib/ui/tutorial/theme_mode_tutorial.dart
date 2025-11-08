import 'package:flutter/material.dart';
import '../../services/ad_manager.dart';
import '../../widgets/WorkingNativeAdWidget.dart';
import '../home_screen.dart';
import '../../services/app_preferences.dart';
import '../../main.dart' show appStateKey;

class ThemeModeTutorial extends StatefulWidget {
  const ThemeModeTutorial({super.key});

  @override
  State<ThemeModeTutorial> createState() => _ThemeModeTutorialState();
}

class _ThemeModeTutorialState extends State<ThemeModeTutorial> {
  int selectedTheme = 0; // 0 = Light, 1 = Dark, 2 = System

  final List<Map<String, dynamic>> themes = [
    {
      'mode': 0,
      'name': 'Light Mode',
      'icon': Icons.light_mode,
      'description': 'Bright and clean interface',
      'color': Colors.amber,
    },
    {
      'mode': 1,
      'name': 'Dark Mode',
      'icon': Icons.dark_mode,
      'description': 'Easy on the eyes',
      'color': Colors.indigo,
    },
    {
      'mode': 2,
      'name': 'System Default',
      'icon': Icons.brightness_auto,
      'description': 'Follows device settings',
      'color': Colors.grey,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.indigo.shade400, Colors.purple.shade600],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.palette,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Choose Theme Mode',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Select your preferred appearance',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Theme Options
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 20,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: themes.map((theme) {
                        final isSelected = selectedTheme == theme['mode'];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedTheme = theme['mode'];
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(25),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? theme['color'] as Color
                                      : Colors.white.withOpacity(0.3),
                                  width: isSelected ? 3 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: (theme['color'] as Color)
                                              .withOpacity(0.3),
                                          blurRadius: 15,
                                          spreadRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: (theme['color'] as Color)
                                          .withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      theme['icon'],
                                      size: 35,
                                      color: isSelected
                                          ? theme['color'] as Color
                                          : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          theme['name'],
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? (theme['color'] as Color)
                                                : Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          theme['description'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: isSelected
                                                ? Colors.grey.shade700
                                                : Colors.white.withOpacity(0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle,
                                      color: theme['color'] as Color,
                                      size: 30,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Get Started Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () async {
                      AdManager().showInterstitialAd();
                      await AppPreferences.setThemeMode(selectedTheme);
                      await AppPreferences.setAppInstalled(); // Mark as installed
                      if (!mounted) return;

                      // Update theme in main app
                      ThemeMode themeMode;
                      switch (selectedTheme) {
                        case 0:
                          themeMode = ThemeMode.light;
                          break;
                        case 1:
                          themeMode = ThemeMode.dark;
                          break;
                        case 2:
                          themeMode = ThemeMode.system;
                          break;
                        default:
                          themeMode = ThemeMode.light;
                      }
                      appStateKey.currentState?.updateTheme(themeMode);

                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.indigo.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const WorkingNativeAdWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
