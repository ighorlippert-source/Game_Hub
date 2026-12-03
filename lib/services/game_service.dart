import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/game_detail_model.dart';
import '../models/game_model.dart';

class GameService {
  static const String _baseUrl = 'https://www.freetogame.com/api';
  static final Map<String, dynamic> _cache = {};

  List<String> _buildCandidateUrls(String targetUrl) {
    final encoded = Uri.encodeComponent(targetUrl);
    if (kIsWeb) {
      return [
        'https://api.allorigins.win/raw?url=$encoded',
        'https://api.codetabs.com/v1/proxy?quest=$encoded',
        targetUrl,
      ];
    }
    return [targetUrl];
  }

  Future<dynamic> _getJson(
    String targetUrl, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache.containsKey(targetUrl)) {
      return _cache[targetUrl];
    }

    final urls = _buildCandidateUrls(targetUrl);
    Object? lastError;

    for (final url in urls) {
      try {
        final response = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 8));

        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          final decoded = utf8.decode(response.bodyBytes);
          final parsed = jsonDecode(decoded);
          _cache[targetUrl] = parsed;
          return parsed;
        }

        lastError = Exception('Erro HTTP ${response.statusCode}');
      } catch (e) {
        lastError = e;
        debugPrint('Falha em $url -> $e');
      }
    }

    throw Exception('Não foi possível conectar à API FreeToGame. ($lastError)');
  }

  Future<List<GameModel>> fetchGames({
    String? category,
    String? platform,
    String? sortBy,
    bool forceRefresh = false,
  }) async {
    final queryParams = <String, String>{};

    if (platform != null && platform.isNotEmpty) {
      queryParams['platform'] = platform;
    }
    if (category != null && category.isNotEmpty && category != 'all') {
      queryParams['category'] = category;
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sort-by'] = sortBy;
    }

    final uri = Uri.parse('$_baseUrl/games')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final data = await _getJson(uri.toString(), forceRefresh: forceRefresh);

    if (data is List) {
      final games = <GameModel>[];
      for (final item in data) {
        if (item is Map) {
          games.add(GameModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return games;
    }

    throw Exception('Formato de resposta inválido ao listar jogos.');
  }

  Future<GameDetailModel> fetchGameDetail(
    int id, {
    bool forceRefresh = false,
  }) async {
    final uri = Uri.parse('$_baseUrl/game')
        .replace(queryParameters: {'id': id.toString()});

    final data = await _getJson(uri.toString(), forceRefresh: forceRefresh);

    if (data is Map<String, dynamic> && data['id'] != null) {
      return GameDetailModel.fromJson(data);
    }

    throw Exception('Não foi possível carregar os detalhes deste jogo.');
  }
}
