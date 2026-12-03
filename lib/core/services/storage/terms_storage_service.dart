import 'shared_pref_service.dart';

class TermsStorageService {
  TermsStorageService._();

  static const String _key = 'terms_accepted_v1';

  static Future<bool> isAccepted() async {
    return SharedPrefService.getBool(_key) ?? false;
  }

  static Future<void> setAccepted() async {
    await SharedPrefService.setBool(_key, true);
  }
}