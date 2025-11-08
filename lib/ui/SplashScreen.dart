import 'dart:async';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../Utils/common.dart';
import '../Utils/initialization_helper.dart';
import '../services/ad_manager.dart';
import '../services/api_service.dart';
import '../services/app_open_ad_manager.dart';
import '../services/app_preferences.dart';
import '../services/subscription_manager.dart';
import '../widgets/NativeAdService.dart';
import '../widgets/SmallNativeAdService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'tutorial/tutorial_flow.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final _initializationHelper = InitializationHelper();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  final AppOpenAdManager _appOpenAdManager = AppOpenAdManager();

  Future<void> _initialize() async {
    final navigator = Navigator.of(context);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializationHelper.initialize();
    });
  }

  @override
  void initState() {
    super.initState();
    _initialize();
    // Animation controller setup
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    // Fade animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    // Scale animation
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    // Rotation animation
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 1.0, curve: Curves.easeInOut),
      ),
    );

    _animationController.forward();

    // Navigate after 5 seconds
    _checkFirstInstall();
    setupRemoteConfig();
    Future.delayed(const Duration(seconds: 2), () async {
      await _requestTrackingIfNeeded();
    });
  }

  Future<void> setupRemoteConfig() async {
    final data = await ApiService.fetchAppData();
    print('API Response: $data');

    if (data != null) {
      if (data.rewardedFull.isNotEmpty) {
        print('Setting privacy policy: ${data.rewardedFull}');
        Common.privacy_policy = data.rewardedFull;
      }
      if (data.rewardedFull2.isNotEmpty) {
        print('Setting terms and conditions: ${data.rewardedFull2}');
        Common.terms_conditions = data.rewardedFull2;
      }
      if (data.startAppFull.isNotEmpty) {
        print('Setting playstore link: ${data.startAppFull}');
        Common.playstore_link = data.startAppFull;
      }
      if (data.gamezopId.isNotEmpty) {
        print('Interstitial show count: ${data.gamezopId}');
        Common.ads_int_open_count = int.parse(data.gamezopId);
      }
      if (data.rewardedFull1.isNotEmpty) {
        print('Ads Open Count: ${data.rewardedFull1}');
        Common.ads_open_count = data.rewardedFull1;
      }
      if (data.startAppRewarded.isNotEmpty) {
        print('Ads open area: ${data.startAppRewarded}');
        Common.adsopen = data.startAppRewarded;
      }

      if (data.qurekaId.isNotEmpty) {
        print('qureka link: ${data.qurekaId}');
        Common.Qurekaid = data.qurekaId;
      }

      if (data.fbFull.isNotEmpty) {
        print('download url show: ${data.fbFull}'); // 2- show
        Common.urlshow = data.fbFull;
      }
      if (data.fbNative.isNotEmpty) {
        print('intro screen show: ${data.fbNative}'); // 2- show intro
        Common.introshow = data.fbNative;
      }
      //Google ads
      if (data.admobId.isNotEmpty) {
        print('Setting banner ad ID: ${data.admobId}');
        Common.bannar_ad_id = data.admobId;
      }
      if (data.admobFull.isNotEmpty) {
        print('Setting interstitial ad ID: ${data.admobFull}');
        Common.interstitial_ad_id = data.admobFull;
      }
      if (data.admobFull1.isNotEmpty) {
        print('Setting interstitial ad ID1: ${data.admobFull1}');
        Common.interstitial_ad_id1 = data.admobFull1;
      }
      if (data.admobFull2.isNotEmpty) {
        print('Setting interstitial ad ID2: ${data.admobFull2}');
        Common.interstitial_ad_id2 = data.admobFull2;
      }
      if (data.admobNative.isNotEmpty) {
        print('Setting native ad ID: ${data.admobNative}');
        Common.native_ad_id = data.admobNative;
      }
      if (data.rewardedInt.isNotEmpty) {
        print('Setting app open ad ID: ${data.rewardedInt}');
        Common.app_open_ad_id = data.rewardedInt;
      }
    }

    // Initialize Mobile Ads SDK
    await MobileAds.instance.initialize();

    // Initialize SubscriptionManager first
    await SubscriptionManager().initialize();

    // Load addOnOff from SharedPreferences based on subscription status
    final prefs = await SharedPreferences.getInstance();
    final isSubscribed = prefs.getBool('is_subscribed') ?? false;
    Common.addOnOff = !isSubscribed; // If subscribed, ads should be off

    // Also check subscription status from SubscriptionManager
    if (SubscriptionManager().isSubscribed) {
      Common.addOnOff = false;
    }

    if (Common.addOnOff) {
      // Initialize only the necessary ad services
      AdManager().initialize();
      SmallNativeAdService().initialize();
      NativeAdService().initialize();
      _appOpenAdManager.loadAd();
    }
  }

  Future<void> _requestTrackingIfNeeded() async {
    try {
      final TrackingStatus status =
          await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } catch (_) {}
  }

  Future<void> _checkFirstInstall() async {
    await Future.delayed(const Duration(seconds: 5));
    if (!mounted) return;

    final isFirst = await AppPreferences.isFirstInstall();

    if (isFirst) {
      // First install - show tutorials
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const TutorialFlow()),
      );
    } else {
      // Already installed - go to home
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash.png',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                // Log error for debugging
                print('Error loading splash image: $error');
                // Return empty container if image fails to load
                return const SizedBox.shrink();
              },
            ),
          ),
          // Content
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Icon with rotation
                    Transform.rotate(
                      angle: _rotationAnimation.value * 2 * 3.14159,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.play_circle_filled,
                              size: 120,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Animated Title
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: const Text(
                        'Video Saver',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2.0,
                          shadows: [
                            Shadow(color: Colors.black26, blurRadius: 10),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Subtitle
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        'Save & Convert Videos',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),

                    // Loading Indicator with Animation
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          const SizedBox(
                            width: 300,
                            height: 3,
                            child: LinearProgressIndicator(
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
