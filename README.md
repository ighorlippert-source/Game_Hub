# game_hub

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Aplicação Flutter Web desenvolvida para listar, filtrar, pesquisar, favoritar e consultar detalhes de jogos gratuitos (Free-to-Play), consumindo a API pública **FreeToGame**.

- **Nome:** Ighor Rosetto Lippert
- **Turma:** ADS
- **Aplicação publicada (GitHub Pages):** https://ighorlippert-source.github.io/Game_Hub/

## Funcionalidades

- Listagem responsiva de jogos gratuitos em grade
- Busca local pelo nome do jogo
- Filtro rápido por categoria e modal combinado de filtros (plataforma, categoria e ordenação)
- Tela de detalhes com descrição completa, desenvolvedora, publicadora, data de lançamento, requisitos mínimos de sistema e link externo para jogar
- Sistema de favoritos com contador e persistência local (`shared_preferences`)
- Tratamento de estados de carregamento, erro (com recarregamento forçado) e lista vazia

## Tecnologias Utilizadas

- Flutter & Dart
- GetX (`get`) para gerenciamento de estado e navegação
- `http` para consumo da API REST
- `shared_preferences` para persistência local dos favoritos
- `url_launcher` para abertura de links externos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado
- Navegador Google Chrome

1. Clone o repositório:
   ```bash
   git clone [https://github.com/ighorlippert-source/Game_Hub.git](https://github.com/ighorlippert-source/Game_Hub.git)
   cd Game_Hub
