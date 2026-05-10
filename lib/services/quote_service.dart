import 'dart:convert';
import 'package:http/http.dart' as http;

class QuoteService {
  Future<Map<String, String>> fetchQuote() async {
    try {
      final res = await http
          .get(Uri.parse('https://api.quotable.io/random'))
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return {
          'quote': data['content'] ?? '',
          'author': data['author'] ?? 'Unknown',
        };
      }
      return _fallback();
    } catch (_) {
      return _fallback();
    }
  }

  Map<String, String> _fallback() => {
    'quote': 'The secret of getting ahead is getting started.',
    'author': 'Mark Twain',
  };
}
