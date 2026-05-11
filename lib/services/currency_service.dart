import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class CurrencyService {
  final String? _apiKey = dotenv.env['CURRENCY_API_KEY'];
  final String? _baseUrl = dotenv.env['BASE_URL'];

  Future<Map<String, double>> fetchExchangeRates(String baseCurrency) async {
    if (_apiKey == null || _baseUrl == null) {
      throw Exception('API Key or Base URL not found in .env');
    }

    final url = Uri.parse('$_baseUrl$_apiKey/latest/$baseCurrency');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['result'] == 'success') {
        final Map<String, dynamic> rates = data['conversion_rates'];
        return rates.map((key, value) => MapEntry(key, (value as num).toDouble()));
      } else {
        throw Exception('Failed to fetch rates: ${data['error-type']}');
      }
    } else {
      throw Exception('Failed to load exchange rates');
    }
  }
}
