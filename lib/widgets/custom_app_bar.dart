import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../screens/favorites_screen.dart';
import '../screens/recommendations_screen.dart';
import '../providers/auth_provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showFavorites;
  final bool showRecommendations;
  final bool showLogout;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showFavorites = false,
    this.showRecommendations = false,
    this.showLogout = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        // Recomendaçoes
        if (showRecommendations)
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Recomendadas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RecommendationsScreen(),
                ),
              );
            },
          ),
        // Fav
        if (showFavorites)
          IconButton(
            icon: Consumer<FavoritesProvider>(
              builder: (context, favorites, child) {
                return Badge(
                  label: Text('${favorites.count}'),
                  isLabelVisible: favorites.count > 0,
                  child: const Icon(Icons.favorite),
                );
              },
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
          ),
        // Logout
        const SizedBox(width: 8),
                if (showLogout)
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
      ],
    );
  }
}
