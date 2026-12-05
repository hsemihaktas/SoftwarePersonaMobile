import 'dart:convert';

import 'package:cineshelf/models/show_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://api.tvmaze.com/shows?page=0';

  Future<List<Show>> fetchShows() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode != 200) {
      throw Exception('Veriler yüklenemedi (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;

    final shows = decoded
        .whereType<Map<String, dynamic>>()
        .map(Show.fromJson)
        .where((s) => s.posterMedium.isNotEmpty && s.rating > 0)
        .toList();

    shows.sort((a, b) => b.rating.compareTo(a.rating));
    return shows;
  }
}
