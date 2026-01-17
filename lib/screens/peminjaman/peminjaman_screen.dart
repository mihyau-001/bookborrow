import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/peminjaman_provider.dart';
import '../../models/borrow_model.dart';
import '../../core/utils/error_handler.dart';
import '../../core/widgets/custom_card.dart';

class PeminjamanScreen extends StatelessWidget {
  const PeminjamanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final peminjamanProvider = context.watch<PeminjamanProvider>();
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.paleGreen,
      body: StreamBuilder<List<BorrowModel>>(
        stream: isAdmin
            ? peminjamanProvider.getAllPeminjaman()
            : peminjamanProvider.getUserPeminjaman(authProvider.user!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                  const SizedBox(height: 16),
                  Text('Terjadi kesalahan: ${snapshot.error}'),
                ],
              ),
            );
          }

          final borrows =
              snapshot.data?.where((b) => b.status == 'active').toList() ?? [];

          if (borrows.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_outline,
                    size: 80,
                    color: AppTheme.lightGreen,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada peminjaman aktif',
                    style: TextStyle(fontSize: 18, color: AppTheme.greyText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pinjam buku dari katalog!',
                    style: TextStyle(color: AppTheme.greyText),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: borrows.length,
            itemBuilder: (context, index) {
              return _BorrowCard(borrow: borrows[index], isAdmin: isAdmin);
            },
          );
        },
      ),
    );
  }
}

class _BorrowCard extends StatefulWidget {
  final BorrowModel borrow;
  final bool isAdmin;

  const _BorrowCard({required this.borrow, required this.isAdmin});

  @override
  State<_BorrowCard> createState() => _BorrowCardState();
}

class _BorrowCardState extends State<_BorrowCard> {
  bool _isLoading = false;

  Future<void> _handleReturn() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.assignment_return, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Kembalikan Buku'),
          ],
        ),
        content: Text(
          'Yakin ingin mengembalikan buku "${widget.borrow.bookTitle}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: TextStyle(color: AppTheme.greyText)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
            ),
            child: const Text('Kembalikan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final peminjamanProvider = context.read<PeminjamanProvider>();
      await peminjamanProvider.kembalikanBuku(
        widget.borrow.id,
        widget.borrow.bookId,
      );

      if (mounted) {
        ErrorHandler.showSuccess(context, 'Buku berhasil dikembalikan! ✅');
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

  Color _getStatusColor() {
    if (widget.borrow.isTerlambat) return AppTheme.errorRed;
    if (widget.borrow.sisaHari <= 3) return AppTheme.warningYellow;
    return AppTheme.primaryGreen;
  }

  String _getStatusText() {
    if (widget.borrow.isTerlambat) {
      final daysLate = -widget.borrow.sisaHari;
      return 'Terlambat $daysLate hari! ⚠️';
    }
    if (widget.borrow.sisaHari == 0) return 'Jatuh tempo hari ini! ⏰';
    if (widget.borrow.sisaHari == 1) return 'Jatuh tempo besok! ⏱️';
    return 'Sisa ${widget.borrow.sisaHari} hari';
  }

  IconData _getStatusIcon() {
    if (widget.borrow.isTerlambat) return Icons.error;
    if (widget.borrow.sisaHari <= 3) return Icons.warning;
    return Icons.schedule;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    final statusText = _getStatusText();
    final statusIcon = _getStatusIcon();

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.borrow.bookTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.darkText,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.isAdmin) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.person,
                            size: 14,
                            color: AppTheme.greyText,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.borrow.userName,
                              style: const TextStyle(
                                color: AppTheme.greyText,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withOpacity(0.3), width: 2),
            ),
            child: Row(
              children: [
                Icon(statusIcon, color: statusColor, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jatuh tempo: ${widget.borrow.formatTanggal(widget.borrow.tanggalKembali)}',
                        style: const TextStyle(
                          color: AppTheme.greyText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 14,
                color: AppTheme.greyText,
              ),
              const SizedBox(width: 6),
              Text(
                'Dipinjam: ${DateFormat('dd MMM yyyy').format(widget.borrow.tanggalKembali)}',
                style: const TextStyle(fontSize: 13, color: AppTheme.greyText),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _handleReturn,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.assignment_return),
              label: Text(_isLoading ? 'Memproses...' : 'Kembalikan Buku'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}