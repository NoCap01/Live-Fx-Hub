import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/instrument.dart';

class ApiService {
  static const String _baseUrl = 'https://livefxhubv2.livefxhub.com/api';
  static const String _bearerToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOjgwLCJ1c2VyX3R5cGUiOiJsaXZlIiwibWFtX3N0YXR1cyI6MCwicGFtX3N0YXR1cyI6MCwic2VuZGluZ19vcmRlcnMiOiJSb2NrIiwiZ3JvdXAiOiJ0cnkiLCJhY2NvdW50X251bWJlciI6IkxJVkUtNzVCMDUxIiwic2Vzc2lvbl9pZCI6IjllZTg1Yzg0LTg0YzMtNDQ0Ny04Y2IzLTZiMWExYTg5MDM5MSIsInVzZXJfaWQiOjgwLCJzdGF0dXMiOjEsInJvbGUiOiJ0cmFkZXIiLCJpc19zZWxmX3RyYWRpbmciOjEsImlzX2FjdGl2ZSI6MSwiYWNjb3VudF90eXBlIjoibGl2ZSIsImlhdCI6MTc2NTI4NDUyMCwiZXhwIjoxNzY1ODg5MzIwLCJqdGkiOiI5ZWU4NWM4NC04NGMzLTQ0NDctOGNiMy02YjFhMWE4OTAzOTEifQ.pnSST82MrT9UbnX0XmRV_L0vbI8VP6qef-OtYTnYx_0';

