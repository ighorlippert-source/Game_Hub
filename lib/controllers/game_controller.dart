import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_detail_model.dart';
import '../models/game_model.dart';
import '../services/game_service.dart';

class GameController extends GetxController {
  final GameService _service = GameService();
  static const String _favoritesKey = 'favorite_games';

  static const Map<String, String> platformOptions = {
    'all': 'Todas',
    'pc': 'Windows',
    'browser': 'Navegador',
  };

  static const Map<String, String> categoryOptions = {
    'all': 'Todas',
    'shooter': 'Shooter',
    'mmorpg': 'MMORPG',
    'strategy': 'Strategy',
    'racing': 'Racing',
  };

  static const Map<String, String> sortOptions = {
    '': 'Padrão',
    'popularity': 'Popularidade',
    'alphabetical': 'Alfabética',
    'release-date': 'Lançamento',
  };

  final games = <GameModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  final searchQuery = ''.obs;
  final selectedPlatform = 'all'.obs;
  final selectedCategory = 'all'.obs;
  final selectedSortBy = ''.obs;

  final favorites = <GameModel>[].obs;

  final gameDetail = Rxn<GameDetailModel>();
  final isLoadingDetail = false.obs;
  final detailError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFavorites();
    fetchGames();
  }

  bool get hasActiveFilters =>
      selectedPlatform.value != 'all' ||
      selectedCategory.value != 'all' ||
      selectedSortBy.value.isNotEmpty;

  bool isFavorite(int gameId) => favorites.any((g) => g.id == gameId);

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_favoritesKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = <GameModel>[];
        for (final item in decoded) {
          if (item is Map) {
            loaded.add(GameModel.fromJson(Map<String, dynamic>.from(item)));
          }
        }
        favorites.assignAll(loaded);
      }
    } catch (_) {
      // Ignora dados corrompidos no armazenamento local
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(favorites.map((g) => g.toJson()).toList());
      await prefs.setString(_favoritesKey, encoded);
    } catch (_) {
      // Mantém o estado em memória caso falhe a gravação
    }
  }

  void toggleFavorite(GameModel game) {
    if (isFavorite(game.id)) {
      favorites.removeWhere((g) => g.id == game.id);
      _saveFavorites();
      Get.snackbar(
        'Favoritos',
        '${game.title} removido dos favoritos.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      favorites.add(game);
      _saveFavorites();
      Get.snackbar(
        'Favoritos',
        '${game.title} adicionado aos favoritos!',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void removeFavorite(int gameId) {
    final index = favorites.indexWhere((g) => g.id == gameId);
    if (index == -1) return;

    final removed = favorites.removeAt(index);
    _saveFavorites();
    Get.snackbar(
      'Favoritos',
      '${removed.title} removido dos favoritos.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  List<GameModel> get filteredGames {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return games;

    return games
        .where((game) => game.title.toLowerCase().contains(query))
        .toList();
  }

  Future<void> fetchGames({bool forceRefresh = false}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _service.fetchGames(
        platform: selectedPlatform.value == 'all'
            ? null
            : selectedPlatform.value,
        category: selectedCategory.value == 'all'
            ? null
            : selectedCategory.value,
        sortBy: selectedSortBy.value.isEmpty ? null : selectedSortBy.value,
        forceRefresh: forceRefresh,
      );

      games.assignAll(result);
    } catch (_) {
      errorMessage.value = 'Não foi possível carregar os jogos. Verifique a conexão e tente novamente.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectCategory(String category) async {
    selectedCategory.value = category;
    await fetchGames();
  }

  Future<void> applyFilters({
    required String platform,
    required String category,
    required String sortBy,
  }) async {
    selectedPlatform.value = platform;
    selectedCategory.value = category;
    selectedSortBy.value = sortBy;
    await fetchGames();
  }

  Future<void> clearFilters() async {
    selectedPlatform.value = 'all';
    selectedCategory.value = 'all';
    selectedSortBy.value = '';
    await fetchGames();
  }

  Future<void> fetchGameDetail(int id, {bool forceRefresh = false}) async {
    try {
      isLoadingDetail.value = true;
      detailError.value = '';
      gameDetail.value = null;

      final detail = await _service.fetchGameDetail(
        id,
        forceRefresh: forceRefresh,
      );
      gameDetail.value = detail;
    } catch (_) {
      detailError.value =
          'Não foi possível carregar os detalhes deste jogo. Tente novamente.';
    } finally {
      isLoadingDetail.value = false;
    }
  }
}
