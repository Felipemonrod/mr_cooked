# Mr Cooked

Aplicativo Flutter para descobrir receitas: arraste o card para a direita para favoritar ou para a esquerda para rejeitar, e o app recomenda receitas da categoria que você mais curte.

Trabalho final da disciplina **Desenvolvimento para Dispositivos Móveis** — IF Goiano, prof. Marcel Melo.
Aluno: Felipe Montalvão Rodrigues.

## Funcionalidades
- Login e cadastro local (senha com hash SHA-256, sessão lembrada)
- Feed de receitas da API com swipe (favoritar / rejeitar)
- Filtro por categoria
- Detalhes da receita (ingredientes e modo de preparo)
- Receitas salvas por usuário
- Recomendações pela categoria mais favoritada

## Tecnologias
- [TheMealDB](https://www.themealdb.com/api.php) — API de receitas
- `provider` — gerência de estado
- `sqflite` — banco local (usuários, favoritos, rejeitadas)
- `shared_preferences` — sessão do usuário
- `http`, `crypto`

## Estrutura
```
lib/
  models/        Meal, User
  services/      chamadas HTTP à API
  helpers/       regras do app (feed, recomendações, login)
  persistencia/  banco SQLite
  providers/     AuthProvider, FavoritesProvider
  screens/       telas
  widgets/       componentes reutilizáveis
```

## Como executar
```bash
flutter pub get
flutter run
```
