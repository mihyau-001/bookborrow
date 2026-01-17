import 'package:bookborrow/core/widgets/stats_card.dart';
import 'package:bookborrow/kategori/category_model.dart';
import 'package:bookborrow/screens/favorite/favorit_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/theme.dart';
import '../../models/book_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buku_provider.dart';
import '../../providers/peminjaman_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../services/book_service.dart';
import '../../core/utils/error_handler.dart';
import '../../widgets/stats_card.dart';
import 'buku_detail_screen.dart';
import 'buku_add_screen.dart';

class BukuScreen extends StatefulWidget {
  const BukuScreen({super.key});

  @override
  State<BukuScreen> createState() => _BukuScreenState();
}

class _BukuScreenState extends State<BukuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final BookService _bookService = BookService();
  String _searchQuery = '';
  bool _showAvailableOnly = false;
  String _selectedCategoryId = 'all';
  int _activeBorrowsCount = 0;
  int _favoriteCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final authProvider = context.read<AuthProvider>();
    final peminjamanProvider = context.read<PeminjamanProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();

    final count = await peminjamanProvider.getJumlahPeminjamanAktif(
      authProvider.user!.uid,
    );
    final favCount = await favoriteProvider.getFavoriteCount(
      authProvider.user!.uid,
    );
    await favoriteProvider.loadFavorites(authProvider.user!.uid);

    if (mounted) {
      setState(() {
        _activeBorrowsCount = count;
        _favoriteCount = favCount;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleBorrowBook(BuildContext context, BookModel book) async {
    final authProvider = context.read<AuthProvider>();
    final peminjamanProvider = context.read<PeminjamanProvider>();

    try {
      await peminjamanProvider.pinjamBuku(
        userId: authProvider.user!.uid,
        userName:
            authProvider.userModel?.name ??
            authProvider.user?.displayName ??
            authProvider.user?.email?.split('@')[0] ??
            'User',
        bookId: book.id,
      );

      if (mounted) {
        ErrorHandler.showSuccess(
          context,
          'Buku "${book.title}" berhasil dipinjam! 🎉',
        );
        _loadStats();
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, e);
      }
    }
  }

  Future<void> _handleToggleFavorite(BookModel book) async {
    final authProvider = context.read<AuthProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();

    try {
      await favoriteProvider.toggleFavorite(
        userId: authProvider.user!.uid,
        bookId: book.id,
        bookTitle: book.title,
        bookAuthor: book.author,
        bookIsbn: book.isbn,
      );

      if (mounted) {
        final isFav = favoriteProvider.isFavorite(book.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isFav ? '❤️ Ditambahkan ke favorit' : 'Dihapus dari favorit',
            ),
            duration: Duration(seconds: 2),
          ),
        );
        _loadStats();
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.paleGreen,
      appBar: AppBar(
        title: const Text('Katalog Buku'),
        backgroundColor: AppTheme.primaryGreen,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.category_outlined),
            tooltip: 'Filter Kategori',
            onSelected: (categoryId) {
              setState(() {
                _selectedCategoryId = categoryId;
              });
            },
            itemBuilder: (context) {
              return BookCategories.all.map((category) {
                final isSelected = _selectedCategoryId == category.id;
                return PopupMenuItem(
                  value: category.id,
                  child: Row(
                    children: [
                      Text(category.icon, style: TextStyle(fontSize: 20)),
                      SizedBox(width: 12),
                      Expanded(child: Text(category.name)),
                      if (isSelected)
                        Icon(
                          Icons.check,
                          color: AppTheme.primaryGreen,
                          size: 20,
                        ),
                    ],
                  ),
                );
              }).toList();
            },
          ),
          IconButton(
            icon: Icon(
              _showAvailableOnly ? Icons.filter_list : Icons.filter_list_off,
            ),
            onPressed: () {
              setState(() {
                _showAvailableOnly = !_showAvailableOnly;
              });
            },
            tooltip: _showAvailableOnly
                ? 'Tampilkan Semua Buku'
                : 'Tampilkan Hanya Tersedia',
          ),
        ],
      ),
      body: Column(
        children: [
          // 🆕 ADMIN DASHBOARD COMPACT
          if (isAdmin) AdminDashboardCompact(),

          // STATS DASHBOARD (STUDENT ONLY)
          if (!isAdmin) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  StatsCard(
                    icon: Icons.book_outlined,
                    title: 'Dipinjam',
                    value: '$_activeBorrowsCount/3',
                    color: _activeBorrowsCount >= 3 ? Colors.red : Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  StatsCard(
                    icon: Icons.favorite,
                    title: 'Favorit',
                    value: '$_favoriteCount',
                    color: Colors.pink,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FavoritScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.lightGreen),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari judul, penulis, atau ISBN...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppTheme.primaryGreen,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Active Filters
          if (_showAvailableOnly || _selectedCategoryId != 'all')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (_selectedCategoryId != 'all')
                      Chip(
                        avatar: Text(
                          BookCategories.getIconById(_selectedCategoryId),
                        ),
                        label: Text(
                          BookCategories.getNameById(_selectedCategoryId),
                        ),
                        deleteIcon: Icon(Icons.close, size: 18),
                        onDeleted: () {
                          setState(() => _selectedCategoryId = 'all');
                        },
                      ),
                    if (_selectedCategoryId != 'all' && _showAvailableOnly)
                      SizedBox(width: 8),
                    if (_showAvailableOnly)
                      Chip(
                        label: Text('Tersedia'),
                        deleteIcon: Icon(Icons.close, size: 18),
                        onDeleted: () {
                          setState(() => _showAvailableOnly = false);
                        },
                      ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Book List
          Expanded(
            child: StreamBuilder<List<BookModel>>(
              stream: _bookService.getBooks(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 64, color: Colors.red),
                        SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                      ],
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allBooks = snapshot.data ?? [];
                final books = _showAvailableOnly
                    ? allBooks.where((book) => book.available).toList()
                    : allBooks;

                final categoryFiltered = books.where((book) {
                  if (_selectedCategoryId == 'all') return true;
                  return book.category == _selectedCategoryId;
                }).toList();

                final filteredBooks = categoryFiltered.where((book) {
                  if (_searchQuery.isEmpty) return true;
                  return book.title.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                      book.author.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                      book.isbn.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      );
                }).toList();

                if (filteredBooks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 80,
                          color: AppTheme.greyText,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Tidak ada buku yang cocok'
                              : 'Belum ada buku tersedia',
                          style: TextStyle(
                            color: AppTheme.greyText,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, index) {
                    final book = filteredBooks[index];
                    return _buildBookCard(
                      context,
                      book,
                      isAdmin,
                      favoriteProvider,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(
    BuildContext context,
    BookModel book,
    bool isAdmin,
    FavoriteProvider favoriteProvider,
  ) {
    final isFavorite = favoriteProvider.isFavorite(book.id);
    final categoryIcon = BookCategories.getIconById(book.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BukuDetailScreen(book: book)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(categoryIcon, style: TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkText,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!isAdmin)
                          IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite
                                  ? Colors.red
                                  : AppTheme.greyText,
                            ),
                            onPressed: () => _handleToggleFavorite(book),
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: TextStyle(fontSize: 14, color: AppTheme.greyText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ISBN: ${book.isbn}',
                      style: TextStyle(fontSize: 12, color: AppTheme.greyText),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: book.available
                                ? AppTheme.mintGreen
                                : const Color(0xFFFFE5E5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            book.available ? 'Tersedia' : 'Dipinjam',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: book.available
                                  ? AppTheme.darkGreen
                                  : AppTheme.errorRed,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (!isAdmin && book.available)
                          ElevatedButton(
                            onPressed: () => _handleBorrowBook(context, book),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryGreen,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Pinjam',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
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
}

// 🆕 ADMIN DASHBOARD COMPACT WIDGET
class AdminDashboardCompact extends StatefulWidget {
  const AdminDashboardCompact({super.key});

  @override
  State<AdminDashboardCompact> createState() => _AdminDashboardCompactState();
}

class _AdminDashboardCompactState extends State<AdminDashboardCompact> {
  int _totalBooks = 0;
  int _borrowedBooks = 0;
  int _overdueBooks = 0;
  int _totalUsers = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final firestore = FirebaseFirestore.instance;

    try {
      final booksSnapshot = await firestore.collection('books').get();
      final totalBooks = booksSnapshot.docs.length;
      final borrowedBooks = booksSnapshot.docs
          .where((doc) => doc.data()['available'] == false)
          .length;

      final usersSnapshot = await firestore
          .collection('users')
          .where('role', isEqualTo: 'student')
          .get();
      final totalUsers = usersSnapshot.docs.length;

      final peminjamanSnapshot = await firestore
          .collection('peminjaman')
          .where('status', isEqualTo: 'active')
          .get();

      int overdueCount = 0;
      final now = DateTime.now();

      for (var doc in peminjamanSnapshot.docs) {
        final data = doc.data();
        if (data['tanggalKembali'] != null) {
          final dueDate = (data['tanggalKembali'] as Timestamp).toDate();
          if (now.isAfter(dueDate)) {
            overdueCount++;
          }
        }
      }

      if (mounted) {
        setState(() {
          _totalBooks = totalBooks;
          _borrowedBooks = borrowedBooks;
          _overdueBooks = overdueCount;
          _totalUsers = totalUsers;
        });
      }
    } catch (e) {
      print('❌ Error loading stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Dashboard Admin',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkText,
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(
                  Icons.refresh,
                  size: 20,
                  color: AppTheme.primaryGreen,
                ),
                onPressed: _loadStats,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _CompactStatCard(
                  icon: Icons.library_books,
                  value: '$_totalBooks',
                  label: 'Total',
                  color: Colors.blue,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _CompactStatCard(
                  icon: Icons.book_outlined,
                  value: '$_borrowedBooks',
                  label: 'Dipinjam',
                  color: Colors.orange,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _CompactStatCard(
                  icon: Icons.warning_amber_rounded,
                  value: '$_overdueBooks',
                  label: 'Terlambat',
                  color: _overdueBooks > 0 ? Colors.red : Colors.green,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _CompactStatCard(
                  icon: Icons.people,
                  value: '$_totalUsers',
                  label: 'User',
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _CompactStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: AppTheme.greyText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}