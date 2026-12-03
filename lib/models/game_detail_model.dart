import 'package:flutter/foundation.dart';

import 'game_model.dart';

class MinimumSystemRequirements {
  final String? os;
  final String? processor;
  final String? memory;
  final String? graphics;
  final String? storage;

  MinimumSystemRequirements({
    this.os,
    this.processor,
    this.memory,
    this.graphics,
    this.storage,
  });

  bool get hasAnyInfo => [os, processor, memory, graphics, storage].any(
    (value) => value != null && value.trim().isNotEmpty && value.trim() != '?',
  );

  factory MinimumSystemRequirements.fromJson(Map<String, dynamic> json) {
    return MinimumSystemRequirements(
      os: json['os']?.toString(),
      processor: json['processor']?.toString(),
      memory: json['memory']?.toString(),
      graphics: json['graphics']?.toString(),
      storage: json['storage']?.toString(),
    );
  }
}

class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String status;
  final String shortDescription;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final MinimumSystemRequirements? minimumSystemRequirements;

  GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.status,
    required this.shortDescription,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    this.minimumSystemRequirements,
  });

  String get displayThumbnail {
    if (!kIsWeb || thumbnail.isEmpty) return thumbnail;
    return 'https://wsrv.nl/?url=${Uri.encodeComponent(thumbnail)}&output=webp';
  }

  String get backupThumbnail {
    if (!kIsWeb || thumbnail.isEmpty) return thumbnail;
    return 'https://api.codetabs.com/v1/proxy?quest=${Uri.encodeComponent(thumbnail)}';
  }

  GameModel toGameModel() {
    return GameModel(
      id: id,
      title: title,
      thumbnail: thumbnail,
      shortDescription: shortDescription,
      gameUrl: gameUrl,
      genre: genre,
      platform: platform,
      publisher: publisher,
      developer: developer,
      releaseDate: releaseDate,
    );
  }

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    final reqJson = json['minimum_system_requirements'];

    return GameDetailModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sem título',
      thumbnail: json['thumbnail'] ?? '',
      status: json['status'] ?? '',
      shortDescription: json['short_description'] ?? '',
      description: json['description'] ?? json['short_description'] ?? '',
      gameUrl: json['game_url'] ?? '',
      genre: json['genre'] ?? 'Outros',
      platform: json['platform'] ?? '',
      publisher: json['publisher'] ?? '',
      developer: json['developer'] ?? '',
      releaseDate: json['release_date'] ?? '',
      minimumSystemRequirements: reqJson is Map<String, dynamic>
          ? MinimumSystemRequirements.fromJson(reqJson)
          : null,
    );
  }
}
