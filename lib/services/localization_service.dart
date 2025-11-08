import 'package:flutter/material.dart';
import 'app_preferences.dart';

class LocalizationService {
  static Locale _currentLocale = const Locale('en');

  static final Map<String, Map<String, String>> _translations = {
    'en': {
      // Common
      'app_title': 'Video Downloader',
      'continue': 'Continue',
      'get_started': 'Get Started',
      'cancel': 'Cancel',
      'ok': 'OK',
      'save': 'Save',
      'delete': 'Delete',
      'settings': 'Settings',
      'refresh': 'Refresh',

      // Language Selection
      'select_language': 'Select Your Language',
      'choose_language': 'Choose your preferred language',

      // Home Screen
      'video': 'Video',
      'mp3': 'MP3',
      'saver': 'Saver',
      'converter': 'Converter',
      'bookmark': 'Bookmark',
      'like': 'Like',

      // Video Tab
      'videos': 'Videos',
      'scanning_videos': 'Scanning for videos...',
      'no_videos': 'No Videos Found',
      'storage_permission_required': 'Storage Permission Required',
      'grant_permission': 'Grant Permission',

      // MP3 Tab
      'audios': 'Audios',
      'scanning_audios': 'Scanning for audio files...',
      'no_audios': 'No Audio Files Found',

      // Saver Tab
      'video_saver': 'Video Saver',
      'paste_video_url': 'Paste video URL to get video',
      'download_insta_reels': 'Download Insta Reels, FB, Tik, Twit',
      'enter_video_url': 'Enter video URL...',
      'fetch_video': 'Fetch Video',
      'get': 'GET',
      'downloading': 'Downloading...',
      'video_saved': 'Video saved successfully!',

      // Converter Tab
      'mp4_to_mp3': 'MP4 to MP3',
      'convert_mp4_to_mp3': 'Convert MP4 to MP3',
      'extract_audio': 'Extract audio from your video files',
      'select_video_file': 'Select Video File',
      'no_file_selected': 'No file selected',
      'convert_to_mp3': 'Convert to MP3',
      'converting_video': 'Converting video...',
      'download_mp3': 'Download MP3',
      'mp3_saved': 'MP3 saved successfully!',

      // Settings
      'appearance': 'Appearance',
      'theme_mode': 'Theme Mode',
      'light_mode': 'Light Mode',
      'dark_mode': 'Dark Mode',
      'system_default': 'System Default',
      'legal': 'Legal',
      'privacy_policy': 'Privacy Policy',
      'terms_conditions': 'Terms & Conditions',
      'about_app': 'About App',
      'share_app': 'Share App',
      'rate_us': 'Rate Us',
      'subscription': 'Subscription',
      'language': 'Language',
      'select_language_setting': 'Select Language',

      // Bookmarks & Likes
      'bookmarked_media': 'Bookmarked Media',
      'liked_media': 'Liked Media',
      'no_bookmarked_videos': 'No Bookmarked Videos',
      'no_bookmarked_audios': 'No Bookmarked Audios',
      'no_liked_videos': 'No Liked Videos',
      'no_liked_audios': 'No Liked Audios',
      'videos_tab': 'Videos',
      'audios_tab': 'Audios',
      'please_wait': 'Please wait, this may take a moment',
      'videos_will_appear': 'Videos will appear here',
      'audio_files_will_appear': 'Audio files will appear here',
      'permission_required': 'Permission Required',
      'please_grant_permission':
          'Please grant storage permission to access your videos',
      'open_settings': 'Open Settings',
      'video_data_fetched': 'Video data fetched successfully!',
      'failed_to_fetch_video': 'Failed to fetch video',
      'video_url_not_found': 'Video URL not found',
      'download_failed': 'Download failed',
      'please_enter_video_url': 'Please enter a video URL',
      'please_select_video_file': 'Please select a video file first',
      'conversion_successful':
          'Conversion successful! Click Download to save MP3',
      'premium_subscription': 'Premium Subscription',
      'unlock_all_features': 'Unlock all features',
      'subscription_coming_soon': 'Subscription feature coming soon',
      'language_changed_successfully': 'Language changed successfully',
      'unable_to_open_playstore': 'Unable to open Play Store',
    },
    'hi': {
      // Common
      'app_title': 'वीडियो डाउनलोडर',
      'continue': 'जारी रखें',
      'get_started': 'शुरू करें',
      'cancel': 'रद्द करें',
      'ok': 'ठीक',
      'save': 'सेव करें',
      'delete': 'हटाएं',
      'settings': 'सेटिंग्स',
      'refresh': 'रिफ्रेश',

      // Language Selection
      'select_language': 'अपनी भाषा चुनें',
      'choose_language': 'अपनी पसंदीदा भाषा चुनें',

      // Home Screen
      'video': 'वीडियो',
      'mp3': 'एमपी3',
      'saver': 'सेवर',
      'converter': 'कन्वर्टर',
      'bookmark': 'बुकमार्क',
      'like': 'लाइक',

      // Video Tab
      'videos': 'वीडियो',
      'scanning_videos': 'वीडियो स्कैन कर रहे हैं...',
      'no_videos': 'कोई वीडियो नहीं मिला',
      'storage_permission_required': 'स्टोरेज अनुमति आवश्यक',
      'grant_permission': 'अनुमति दें',

      // MP3 Tab
      'audios': 'ऑडियो',
      'scanning_audios': 'ऑडियो फ़ाइलें स्कैन कर रहे हैं...',
      'no_audios': 'कोई ऑडियो फ़ाइल नहीं मिली',

      // Saver Tab
      'video_saver': 'वीडियो सेवर',
      'paste_video_url': 'वीडियो प्राप्त करने के लिए URL पेस्ट करें',
      'download_insta_reels': 'इंस्टा रील्स, FB, टिक, ट्विट डाउनलोड करें',
      'enter_video_url': 'वीडियो URL दर्ज करें...',
      'fetch_video': 'वीडियो प्राप्त करें',
      'get': 'प्राप्त करें',
      'downloading': 'डाउनलोड हो रहा है...',
      'video_saved': 'वीडियो सफलतापूर्वक सेव हो गया!',

      // Converter Tab
      'mp4_to_mp3': 'MP4 से MP3',
      'convert_mp4_to_mp3': 'MP4 को MP3 में कन्वर्ट करें',
      'extract_audio': 'अपनी वीडियो फ़ाइलों से ऑडियो निकालें',
      'select_video_file': 'वीडियो फ़ाइल चुनें',
      'no_file_selected': 'कोई फ़ाइल चयनित नहीं',
      'convert_to_mp3': 'MP3 में कन्वर्ट करें',
      'converting_video': 'वीडियो कन्वर्ट हो रहा है...',
      'download_mp3': 'MP3 डाउनलोड करें',
      'mp3_saved': 'MP3 सफलतापूर्वक सेव हो गया!',

      // Settings
      'appearance': 'दिखावट',
      'theme_mode': 'थीम मोड',
      'light_mode': 'लाइट मोड',
      'dark_mode': 'डार्क मोड',
      'system_default': 'सिस्टम डिफ़ॉल्ट',
      'legal': 'कानूनी',
      'privacy_policy': 'गोपनीयता नीति',
      'terms_conditions': 'नियम और शर्तें',
      'about_app': 'ऐप के बारे में',
      'share_app': 'ऐप साझा करें',
      'rate_us': 'हमें रेट करें',
      'subscription': 'सब्सक्रिप्शन',
      'language': 'भाषा',
      'select_language_setting': 'भाषा चुनें',

      // Bookmarks & Likes
      'bookmarked_media': 'बुकमार्क किए गए मीडिया',
      'liked_media': 'पसंद किए गए मीडिया',
      'no_bookmarked_videos': 'कोई बुकमार्क वीडियो नहीं',
      'no_bookmarked_audios': 'कोई बुकमार्क ऑडियो नहीं',
      'no_liked_videos': 'कोई पसंद वीडियो नहीं',
      'no_liked_audios': 'कोई पसंद ऑडियो नहीं',
    },
    'gu': {
      // Common
      'app_title': 'વીડિયો ડાઉનલોડર',
      'continue': 'ચાલુ રાખો',
      'get_started': 'શરૂ કરો',
      'cancel': 'રદ કરો',
      'ok': 'ઠીક છે',
      'save': 'સેવ કરો',
      'delete': 'કાઢી નાખો',
      'settings': 'સેટિંગ્સ',
      'refresh': 'રિફ્રેશ',

      // Language Selection
      'select_language': 'તમારી ભાષા પસંદ કરો',
      'choose_language': 'તમારી પ્રિય ભાષા પસંદ કરો',

      // Home Screen
      'video': 'વીડિયો',
      'mp3': 'એમપી3',
      'saver': 'સેવર',
      'converter': 'કન્વર્ટર',
      'bookmark': 'બુકમાર્ક',
      'like': 'લાઇક',

      // Video Tab
      'videos': 'વીડિયો',
      'scanning_videos': 'વીડિયો સ્કેન કરી રહ્યા છીએ...',
      'no_videos': 'કોઈ વીડિયો મળ્યું નથી',
      'storage_permission_required': 'સ્ટોરેજ પરવાનગી આવશ્યક',
      'grant_permission': 'પરવાનગી આપો',

      // MP3 Tab
      'audios': 'ઑડિયો',
      'scanning_audios': 'ઑડિયો ફાઇલો સ્કેન કરી રહ્યા છીએ...',
      'no_audios': 'કોઈ ઑડિયો ફાઇલ મળી નથી',

      // Saver Tab
      'video_saver': 'વીડિયો સેવર',
      'paste_video_url': 'વીડિયો મેળવવા માટે URL પેસ્ટ કરો',
      'download_insta_reels': 'ઇન્સ્ટા રીલ્સ, FB, ટિક, ટ્વિટ ડાઉનલોડ કરો',
      'enter_video_url': 'વીડિયો URL દાખલ કરો...',
      'fetch_video': 'વીડિયો મેળવો',
      'get': 'મેળવો',
      'downloading': 'ડાઉનલોડ થઈ રહ્યું છે...',
      'video_saved': 'વીડિયો સફળતાપૂર્વક સેવ થયું!',

      // Converter Tab
      'mp4_to_mp3': 'MP4 થી MP3',
      'convert_mp4_to_mp3': 'MP4 ને MP3 માં કન્વર્ટ કરો',
      'extract_audio': 'તમારી વીડિયો ફાઇલોમાંથી ઑડિયો કાઢો',
      'select_video_file': 'વીડિયો ફાઇલ પસંદ કરો',
      'no_file_selected': 'કોઈ ફાઇલ પસંદ કરેલ નથી',
      'convert_to_mp3': 'MP3 માં કન્વર્ટ કરો',
      'converting_video': 'વીડિયો કન્વર્ટ થઈ રહ્યું છે...',
      'download_mp3': 'MP3 ડાઉનલોડ કરો',
      'mp3_saved': 'MP3 સફળતાપૂર્વક સેવ થયું!',

      // Settings
      'appearance': 'દેખાવ',
      'theme_mode': 'થીમ મોડ',
      'light_mode': 'લાઇટ મોડ',
      'dark_mode': 'ડાર્ક મોડ',
      'system_default': 'સિસ્ટમ ડિફોલ્ટ',
      'legal': 'કાનૂની',
      'privacy_policy': 'ગોપનીયતા નીતિ',
      'terms_conditions': 'નિયમો અને શરતો',
      'about_app': 'એપ વિશે',
      'share_app': 'એપ શેર કરો',
      'rate_us': 'અમને રેટ કરો',
      'subscription': 'સબ્સ્ક્રિપ્શન',
      'language': 'ભાષા',
      'select_language_setting': 'ભાષા પસંદ કરો',

      // Bookmarks & Likes
      'bookmarked_media': 'બુકમાર્ક કરેલા મીડિયા',
      'liked_media': 'પસંદ કરેલા મીડિયા',
      'no_bookmarked_videos': 'કોઈ બુકમાર્ક વીડિયો નથી',
      'no_bookmarked_audios': 'કોઈ બુકમાર્ક ઑડિયો નથી',
      'no_liked_videos': 'કોઈ પસંદ વીડિયો નથી',
      'no_liked_audios': 'કોઈ પસંદ ઑડિયો નથી',
      'videos_tab': 'વીડિયો',
      'audios_tab': 'ઑડિયો',
      'please_wait': 'કૃપા કરીને રાહ જુઓ, આમાં થોડો સમય લાગી શકે છે',
      'videos_will_appear': 'વીડિયો અહીં દેખાશે',
      'audio_files_will_appear': 'ઑડિયો ફાઇલો અહીં દેખાશે',
      'permission_required': 'પરવાનગી આવશ્યક',
      'please_grant_permission':
          'કૃપા કરીને તમારા વીડિયો સુધી પહોંચવા માટે સ્ટોરેજ પરવાનગી આપો',
      'open_settings': 'સેટિંગ્સ ખોલો',
      'video_data_fetched': 'વીડિયો ડેટા સફળતાપૂર્વક મેળવ્યો!',
      'failed_to_fetch_video': 'વીડિયો મેળવવામાં અસફળ',
      'video_url_not_found': 'વીડિયો URL મળ્યું નથી',
      'download_failed': 'ડાઉનલોડ અસફળ',
      'please_enter_video_url': 'કૃપા કરીને વીડિયો URL દાખલ કરો',
      'please_select_video_file': 'કૃપા કરીને પહેલા વીડિયો ફાઇલ પસંદ કરો',
      'conversion_successful':
          'કન્વર્ઝન સફળ! MP3 સેવ કરવા માટે Download પર ક્લિક કરો',
      'premium_subscription': 'પ્રીમિયમ સબ્સ્ક્રિપ્શન',
      'unlock_all_features': 'બધી સુવિધાઓ અનલૉક કરો',
      'subscription_coming_soon': 'સબ્સ્ક્રિપ્શન સુવિધા ટૂંક સમયમાં આવશે',
      'language_changed_successfully': 'ભાષા સફળતાપૂર્વક બદલાઈ',
      'unable_to_open_playstore': 'Play Store ખોલવામાં અસમર્થ',
    },
    // Simplified translations for other languages - you can expand these
    'es': {
      'app_title': 'Descargador de Video',
      'continue': 'Continuar',
      'get_started': 'Empezar',
      'settings': 'Configuración',
      'video': 'Video',
      'mp3': 'MP3',
      'saver': 'Guardar',
      'converter': 'Convertidor',
      'language': 'Idioma',
    },
    'fr': {
      'app_title': 'Téléchargeur de Vidéo',
      'continue': 'Continuer',
      'get_started': 'Commencer',
      'settings': 'Paramètres',
      'video': 'Vidéo',
      'mp3': 'MP3',
      'saver': 'Enregistrer',
      'converter': 'Convertisseur',
      'language': 'Langue',
    },
    'de': {
      'app_title': 'Video-Downloader',
      'continue': 'Fortfahren',
      'get_started': 'Loslegen',
      'settings': 'Einstellungen',
      'video': 'Video',
      'mp3': 'MP3',
      'saver': 'Speichern',
      'converter': 'Konverter',
      'language': 'Sprache',
    },
    'zh': {
      'app_title': '视频下载器',
      'continue': '继续',
      'get_started': '开始',
      'settings': '设置',
      'video': '视频',
      'mp3': 'MP3',
      'saver': '保存',
      'converter': '转换器',
      'language': '语言',
    },
    'ar': {
      'app_title': 'تنزيل الفيديو',
      'continue': 'متابعة',
      'get_started': 'ابدأ',
      'settings': 'الإعدادات',
      'video': 'فيديو',
      'mp3': 'MP3',
      'saver': 'حفظ',
      'converter': 'محول',
      'language': 'اللغة',
    },
  };

  static Locale get currentLocale => _currentLocale;

  static Future<void> loadLocale() async {
    final langCode = await AppPreferences.getLanguage() ?? 'en';
    _currentLocale = Locale(langCode);
  }

  static Future<void> setLocale(String langCode) async {
    _currentLocale = Locale(langCode);
    await AppPreferences.setLanguage(langCode);
  }

  static String translate(String key) {
    final langCode = _currentLocale.languageCode;
    final translations = _translations[langCode] ?? _translations['en']!;
    return translations[key] ?? key;
  }

  static String get(String key) => translate(key);
}

// Extension for easy access
extension LocalizationExtension on BuildContext {
  String t(String key) => LocalizationService.translate(key);
}
