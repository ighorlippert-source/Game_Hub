import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/game_card.dart';
import '../controllers/game_controller.dart';
import 'favorite_page.dart';
import 'game_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final GameController controller;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.put(GameController());
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return false;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _scrollBy(90);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _scrollBy(-90);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.pageDown) {
      _scrollBy(420);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.pageUp) {
      _scrollBy(-420);
      return true;
    }

    return false;
  }

  void _scrollBy(double offset) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final target = (position.pixels + offset).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scrollController.jumpTo(target);
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _openFreeToGame() async {
    final uri = Uri.parse('https://www.freetogame.com/');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar(
        'Erro',
        'Não foi possível abrir o site FreeToGame.com.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    String tempPlatform = controller.selectedPlatform.value;
    String tempCategory = controller.selectedCategory.value;
    String tempSortBy = controller.selectedSortBy.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filtros e Ordenação',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Plataforma',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: GameController.platformOptions.entries.map((e) {
                        final isSelected = tempPlatform == e.key;
                        return ChoiceChip(
                          label: Text(e.value),
                          selected: isSelected,
                          selectedColor: Colors.deepPurple,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                          onSelected: (_) =>
                              setModalState(() => tempPlatform = e.key),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Categoria',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: GameController.categoryOptions.entries.map((e) {
                        final isSelected = tempCategory == e.key;
                        return ChoiceChip(
                          label: Text(e.value),
                          selected: isSelected,
                          selectedColor: Colors.deepPurple,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                          onSelected: (_) =>
                              setModalState(() => tempCategory = e.key),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Ordenação',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: GameController.sortOptions.entries.map((e) {
                        final isSelected = tempSortBy == e.key;
                        return ChoiceChip(
                          label: Text(e.value),
                          selected: isSelected,
                          selectedColor: Colors.deepPurple,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                          onSelected: (_) =>
                              setModalState(() => tempSortBy = e.key),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _scrollToTop();
                              controller.clearFilters();
                            },
                            child: const Text('Limpar filtros'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _scrollToTop();
                              controller.applyFilters(
                                platform: tempPlatform,
                                category: tempCategory,
                                sortBy: tempSortBy,
                              );
                            },
                            child: const Text('Aplicar filtros'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryEntries = GameController.categoryOptions.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Over SQUAD'),
        actions: [
          Obx(() {
            final hasFilters = controller.hasActiveFilters;
            return IconButton(
              icon: Badge(
                isLabelVisible: hasFilters,
                child: const Icon(Icons.tune),
              ),
              tooltip: 'Filtros e ordenação',
              onPressed: () => _showFilterBottomSheet(context),
            );
          }),
          Obx(() {
            final favCount = controller.favorites.length;
            return IconButton(
              icon: Badge(
                isLabelVisible: favCount > 0,
                label: Text('$favCount'),
                child: const Icon(Icons.favorite),
              ),
              tooltip: 'Jogos favoritos',
              onPressed: () => Get.to(() => const FavoritePage()),
            );
          }),
          // Na AppBar:
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar jogos',
            onPressed: () => controller.fetchGames(forceRefresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Obx(() {
              final hasQuery = controller.searchQuery.value.isNotEmpty;
              return TextField(
                controller: _searchController,
                onChanged: (value) => controller.searchQuery.value = value,
                decoration: InputDecoration(
                  hintText: 'Buscar jogo pelo nome...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: hasQuery
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Limpar busca',
                          onPressed: () {
                            _searchController.clear();
                            controller.searchQuery.value = '';
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
              );
            }),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categoryEntries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final entry = categoryEntries[index];

                return Obx(() {
                  final isSelected =
                      controller.selectedCategory.value == entry.key;

                  return ChoiceChip(
                    label: Text(entry.value),
                    selected: isSelected,
                    selectedColor: Colors.deepPurple,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                      fontWeight: isSelected ? FontWeight.bold : null,
                    ),
                    onSelected: (_) {
                      _scrollToTop();
                      controller.selectCategory(entry.key);
                    },
                  );
                });
              },
            ),
          ),
          Obx(() {
            if (!controller.hasActiveFilters) return const SizedBox.shrink();

            final platformLabel =
                GameController.platformOptions[controller
                    .selectedPlatform
                    .value] ??
                'Todas';
            final sortLabel =
                GameController.sortOptions[controller.selectedSortBy.value] ??
                'Padrão';

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Plataforma: $platformLabel  •  Ordenação: $sortLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      _scrollToTop();
                      controller.clearFilters();
                    },
                    icon: const Icon(Icons.filter_alt_off, size: 16),
                    label: const Text('Limpar filtros'),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        // No bloco de erro (Tentar novamente):
                        ElevatedButton(
                          onPressed: () =>
                              controller.fetchGames(forceRefresh: true),
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final filtered = controller.filteredGames;
              if (filtered.isEmpty) {
                return const Center(
                  child: Text('Nenhum jogo encontrado com esse filtro.'),
                );
              }

              return Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                interactive: true,
                child: GridView.builder(
                  controller: _scrollController,
                  cacheExtent: 350,
                  padding: const EdgeInsets.fromLTRB(16, 12, 24, 16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 320,
                    mainAxisExtent: 330,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final game = filtered[index];
                    return Obx(
                      () => GameCard(
                        game: game,
                        isFavorite: controller.isFavorite(game.id),
                        onFavoriteTap: () => controller.toggleFavorite(game),
                        onTap: () => Get.to(
                          () => GameDetailScreen(
                            gameId: game.id,
                            initialTitle: game.title,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  'Dados fornecidos por',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                ),
                InkWell(
                  onTap: _openFreeToGame,
                  child: const Text(
                    'FreeToGame.com',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.deepPurpleAccent,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
