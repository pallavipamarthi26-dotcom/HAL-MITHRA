
class AppLanguage {
  static String currentLanguage = 'English';

  static bool get isEnglish =>
      currentLanguage == 'English';

  static String translate(String english, String telugu) {
    return isEnglish ? english : telugu;
  }

  static void changeLanguage(String language) {
    currentLanguage = language;
  }
}
