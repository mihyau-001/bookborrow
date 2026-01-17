import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/theme.dart';
import '../../../../models/favorite_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/favorite_provider.dart';

class FavoritScreen extends StatelessWidget {
  const FavoritScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();

    return Scaffold(
      backgroundColor: AppTheme.paleGreen,
      appBar: AppBar(
        title: const Text('Buku Favorit'),
        backgroundColor: AppTheme.primaryGreen,
      ),
      body: StreamBuilder<List<FavoriteModel>>(
        stream: favoriteProvider.getUserFavorites(authProvider.user!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final favorites = snapshot.data ?? [];

          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: AppTheme.greyText,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada buku favorit',
                    style: TextStyle(fontSize: 16, color: AppTheme.greyText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan buku ke favorit dari katalog',
                    style: TextStyle(fontSize: 14, color: AppTheme.greyText),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final fav = favorites[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppTheme.lightGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppTheme.darkGreen,
                    ),
                  ),
                  title: Text(
                    fav.bookTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(fav.bookAuthor),
                      const SizedBox(height: 2),
                      Text(
                        'ISBN: ${fav.bookIsbn}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.greyText,
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () async {
                      await favoriteProvider.toggleFavorite(
                        userId: authProvider.user!.uid,
                        bookId: fav.bookId,
                        bookTitle: fav.bookTitle,
                        bookAuthor: fav.bookAuthor,
                        bookIsbn: fav.bookIsbn,
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Dihapus dari favorit'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}