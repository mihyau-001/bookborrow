import 'package:bookborrow/providers/peminjaman_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../models/borrow_model.dart';
import '../../core/widgets/custom_card.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final peminjamanProvider = context.watch<PeminjamanProvider>();
    final isAdmin = authProvider.isAdmin;

    // Check if user is null
    if (authProvider.user == null) {
      return Scaffold(
        backgroundColor: AppTheme.paleGreen,
        body: Center(
          child: Text(
            'User tidak ditemukan',
            style: TextStyle(fontSize: 16, color: AppTheme.greyText),
          ),
        ),
      );
    }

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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Terjadi kesalahan: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.greyText),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Rebuild widget to retry
                      (context as Element).markNeedsBuild();
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final history = snapshot.data ?? [];

          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: AppTheme.lightGreen),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada riwayat',
                    style: TextStyle(fontSize: 18, color: AppTheme.greyText),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: history.length,
            itemBuilder: (context, index) {
              return _HistoryCard(borrow: history[index], isAdmin: isAdmin);
            },
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final BorrowModel borrow;
  final bool isAdmin;

  const _HistoryCard({required this.borrow, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final isActive = borrow.status == 'active';
    final isReturned = borrow.status == 'returned';

    Color statusColor = AppTheme.greyText;
    IconData statusIcon = Icons.info;
    String statusText = 'Unknown';

    if (isActive) {
      statusColor = AppTheme.primaryGreen;
      statusIcon = Icons.schedule;
      statusText = 'Sedang Dipinjam';
    } else if (isReturned) {
      statusColor = AppTheme.darkText;
      statusIcon = Icons.check_circle;
      statusText = 'Dikembalikan';
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      borrow.bookTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.darkText,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isAdmin) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 14,
                            color: AppTheme.greyText,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              borrow.userName,
                              style: TextStyle(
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: AppTheme.lightGrey),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InfoRow(
                  icon: Icons.calendar_today,
                  label: 'Dipinjam',
                  value: _formatDate(borrow.tanggalPinjam),
                ),
              ),
              if (isReturned && borrow.tanggalDikembalikan != null)
                Expanded(
                  child: _InfoRow(
                    icon: Icons.event_available,
                    label: 'Dikembalikan',
                    value: _formatDate(borrow.tanggalDikembalikan!),
                  ),
                ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.event,
              label: 'Jatuh Tempo',
              value: _formatDate(borrow.tanggalKembali),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      // Fallback if locale not initialized
      return DateFormat('dd MMM yyyy').format(date);
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.primaryGreen),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: AppTheme.greyText),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.darkText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}