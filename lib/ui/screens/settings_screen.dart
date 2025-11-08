import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:in_app_review/in_app_review.dart';
import 'dart:io';
import '../../services/app_preferences.dart';
import '../../services/localization_service.dart';
import '../../Utils/common.dart';
import '../../main.dart' show appStateKey;
import '../../widgets/WorkingNativeAdWidget.dart';
import '../subscription_screen.dart';
import 'webview_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedTheme = 0;
  String? _selectedLanguage;

  final List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English', 'flag': '🇬🇧'},
    {'code': 'hi', 'name': 'हिंदी', 'flag': '🇮🇳'},
    {'code': 'gu', 'name': 'ગુજરાતી', 'flag': '🇮🇳'},
    {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
    {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
    {'code': 'de', 'name': 'Deutsch', 'flag': '🇩🇪'},
    {'code': 'zh', 'name': '中文', 'flag': '🇨🇳'},
    {'code': 'ar', 'name': 'العربية', 'flag': '🇸🇦'},
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  final InAppReview _inAppReview = InAppReview.instance;

  Future<void> _requestReview() async {
    if (await _inAppReview.isAvailable()) {
      // ✅ Shows Apple’s native “Rate Us” dialog on iOS
      await _inAppReview.requestReview();
    } else {
      // 🔗 Opens App Store / Play Store page
      const appStoreUrl =
          'https://apps.apple.com/app/idYOUR_APP_ID'; // Replace with your iOS app id
      const playStoreUrl =
          'https://play.google.com/store/apps/details?id=com.example.app'; // Replace with your Android package name
      await _inAppReview.openStoreListing(
        appStoreId: 'YOUR_APP_ID', // only needed for iOS
        microsoftStoreId: null,
      );
    }
  }

  Future<void> _loadPreferences() async {
    final theme = await AppPreferences.getThemeMode();
    final language = await AppPreferences.getLanguage();
    setState(() {
      _selectedTheme = theme;
      _selectedLanguage = language ?? 'en';
    });
  }

  Future<void> _handleLanguageChange(String langCode) async {
    await LocalizationService.setLocale(langCode);
    if (!mounted) return;

    // Update locale in main app
    appStateKey.currentState?.updateLocale(Locale(langCode));

    setState(() {
      _selectedLanguage = langCode;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          LocalizationService.translate('language_changed_successfully'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    final url = Common.privacy_policy.isNotEmpty
        ? Common.privacy_policy
        : 'https://www.google.com/policies/privacy/';

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WebViewScreen(
          url: url,
          title: LocalizationService.translate('privacy_policy'),
        ),
      ),
    );
  }

  Future<void> _openTermsConditions() async {
    final url = Common.terms_conditions.isNotEmpty
        ? Common.terms_conditions
        : 'https://www.google.com/policies/terms/';

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WebViewScreen(
          url: url,
          title: LocalizationService.translate('terms_conditions'),
        ),
      ),
    );
  }

  Future<void> _shareApp() async {
    final shareText =
        'Check out this amazing Video Downloader app!\n'
        'Download videos and convert MP4 to MP3\n'
        '${Common.playstore_link}';

    // Show dialog to select share option
    if (!mounted) return;

    if (Platform.isAndroid) {
      try {
        await Share.share(
          shareText,
          subject: 'Video Downloader App',
        );
      } catch (e) {
        print('❌ Share failed: $e');
      }
    } else {
      try {
        await Share.share(
          shareText,
          subject: 'Video Downloader App',
        );
      } catch (e) {
        print('❌ Share failed: $e');
      }
    }
  }

  Future<void> _rateApp() async {
    final InAppReview inAppReview = InAppReview.instance;

    try {
      // First check if in-app review is available
      if (await inAppReview.isAvailable()) {
        // Request in-app review
        await inAppReview.requestReview();
      } else {
        // Fallback to Play Store
        await _openPlayStoreForRating();
      }
    } catch (e) {
      // If in-app review fails, open Play Store
      await _openPlayStoreForRating();
    }
  }

  Future<void> _openPlayStoreForRating() async {
    final packageId = Common.packageName;
    final url = Common.playstore_link.isNotEmpty
        ? Common.playstore_link
        : 'https://play.google.com/store/apps/details?id=$packageId';

    final uri = Uri.parse(url);

    // Try to open Play Store app first
    if (Platform.isAndroid) {
      final playStoreUri = Uri.parse('market://details?id=$packageId');
      if (await canLaunchUrl(playStoreUri)) {
        await launchUrl(playStoreUri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    // Fallback to web browser
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            LocalizationService.translate('unable_to_open_playstore'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleThemeChange(int theme) async {
    await AppPreferences.setThemeMode(theme);
    setState(() {
      _selectedTheme = theme;
    });

    // Convert theme mode int to ThemeMode enum
    ThemeMode themeMode;
    switch (theme) {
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

    // Update theme immediately using global key
    appStateKey.currentState?.updateTheme(themeMode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocalizationService.translate('settings'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                // Subscription Section
                _buildSectionHeader(
                  LocalizationService.translate('subscription'),
                ),
                _buildSettingsTile(
                  icon: Icons.workspace_premium,
                  title: LocalizationService.translate('premium_subscription'),
                  subtitle: LocalizationService.translate(
                    'unlock_all_features',
                  ),
                  onTap: () {
                    // TODO: Navigate to subscription screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SubscriptionScreen(),
                      ),
                    );
                  },
                ),

                // Theme Section
                _buildSectionHeader(
                  LocalizationService.translate('appearance'),
                ),
                _buildThemeOption(),
                _buildLanguageOption(),

                // Legal Section
                _buildSectionHeader(LocalizationService.translate('legal')),
                _buildSettingsTile(
                  icon: Icons.privacy_tip,
                  title: LocalizationService.translate('privacy_policy'),
                  onTap: _openPrivacyPolicy,
                ),
                _buildSettingsTile(
                  icon: Icons.description,
                  title: LocalizationService.translate('terms_conditions'),
                  onTap: _openTermsConditions,
                ),

                // App Section
                _buildSectionHeader(LocalizationService.translate('about_app')),
                _buildSettingsTile(
                  icon: Icons.share,
                  title: LocalizationService.translate('share_app'),
                  onTap: _shareApp,
                ),
                _buildSettingsTile(
                  icon: Icons.star,
                  title: LocalizationService.translate('rate_us'),
                  onTap: _requestReview,
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),

          const WorkingNativeAdWidget(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.deepOrangeAccent.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.deepOrangeAccent),
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildThemeOption() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepOrangeAccent.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.palette, color: Colors.deepOrangeAccent),
        ),
        title: Text(LocalizationService.translate('theme_mode')),
        subtitle: Text(
          _selectedTheme == 0
              ? LocalizationService.translate('light_mode')
              : _selectedTheme == 1
              ? LocalizationService.translate('dark_mode')
              : LocalizationService.translate('system_default'),
        ),
        children: [
          RadioListTile<int>(
            title: Text(LocalizationService.translate('light_mode')),
            value: 0,
            groupValue: _selectedTheme,
            onChanged: (value) => _handleThemeChange(value!),
          ),
          RadioListTile<int>(
            title: Text(LocalizationService.translate('dark_mode')),
            value: 1,
            groupValue: _selectedTheme,
            onChanged: (value) => _handleThemeChange(value!),
          ),
          RadioListTile<int>(
            title: Text(LocalizationService.translate('system_default')),
            value: 2,
            groupValue: _selectedTheme,
            onChanged: (value) => _handleThemeChange(value!),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption() {
    final currentLang = languages.firstWhere(
      (lang) => lang['code'] == _selectedLanguage,
      orElse: () => languages[0],
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepOrangeAccent.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.language, color: Colors.deepOrangeAccent),
        ),
        title: Text(LocalizationService.translate('language')),
        subtitle: Text('${currentLang['flag']} ${currentLang['name']}'),
        children: languages.map((lang) {
          return RadioListTile<String>(
            title: Row(
              children: [
                Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Text(lang['name']!),
              ],
            ),
            value: lang['code']!,
            groupValue: _selectedLanguage,
            onChanged: (value) => _handleLanguageChange(value!),
            activeColor: Colors.deepOrangeAccent,
          );
        }).toList(),
      ),
    );
  }
}
