import 'package:bookborrow/providers/peminjaman_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import 'package:intl/intl.dart'; 
import '../../models/book_model.dart';
import '../../providers/auth_provider.dart';
import '../../core/utils/error_handler.dart';
import '../../core/widgets/loading_button.dart';
import '../buku/buku_update_screen.dart';

class BukuDetailScreen extends StatefulWidget {
  final BookModel book;

  const BukuDetailScreen({super.key, required this.book});

  @override
  State<BukuDetailScreen> createState() => _BukuDetailScreenState();
}

class _BukuDetailScreenState extends State<BukuDetailScreen> {
  bool _isLoading = false;

  Future<void> _handleBorrow() async {
    final authProvider = context.read<AuthProvider>();
    final peminjamanProvider = context.read<PeminjamanProvider>();

    setState(() => _isLoading = true);

    try {
      await peminjamanProvider.pinjamBuku(
        userId: authProvider.user!.uid,
        userName:
            authProvider.userModel?.name ??
            authProvider.user?.displayName ??
            authProvider.user?.email?.split('@')[0] ??
            'User',
        bookId: widget.book.id,
      );

      if (mounted) {
        ErrorHandler.showSuccess(
          context,
          'Buku berhasil dipinjam! 🎉\nJatuh tempo: 14 hari dari sekarang',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, e);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        backgroundColor: AppTheme.primaryGreen,
        actions: isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BukuUpdateScreen(book: widget.book),
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.paleGreen, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // COVER IMAGE
              Container(
                width: double.infinity,
                height: 280,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryGreen, AppTheme.darkGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child:
                    (widget.book.coverUrl != null &&
                        widget.book.coverUrl!.isNotEmpty)
                    ? Image.network(
                        widget.book.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildDefaultCover(),
                      )
                    : _buildDefaultCover(),
              ),

              // CONTENT
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // STATUS BADGE
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: widget.book.available
                            ? AppTheme.mintGreen
                            : const Color(0xFFFFE5E5),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.book.available
                                ? Icons.check_circle
                                : Icons.cancel,
                            size: 18,
                            color: widget.book.available
                                ? AppTheme.darkGreen
                                : AppTheme.errorRed,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.book.available
                                ? 'Tersedia'
                                : 'Sedang Dipinjam',
                            style: TextStyle(
                              color: widget.book.available
                                  ? AppTheme.darkGreen
                                  : AppTheme.errorRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // TITLE
                    Text(
                      widget.book.title,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // AUTHOR
                    Row(
                      children: [
                        const Icon(
                          Icons.person,
                          size: 20,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.book.author,
                            style: const TextStyle(
                              fontSize: 18,
                              color: AppTheme.greyText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // ISBN
                    Row(
                      children: [
                        const Icon(
                          Icons.tag,
                          size: 20,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ISBN: ${widget.book.isbn}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.greyText,
                          ),
                        ),
                      ],
                    ),

                    // DESCRIPTION
                    if (widget.book.description != null &&
                        widget.book.description!.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.lightGreen),
                        ),
                        child: Text(
                          widget.book.description!,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppTheme.darkText,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // BORROW BUTTON
                    if (!isAdmin && widget.book.available)
                      LoadingButton(
                        isLoading: _isLoading,
                        onPressed: _handleBorrow,
                        text: 'Pinjam Buku (14 Hari)',
                        icon: Icons.bookmark_add,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultCover() {
    return const Center(
      child: Icon(Icons.menu_book_rounded, size: 100, color: Colors.white),
    );
  }
}