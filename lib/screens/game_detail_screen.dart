import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/game_controller.dart';
import '../models/game_detail_model.dart';

class GameDetailScreen extends StatefulWidget {
  final int gameId;
  final String? initialTitle;

  const GameDetailScreen({super.key, required this.gameId, this.initialTitle});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late final GameController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<GameController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchGameDetail(widget.gameId);
    });
  }

  Future<void> _openGameUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar(
        'Erro',
        'Não foi possível abrir o link deste jogo.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final detail = controller.gameDetail.value;
          return Text(detail?.title ?? widget.initialTitle ?? 'Detalhes');
        }),
        actions: [
          Obx(() {
            final detail = controller.gameDetail.value;
            if (detail == null) return const SizedBox.shrink();

            final isFav = controller.isFavorite(detail.id);
            return IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.redAccent : null,
              ),
              tooltip: isFav
                  ? 'Remover dos favoritos'
                  : 'Adicionar aos favoritos',
              onPressed: () => controller.toggleFavorite(detail.toGameModel()),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingDetail.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.detailError.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    controller.detailError.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => controller.fetchGameDetail(
                      widget.gameId,
                      forceRefresh: true,
                    ),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        final detail = controller.gameDetail.value;
        if (detail == null) {
          return const Center(child: Text('Jogo não encontrado.'));
        }

        final isFav = controller.isFavorite(detail.id);
        final req = detail.minimumSystemRequirements;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        detail.displayThumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.network(
                            detail.backupThumbnail,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade900,
                                child: const Center(
                                  child: Icon(Icons.videogame_asset, size: 64),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    detail.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.category, size: 18),
                        label: Text(detail.genre),
                      ),
                      Chip(
                        avatar: const Icon(Icons.devices, size: 18),
                        label: Text(detail.platform),
                      ),
                      if (detail.status.isNotEmpty)
                        Chip(
                          avatar: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: Text(detail.status),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Sobre o jogo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    detail.description.isEmpty
                        ? 'Descrição não disponível.'
                        : detail.description,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.grey.shade300,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _infoRow('Desenvolvedora', detail.developer),
                          const Divider(),
                          _infoRow('Publicadora', detail.publisher),
                          const Divider(),
                          _infoRow('Lançamento', detail.releaseDate),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Requisitos mínimos de sistema',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _buildRequirementsCard(req),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () => _openGameUrl(detail.gameUrl),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text(
                              'Jogar Agora',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              controller.toggleFavorite(detail.toGameModel()),
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.redAccent : null,
                          ),
                          label: Text(isFav ? 'Favoritado' : 'Favoritar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRequirementsCard(MinimumSystemRequirements? req) {
    if (req == null || !req.hasAnyInfo) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.grey.shade400),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Requisitos mínimos não informados pela API para este jogo.',
                  style: TextStyle(color: Colors.grey.shade300),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoRow('Sistema Operacional', req.os ?? ''),
            const Divider(),
            _infoRow('Processador', req.processor ?? ''),
            const Divider(),
            _infoRow('Memória', req.memory ?? ''),
            const Divider(),
            _infoRow('Placa de vídeo', req.graphics ?? ''),
            const Divider(),
            _infoRow('Armazenamento', req.storage ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    final cleaned = value.trim();
    final display = (cleaned.isEmpty || cleaned == '?')
        ? 'Não informado'
        : cleaned;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade400)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              display,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
