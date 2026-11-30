import 'package:url_launcher/url_launcher.dart';

/// Opens the phone, messaging, mail and navigation apps. All return false when nothing could handle the link.
class Launchers {
  Launchers._();

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static String _digits(String number) => number.replaceAll(RegExp(r'[^0-9+]'), '');

  static Future<bool> call(String number) => _open(Uri(scheme: 'tel', path: _digits(number)));

  static Future<bool> sms(String number) => _open(Uri(scheme: 'sms', path: _digits(number)));

  static Future<bool> whatsapp(String number) {
    final digits = _digits(number).replaceAll('+', '');
    return _open(Uri.parse('https://wa.me/$digits'));
  }

  static Future<bool> email(String address) => _open(Uri(scheme: 'mailto', path: address));

  static Future<bool> googleMaps(double lat, double lng) =>
      _open(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving'));

  static Future<bool> appleMaps(double lat, double lng) => _open(Uri.parse('https://maps.apple.com/?daddr=$lat,$lng&dirflg=d'));

  static Future<bool> waze(double lat, double lng) => _open(Uri.parse('https://waze.com/ul?ll=$lat,$lng&navigate=yes'));

  static Future<bool> url(String address) => _open(Uri.parse(address));
}
