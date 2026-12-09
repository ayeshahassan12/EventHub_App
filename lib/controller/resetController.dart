import 'package:eventhub/controller/accountApi.dart';

class ResetPasswordController {
  final _api = AccountApi();

  Future<String?> requestLink(String email) => _api.forgotPassword(email);

  Future<String?> setPassword(String token, String password) =>
      _api.resetPassword(token, password);

  static String readToken(String input) {
    final value = input.trim();
    final pattern = RegExp(r'^[a-f0-9]{64}$');
    if (pattern.hasMatch(value)) return value;
    try {
      final uri = Uri.parse(value);
      final fragment = Uri.tryParse(uri.fragment);
      final token = uri.queryParameters['token'] ??
          fragment?.queryParameters['token'];
      return token != null && pattern.hasMatch(token) ? token : '';
    } on FormatException {
      return '';
    }
  }
}
