import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buku_provider.dart';
import '../../providers/peminjaman_provider.dart';
import '../../core/utils/error_handler.dart';
import '../auth/welcome_screen.dart';
import '../buku/buku_screen.dart';
import '../buku/buku_add_screen.dart';
import '../peminjaman/peminjaman_screen.dart';
import '../peminjaman/riwayat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  int _notificationCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user == null) return;

    final peminjamanProvider = context.read<PeminjamanProvider>();

    try {
      final borrows = await peminjamanProvider
          .getUserPeminjaman(authProvider.user!.uid)
          .first;

      final urgentBorrows = borrows.where((borrow) {
        if (borrow.status != 'active') return false;
        final daysLeft = borrow.sisaHari;
        return daysLeft <= 3 && daysLeft >= 0;
      }).length;

      if (mounted) {
        setState(() {
          _notificationCount = urgentBorrows;
        });
      }
    } catch (e) {
      print('Error loading notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isAdmin = authProvider.isAdmin;

    final List<Widget> screens = [
      const BukuScreen(),
      const PeminjamanScreen(),
      const RiwayatScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.menu_book_rounded, size: 28),
            SizedBox(width: 8),
            Text('BookBorrow'),
          ],
        ),
        actions: [
          if (isAdmin)
            Container(
              margin: EdgeInsets.only(right: 8),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accentOrange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.admin_panel_settings, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Admin',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

          IconButton(
            icon: Icon(Icons.logout_rounded),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Row(
                    children: [
                      Icon(Icons.logout, color: AppTheme.errorRed),
                      SizedBox(width: 8),
                      Text('Logout'),
                    ],
                  ),
                  content: Text('Yakin ingin keluar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(
                        'Batal',
                        style: TextStyle(color: AppTheme.greyText),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.errorRed,
                      ),
                      child: Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm == true && mounted) {
                try {
                  await authProvider.signOut();
                  if (mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (route) => false,
                    );
                    ErrorHandler.showSuccess(context, 'Logout berhasil! 👋');
                  }
                } catch (e) {
                  if (mounted) {
                    ErrorHandler.showError(context, e);
                  }
                }
              }
            },
          ),
        ],
      ),

      // ✅ FIX: Gak pakai Column lagi, langsung IndexedStack
      body: IndexedStack(index: _currentIndex, children: screens),

      floatingActionButton: (_currentIndex == 0 && isAdmin)
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BukuAddScreen()),
                );
                if (mounted) {
                  context.read<BukuProvider>().loadBooks();
                }
              },
              backgroundColor: AppTheme.primaryGreen,
              icon: Icon(Icons.add_rounded),
              label: Text(
                'Tambah Buku',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.white,
          indicatorColor: AppTheme.mintGreen,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.book_outlined),
              selectedIcon: Icon(Icons.book, color: AppTheme.primaryGreen),
              label: 'Katalog',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: _notificationCount > 0,
                label: Text('$_notificationCount'),
                child: Icon(Icons.bookmark_outline),
              ),
              selectedIcon: Badge(
                isLabelVisible: _notificationCount > 0,
                label: Text('$_notificationCount'),
                child: Icon(Icons.bookmark, color: AppTheme.primaryGreen),
              ),
              label: 'Peminjaman',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history, color: AppTheme.primaryGreen),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}