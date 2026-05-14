// ============================================================
//  RouteSync Flutter App — services/consolidation_service.dart
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/consolidation_models.dart';

class ConsolidationService {
  // Change to your local API URL if running natively
  static const String _baseUrl = 'http://localhost:5000/api';

  Future<ConsolidationResult> runConsolidation(
      List<OrderInput> orders) async {
    final uri = Uri.parse('$_baseUrl/consolidation/run');
    final body = jsonEncode(orders.map((o) => o.toJson()).toList());

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return ConsolidationResult.fromJson(json);
    } else {
      throw Exception(
          'API error ${response.statusCode}: ${response.body}');
    }
  }
}
