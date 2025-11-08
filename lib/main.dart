import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:viddownloader/services/app_open_ad_manager.dart';
import 'package:viddownloader/services/app_preferences.dart';
import 'package:viddownloader/services/localization_service.dart';
import 'package:viddownloader/ui/SplashScreen.dart';
import 'package:viddownloader/widgets/NativeAdService.dart';
import 'package:viddownloader/widgets/SmallNativeAdService.dart';

import 'Utils/common.dart';
import 'helper/TrackingPermissionHelper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await LocalizationService.loadLocale();

  // Request tracking permission with error handling
  try {
    await TrackingPermissionHelper.requestTrackingPermission();
  } catch (e) {
    // Handle errors gracefully - this is expected on Android or when not configured
    print('Tracking permission request failed: $e');
  }

  runApp(MyApp(key: appStateKey));
}

// Global key to access MyAppState from anywhere
final GlobalKey<MyAppState> appStateKey = GlobalKey<MyAppState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final AppOpenAdManager _appOpenAdManager = AppOpenAdManager();

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);

    _loadPreferences();
    // Initialize native ad service
    SmallNativeAdService().initialize();
    NativeAdService().initialize();
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App is going to background
      Common.isAppInBackground = true;
    } else if (state == AppLifecycleState.resumed) {
      // App is resuming from background
      if (Common.addOnOff && Common.isAppInBackground) {
        if (!_recentlyShownInterstitial()) {
          _appOpenAdManager.showAdIfAvailable();
        }
      }
      // Reset background flag after handling resume
      Common.isAppInBackground = false;
    }
  }

  bool _recentlyShownInterstitial() {
    // Check if recently opened flag is true
    if (Common.recentlyOpened) {
      return true;
    }

    // Check if interstitial ad was shown within the last 15 seconds
    if (Common.lastInterstitialAdTime != null) {
      final timeSinceLastAd = DateTime.now().difference(
        Common.lastInterstitialAdTime!,
      );
      if (timeSinceLastAd.inSeconds < 15) {
        return true;
      }
    }

    return false;
  }

  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');

  Future<void> _loadPreferences() async {
    final themeModeInt = await AppPreferences.getThemeMode();
    await LocalizationService.loadLocale();
    setState(() {
      _themeMode = _getThemeModeFromInt(themeModeInt);
      _locale = LocalizationService.currentLocale;
    });
  }

  void updateTheme(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  void updateLocale(Locale locale) async {
    await LocalizationService.setLocale(locale.languageCode);
    setState(() {
      _locale = locale;
    });
  }

  ThemeMode _getThemeModeFromInt(int mode) {
    switch (mode) {
      case 0:
        return ThemeMode.light;
      case 1:
        return ThemeMode.dark;
      case 2:
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Video Downloader',
      locale: _locale,
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: _analytics),
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('gu'),
        Locale('es'),
        Locale('fr'),
        Locale('de'),
        Locale('zh'),
        Locale('ar'),
      ],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrangeAccent),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrangeAccent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: const SplashScreen(),
    );
  }
}
