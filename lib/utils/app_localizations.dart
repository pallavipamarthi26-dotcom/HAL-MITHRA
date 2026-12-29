import 'package:flutter/foundation.dart';

/// Simple beginner-friendly localization helper.
/// Currently supports English ('en') fully and basic Telugu ('te') labels so
/// additional Telugu translations can be added easily in one place.
class AppLocalizations extends ChangeNotifier {
  String _languageCode = 'en';

  String get languageCode => _languageCode;
  bool get isTelugu => _languageCode == 'te';

  void setLanguage(String code) {
    if (code != _languageCode && (code == 'en' || code == 'te')) {
      _languageCode = code;
      notifyListeners();
    }
  }

  /// Translate a key into the selected language, falling back to English.
  String tr(String key) {
    final map = _localizedValues[_languageCode] ?? _localizedValues['en']!;
    return map[key] ?? _localizedValues['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_name': 'HALA-MITRA',
      'tagline': 'Smart Agricultural Machinery Rental & Monitoring Platform',
      'welcome_title': 'Welcome to HALA-MITRA',
      'welcome_subtitle':
          'Empowering farmers and Custom Hiring Centres (CHCs) with easy machinery rentals, transparent pricing, and IoT-based GPS & health monitoring.',
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'farmer_section': 'For Farmers',
      'farmer_desc':
          'Search nearby tractors and implements, compare rental prices, book on your preferred dates, and track machine status.',
      'vendor_section': 'For Vendors & CHCs',
      'vendor_desc':
          'List your machinery with photos, set availability, accept or reject bookings, record maintenance, and monitor equipment.',
      'admin_section': 'For Administrators',
      'admin_desc':
          'Verify vendors, manage users and machinery listings, monitor bookings, review reports, and resolve complaints.',
      'about_us': 'About Us',
      'contact_us': 'Contact Us',
      'help_centre': 'Help Centre',
      'demo_mode': 'Demo Mode',
      'live_firebase': 'Firebase Connected',
      'open_dashboard': 'Open Dashboard',
      'explore_machinery': 'Explore Machinery',
      'monitoring': 'GPS & Sensor Monitoring',
      'language': 'Language',
      'home': 'Home',
      'search_machinery': 'Search Machinery',
      'my_bookings': 'My Bookings',
      'notifications': 'Notifications',
      'profile': 'Profile',
      'maintenance': 'Maintenance',
      'register_farmer': 'Register as Farmer',
      'register_vendor': 'Register as Vendor / CHC',
      'get_started': 'Get Started',
      'forgot_password': 'Forgot Password?',
      'no_account': "Don't have an account?",
      'have_account': 'Already have an account?',
    },
    'te': {
      'app_name': 'హల-మిత్ర (HALA-MITRA)',
      'tagline': 'స్మార్ట్ వ్యవసాయ యంత్రాల అద్దె & పర్యవేక్షణ వేదిక',
      'welcome_title': 'హల-మిత్ర కు స్వాగతం',
      'welcome_subtitle':
          'రైతులు మరియు కస్టమ్ హైరింగ్ సెంటర్ల (CHC) కోసం సులభమైన యంత్రాల అద్దె, పారదర్శక ధరలు మరియు IoT ఆధారిత GPS పర్యవేక్షణ.',
      'login': 'లాగిన్',
      'register': 'నమోదు చేసుకోండి',
      'logout': 'లాగ్అవుట్',
      'farmer_section': 'రైతుల కోసం',
      'farmer_desc':
          'దగ్గరలోని ట్రాక్టర్లు మరియు వ్యవసాయ యంత్రాలను వెతకండి, ధరలను పోల్చండి, బుక్ చేసుకోండి మరియు స్థితిని ట్రాక్ చేయండి.',
      'vendor_section': 'యజమానులు & CHC ల కోసం',
      'vendor_desc':
          'మీ యంత్రాల ఫోటోలతో నమోదు చేయండి, లభ్యతను నిర్వహించండి, బుకింగ్‌లను ఆమోదించండి మరియు నిర్వహణ రికార్డులు ఉంచండి.',
      'admin_section': 'అడ్మిన్ల కోసం',
      'admin_desc':
          'వెండర్లను ధృవీకరించండి, వినియోగదారులు మరియు యంత్రాలను నిర్వహించండి, బుకింగ్‌లు మరియు ఫిర్యాదులను పర్యవేక్షించండి.',
      'about_us': 'మా గురించి',
      'contact_us': 'సంప్రదించండి',
      'help_centre': 'సహాయ కేంద్రం',
      'demo_mode': 'డెమో మోడ్',
      'live_firebase': 'ఫైర్‌బేస్ కనెక్ట్ చేయబడింది',
      'open_dashboard': 'డ్యాష్‌బోర్డ్ తెరవండి',
      'explore_machinery': 'యంత్రాలను చూడండి',
      'monitoring': 'GPS & సెన్సార్ పర్యవేక్షణ',
      'language': 'భాష',
      'home': 'హోమ్',
      'search_machinery': 'యంత్రాలను వెతకండి',
      'my_bookings': 'నా బుకింగ్‌లు',
      'notifications': 'నోటిఫికేషన్‌లు',
      'profile': 'ప్రొఫైల్',
      'maintenance': 'నిర్వహణ',
      'register_farmer': 'రైతుగా నమోదు చేసుకోండి',
      'register_vendor': 'వెండర్ / CHC గా నమోదు',
      'get_started': 'ప్రారంభించండి',
      'forgot_password': 'పాస్‌వర్డ్ మర్చిపోయారా?',
      'no_account': 'ఖాతా లేదా?',
      'have_account': 'ఇప్పటికే ఖాతా ఉందా?',
    },
  };
}
