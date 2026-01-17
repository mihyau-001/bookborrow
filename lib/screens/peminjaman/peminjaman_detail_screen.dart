import 'package:bookborrow/models/book_model.dart';
import 'package:bookborrow/providers/peminjaman_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../core/utils/error_handler.dart';
import '../../core/widgets/loading_button.dart';

class BukuDetailScreen extends StatefulWidget {
  final BookModel book;

  const BukuDetailScreen({
    super.key,
    required this.book,
  });

  @override
  State<BukuDetailScreen> createState() => _BukuDetailScreenState();
}

class _BukuDetailScreenState extends State<BukuDetailScreen> {
  bool _isLoading = false;

  Future<void> _handleBorrowBook() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final peminjamanProvider = context.read<PeminjamanProvider>();

      await peminjamanProvider.pinjamBuku(
        userId: authProvider.user!.uid,
        userName: authProvider.userModel!.name,
        bookId: widget.book.id,
      );

      if (mounted) {
        ErrorHandler.showSuccess(context, 'Buku berhasil dipinjam! 🎉');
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
    final authProvider = Provider.of<AuthProvider>(context);
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        children: [
          // Header
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.book.available
                    ? [Colors.blue[600]!, Colors.blue[400]!]
                    : [Colors.grey[600]!, Colors.grey[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.book_rounded,
                size: 120,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              child: Transform.translate(
                offset: const Offset(0, -30),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Badge
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: widget.book.available
                                  ? Colors.green[50]
                                  : Colors.red[50],
                              borderRadius: BorderRadius.circular(20),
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
                                      ? Colors.green[700]
                                      : Colors.red[700],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.book.available
                                      ? 'Tersedia'
                                      : 'Sedang Dipinjam',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: widget.book.available
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        Text(
                          widget.book.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Author
                        Row(
                          children: [
                            Icon(Icons.person_outline, 
                              size: 20, 
                              color: Colors.grey[600]
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.book.author,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ISBN
                        _buildInfoCard(
                          'ISBN',
                          widget.book.isbn,
                          Icons.tag_rounded,
                          Colors.blue,
                        ),
                        const SizedBox(height: 12),

                        // Created Date
                        _buildInfoCard(
                          'Ditambahkan',
                          dateFormat.format(widget.book.createdAt.toDate()),
                          Icons.calendar_today_rounded,
                          Colors.green,
                        ),

                        // Description
                        if (widget.book.description != null &&
                            widget.book.description!.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          const Text(
                            'Deskripsi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.book.description!,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[700],
                              height: 1.6,
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        // Borrow Button
                        if (!authProvider.isAdmin && widget.book.available)
                          LoadingButton(
                            isLoading: _isLoading,
                            onPressed: _handleBorrowBook,
                            text: 'Pinjam Buku Ini',
                            backgroundColor: Colors.blue[600],
                            textColor: Colors.white,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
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