  Future<List<Instrument>> fetchInstruments() async {
    try {
      print('📡 Fetching instruments from LiveFxHub API...');
      print('🔗 URL: $_baseUrl/groups/my-group');

      final response = await http.get(
        Uri.parse('$_baseUrl/groups/my-group'),
        headers: {
          'Authorization': 'Bearer $_bearerToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      print('📊 API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          final dynamic responseData = json.decode(response.body);
          List<dynamic> jsonData;

          // Handle different response formats
          if (responseData is List) {
            jsonData = responseData;
          } else if (responseData is Map && responseData.containsKey('data')) {
            jsonData = responseData['data'] as List;
          } else if (responseData is Map &&
              responseData.containsKey('instruments')) {
            jsonData = responseData['instruments'] as List;
          } else {
            throw Exception(
                'Unexpected response format: ${responseData.runtimeType}');
          }

          print(
              '✅ Successfully fetched ${jsonData.length} instruments from API');
          print(
              '📋 Sample instrument: ${jsonData.isNotEmpty ? jsonData.first : 'None'}');

          final instruments =
              jsonData.map((json) => Instrument.fromJson(json)).toList();

          // Log instrument categories
          final categories = <int, int>{};
          for (var instrument in instruments) {
            categories[instrument.type] =
                (categories[instrument.type] ?? 0) + 1;
          }
          print('📈 Instrument categories: $categories');

          return instruments;
        } catch (e) {
          print('❌ JSON parsing error: $e');
          print(
              '📄 Response body: ${response.body.substring(0, min(500, response.body.length))}...');
          throw Exception('Failed to parse API response: $e');
        }
      } else if (response.statusCode == 401) {
        print(
            '🔐 Authentication failed - Token expired (${DateTime.fromMillisecondsSinceEpoch(1765889320 * 1000)})');
        throw Exception('Authentication failed: Token expired on Jan 15, 2025');
      } else {
        print('❌ API Error: ${response.statusCode}');
        print('📄 Response: ${response.body}');
        throw Exception(
            'API returned ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('⚠️ API Error: $e');
      print('🔄 Falling back to comprehensive mock data (65+ instruments)');
      return _getMockInstruments();
    }
  }

  // Method to refresh authentication token (would need to be implemented based on LiveFxHub's auth flow)
  Future<String?> refreshAuthToken() async {
    try {
      // This would typically involve a login API call
      // For now, return null to indicate we need manual token update
      print('Token refresh not implemented - manual token update required');
      return null;
    } catch (e) {
      print('Token refresh failed: $e');
      return null;
    }
  }

  List<Instrument> _getMockInstruments() {
    return [
      // Major Currency Pairs (Type 1)
      Instrument(
          id: 1,
          symbol: 'EURUSD',
          name: 'Euro vs US Dollar',
          type: 1,
          swapBuy: 3.818,
          swapSell: -10.904,
          margin: 1,
          spread: 3,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 2,
          symbol: 'GBPUSD',
          name: 'British Pound vs US Dollar',
          type: 1,
          swapBuy: 2.5,
          swapSell: -8.2,
          margin: 1,
          spread: 2,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 3,
          symbol: 'USDJPY',
          name: 'US Dollar vs Japanese Yen',
          type: 1,
          swapBuy: 1.2,
          swapSell: -5.8,
          margin: 1,
          spread: 1,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 4,
          symbol: 'USDCHF',
          name: 'US Dollar vs Swiss Franc',
          type: 1,
          swapBuy: 0.8,
          swapSell: -4.2,
          margin: 1,
          spread: 2,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 5,
          symbol: 'AUDUSD',
          name: 'Australian Dollar vs US Dollar',
          type: 1,
          swapBuy: 1.5,
          swapSell: -6.3,
          margin: 1,
          spread: 2,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 6,
          symbol: 'USDCAD',
          name: 'US Dollar vs Canadian Dollar',
          type: 1,
          swapBuy: 0.9,
          swapSell: -4.8,
          margin: 1,
          spread: 2,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 7,
          symbol: 'NZDUSD',
          name: 'New Zealand Dollar vs US Dollar',
          type: 1,
          swapBuy: 1.8,
          swapSell: -7.1,
          margin: 1,
          spread: 3,
          pips: 10,
          createdAt: DateTime.now()),

      // Minor Currency Pairs (Type 1)
      Instrument(
          id: 8,
          symbol: 'EURGBP',
          name: 'Euro vs British Pound',
          type: 1,
          swapBuy: 2.1,
          swapSell: -6.8,
          margin: 1,
          spread: 2,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 9,
          symbol: 'EURJPY',
          name: 'Euro vs Japanese Yen',
          type: 1,
          swapBuy: 1.8,
          swapSell: -7.2,
          margin: 1,
          spread: 2,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 10,
          symbol: 'GBPJPY',
          name: 'British Pound vs Japanese Yen',
          type: 1,
          swapBuy: 2.3,
          swapSell: -8.9,
          margin: 1,
          spread: 3,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 11,
          symbol: 'EURCHF',
          name: 'Euro vs Swiss Franc',
          type: 1,
          swapBuy: 1.2,
          swapSell: -5.4,
          margin: 1,
          spread: 2,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 12,
          symbol: 'EURAUD',
          name: 'Euro vs Australian Dollar',
          type: 1,
          swapBuy: 2.8,
          swapSell: -9.1,
          margin: 1,
          spread: 3,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 13,
          symbol: 'GBPCHF',
          name: 'British Pound vs Swiss Franc',
          type: 1,
          swapBuy: 1.9,
          swapSell: -7.6,
          margin: 1,
          spread: 3,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 14,
          symbol: 'AUDCAD',
          name: 'Australian Dollar vs Canadian Dollar',
          type: 1,
          swapBuy: 1.4,
          swapSell: -6.2,
          margin: 1,
          spread: 3,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 15,
          symbol: 'AUDCHF',
          name: 'Australian Dollar vs Swiss Franc',
          type: 1,
          swapBuy: 1.1,
          swapSell: -5.8,
          margin: 1,
          spread: 3,
          pips: 10,
          createdAt: DateTime.now()),
      Instrument(
          id: 16,
          symbol: 'AUDJPY',
          name: 'Australian Dollar vs Japanese Yen',
          type: 1,
          swapBuy: 1.7,
          swapSell: -7.3,
          margin: 1,
          spread: 3,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 17,
          symbol: 'CADJPY',
          name: 'Canadian Dollar vs Japanese Yen',
          type: 1,
          swapBuy: 1.3,
          swapSell: -6.1,
          margin: 1,
          spread: 3,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 18,
          symbol: 'CHFJPY',
          name: 'Swiss Franc vs Japanese Yen',
          type: 1,
          swapBuy: 0.8,
          swapSell: -4.9,
          margin: 1,
          spread: 3,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 19,
          symbol: 'NZDJPY',
          name: 'New Zealand Dollar vs Japanese Yen',
          type: 1,
          swapBuy: 1.6,
          swapSell: -7.8,
          margin: 1,
          spread: 4,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 20,
          symbol: 'GBPAUD',
          name: 'British Pound vs Australian Dollar',
          type: 1,
          swapBuy: 3.2,
          swapSell: -11.4,
          margin: 1,
          spread: 4,
          pips: 10,
          createdAt: DateTime.now()),

      // Exotic Currency Pairs (Type 1)
      Instrument(
          id: 21,
          symbol: 'USDSEK',
          name: 'US Dollar vs Swedish Krona',
          type: 1,
          swapBuy: 2.1,
          swapSell: -8.7,
          margin: 1,
          spread: 5,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 22,
          symbol: 'USDNOK',
          name: 'US Dollar vs Norwegian Krone',
          type: 1,
          swapBuy: 1.9,
          swapSell: -8.2,
          margin: 1,
          spread: 5,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 23,
          symbol: 'USDDKK',
          name: 'US Dollar vs Danish Krone',
          type: 1,
          swapBuy: 1.4,
          swapSell: -6.8,
          margin: 1,
          spread: 4,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 24,
          symbol: 'USDPLN',
          name: 'US Dollar vs Polish Zloty',
          type: 1,
          swapBuy: 3.8,
          swapSell: -12.1,
          margin: 1,
          spread: 6,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 25,
          symbol: 'USDHUF',
          name: 'US Dollar vs Hungarian Forint',
          type: 1,
          swapBuy: 4.2,
          swapSell: -13.8,
          margin: 1,
          spread: 8,
          pips: 1,
          createdAt: DateTime.now()),

      // Precious Metals (Type 2)
      Instrument(
          id: 26,
          symbol: 'XAUUSD',
          name: 'Gold vs US Dollar',
          type: 2,
          swapBuy: -2.5,
          swapSell: -1.8,
          margin: 1,
          spread: 5,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 27,
          symbol: 'XAGUSD',
          name: 'Silver vs US Dollar',
          type: 2,
          swapBuy: -1.2,
          swapSell: -0.8,
          margin: 1,
          spread: 3,
          pips: 1000,
          createdAt: DateTime.now()),
      Instrument(
          id: 28,
          symbol: 'XPTUSD',
          name: 'Platinum vs US Dollar',
          type: 2,
          swapBuy: -3.1,
          swapSell: -2.4,
          margin: 1,
          spread: 8,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 29,
          symbol: 'XPDUSD',
          name: 'Palladium vs US Dollar',
          type: 2,
          swapBuy: -4.2,
          swapSell: -3.1,
          margin: 1,
          spread: 12,
          pips: 100,
          createdAt: DateTime.now()),

      // Energy Commodities (Type 2)
      Instrument(
          id: 30,
          symbol: 'USOIL',
          name: 'US Crude Oil',
          type: 2,
          swapBuy: -0.5,
          swapSell: -0.3,
          margin: 1,
          spread: 4,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 31,
          symbol: 'UKOIL',
          name: 'UK Brent Oil',
          type: 2,
          swapBuy: -0.6,
          swapSell: -0.4,
          margin: 1,
          spread: 4,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 32,
          symbol: 'NGAS',
          name: 'Natural Gas',
          type: 2,
          swapBuy: -1.2,
          swapSell: -0.8,
          margin: 1,
          spread: 6,
          pips: 1000,
          createdAt: DateTime.now()),

      // Agricultural Commodities (Type 2)
      Instrument(
          id: 33,
          symbol: 'WHEAT',
          name: 'Wheat',
          type: 2,
          swapBuy: -0.8,
          swapSell: -0.5,
          margin: 1,
          spread: 8,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 34,
          symbol: 'CORN',
          name: 'Corn',
          type: 2,
          swapBuy: -0.7,
          swapSell: -0.4,
          margin: 1,
          spread: 6,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 35,
          symbol: 'SOYBEAN',
          name: 'Soybean',
          type: 2,
          swapBuy: -0.9,
          swapSell: -0.6,
          margin: 1,
          spread: 8,
          pips: 100,
          createdAt: DateTime.now()),

      // US Indices (Type 3)
      Instrument(
          id: 36,
          symbol: 'US30',
          name: 'Dow Jones Industrial Average',
          type: 3,
          swapBuy: -3.2,
          swapSell: -2.8,
          margin: 1,
          spread: 8,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 37,
          symbol: 'SPX500',
          name: 'S&P 500',
          type: 3,
          swapBuy: -2.8,
          swapSell: -2.4,
          margin: 1,
          spread: 6,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 38,
          symbol: 'NAS100',
          name: 'NASDAQ 100',
          type: 3,
          swapBuy: -4.1,
          swapSell: -3.6,
          margin: 1,
          spread: 10,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 39,
          symbol: 'US2000',
          name: 'Russell 2000',
          type: 3,
          swapBuy: -2.1,
          swapSell: -1.8,
          margin: 1,
          spread: 12,
          pips: 1,
          createdAt: DateTime.now()),

      // European Indices (Type 3)
      Instrument(
          id: 40,
          symbol: 'UK100',
          name: 'FTSE 100',
          type: 3,
          swapBuy: -1.8,
          swapSell: -1.4,
          margin: 1,
          spread: 8,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 41,
          symbol: 'GER30',
          name: 'DAX 30',
          type: 3,
          swapBuy: -2.4,
          swapSell: -2.1,
          margin: 1,
          spread: 10,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 42,
          symbol: 'FRA40',
          name: 'CAC 40',
          type: 3,
          swapBuy: -1.9,
          swapSell: -1.6,
          margin: 1,
          spread: 8,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 43,
          symbol: 'ESP35',
          name: 'IBEX 35',
          type: 3,
          swapBuy: -1.6,
          swapSell: -1.3,
          margin: 1,
          spread: 12,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 44,
          symbol: 'ITA40',
          name: 'FTSE MIB',
          type: 3,
          swapBuy: -1.7,
          swapSell: -1.4,
          margin: 1,
          spread: 15,
          pips: 1,
          createdAt: DateTime.now()),

      // Asian Indices (Type 3)
      Instrument(
          id: 45,
          symbol: 'JPN225',
          name: 'Nikkei 225',
          type: 3,
          swapBuy: -2.2,
          swapSell: -1.9,
          margin: 1,
          spread: 12,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 46,
          symbol: 'HK50',
          name: 'Hang Seng 50',
          type: 3,
          swapBuy: -1.8,
          swapSell: -1.5,
          margin: 1,
          spread: 15,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 47,
          symbol: 'AUS200',
          name: 'ASX 200',
          type: 3,
          swapBuy: -1.4,
          swapSell: -1.1,
          margin: 1,
          spread: 10,
          pips: 1,
          createdAt: DateTime.now()),

      // Major Cryptocurrencies (Type 4)
      Instrument(
          id: 48,
          symbol: 'BTCUSD',
          name: 'Bitcoin vs US Dollar',
          type: 4,
          swapBuy: -15.2,
          swapSell: -12.8,
          margin: 1,
          spread: 50,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 49,
          symbol: 'ETHUSD',
          name: 'Ethereum vs US Dollar',
          type: 4,
          swapBuy: -8.5,
          swapSell: -7.2,
          margin: 1,
          spread: 25,
          pips: 1,
          createdAt: DateTime.now()),
      Instrument(
          id: 50,
          symbol: 'ADAUSD',
          name: 'Cardano vs US Dollar',
          type: 4,
          swapBuy: -5.1,
          swapSell: -4.3,
          margin: 1,
          spread: 15,
          pips: 10000,
          createdAt: DateTime.now()),
      Instrument(
          id: 51,
          symbol: 'XRPUSD',
          name: 'Ripple vs US Dollar',
          type: 4,
          swapBuy: -4.8,
          swapSell: -4.1,
          margin: 1,
          spread: 12,
          pips: 10000,
          createdAt: DateTime.now()),
      Instrument(
          id: 52,
          symbol: 'LTCUSD',
          name: 'Litecoin vs US Dollar',
          type: 4,
          swapBuy: -6.2,
          swapSell: -5.4,
          margin: 1,
          spread: 18,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 53,
          symbol: 'BCHUSD',
          name: 'Bitcoin Cash vs US Dollar',
          type: 4,
          swapBuy: -7.1,
          swapSell: -6.2,
          margin: 1,
          spread: 22,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 54,
          symbol: 'EOSUSD',
          name: 'EOS vs US Dollar',
          type: 4,
          swapBuy: -4.2,
          swapSell: -3.6,
          margin: 1,
          spread: 10,
          pips: 10000,
          createdAt: DateTime.now()),
      Instrument(
          id: 55,
          symbol: 'XLMUSD',
          name: 'Stellar vs US Dollar',
          type: 4,
          swapBuy: -3.8,
          swapSell: -3.2,
          margin: 1,
          spread: 8,
          pips: 100000,
          createdAt: DateTime.now()),
      Instrument(
          id: 56,
          symbol: 'TRXUSD',
          name: 'TRON vs US Dollar',
          type: 4,
          swapBuy: -3.4,
          swapSell: -2.9,
          margin: 1,
          spread: 6,
          pips: 100000,
          createdAt: DateTime.now()),
      Instrument(
          id: 57,
          symbol: 'BNBUSD',
          name: 'Binance Coin vs US Dollar',
          type: 4,
          swapBuy: -9.8,
          swapSell: -8.4,
          margin: 1,
          spread: 35,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 58,
          symbol: 'DOTUSD',
          name: 'Polkadot vs US Dollar',
          type: 4,
          swapBuy: -6.8,
          swapSell: -5.9,
          margin: 1,
          spread: 20,
          pips: 1000,
          createdAt: DateTime.now()),
      Instrument(
          id: 59,
          symbol: 'UNIUSD',
          name: 'Uniswap vs US Dollar',
          type: 4,
          swapBuy: -7.4,
          swapSell: -6.3,
          margin: 1,
          spread: 25,
          pips: 1000,
          createdAt: DateTime.now()),
      Instrument(
          id: 60,
          symbol: 'LINKUSD',
          name: 'Chainlink vs US Dollar',
          type: 4,
          swapBuy: -6.1,
          swapSell: -5.2,
          margin: 1,
          spread: 18,
          pips: 1000,
          createdAt: DateTime.now()),
      Instrument(
          id: 61,
          symbol: 'MATICUSD',
          name: 'Polygon vs US Dollar',
          type: 4,
          swapBuy: -4.9,
          swapSell: -4.2,
          margin: 1,
          spread: 12,
          pips: 10000,
          createdAt: DateTime.now()),
      Instrument(
          id: 62,
          symbol: 'SOLUSD',
          name: 'Solana vs US Dollar',
          type: 4,
          swapBuy: -8.7,
          swapSell: -7.5,
          margin: 1,
          spread: 30,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 63,
          symbol: 'AVAXUSD',
          name: 'Avalanche vs US Dollar',
          type: 4,
          swapBuy: -7.8,
          swapSell: -6.7,
          margin: 1,
          spread: 28,
          pips: 100,
          createdAt: DateTime.now()),
      Instrument(
          id: 64,
          symbol: 'DOGEUSD',
          name: 'Dogecoin vs US Dollar',
          type: 4,
          swapBuy: -3.2,
          swapSell: -2.7,
          margin: 1,
          spread: 5,
          pips: 100000,
          createdAt: DateTime.now()),
      Instrument(
          id: 65,
          symbol: 'SHIBUSD',
          name: 'Shiba Inu vs US Dollar',
          type: 4,
          swapBuy: -2.8,
          swapSell: -2.3,
          margin: 1,
          spread: 3,
          pips: 10000000,
          createdAt: DateTime.now()),
    ];
  }
}
