class CategoryModel {
  final String id;
  final String name;
  final String icon;

  CategoryModel({required this.id, required this.name, required this.icon});
}

// Kategori default yang tersedia
class BookCategories {
  static final List<CategoryModel> all = [
    CategoryModel(id: 'all', name: 'Semua', icon: '📚'),
    CategoryModel(id: 'fiction', name: 'Fiksi', icon: '📖'),
    CategoryModel(id: 'non-fiction', name: 'Non-Fiksi', icon: '📕'),
    CategoryModel(id: 'technology', name: 'Teknologi', icon: '💻'),
    CategoryModel(id: 'science', name: 'Sains', icon: '🔬'),
    CategoryModel(id: 'history', name: 'Sejarah', icon: '🏛️'),
    CategoryModel(id: 'biography', name: 'Biografi', icon: '👤'),
    CategoryModel(id: 'education', name: 'Pendidikan', icon: '🎓'),
    CategoryModel(id: 'novel', name: 'Novel', icon: '📚'),
    CategoryModel(id: 'comic', name: 'Komik', icon: '🎨'),
    CategoryModel(id: 'religion', name: 'Agama', icon: '🕌'),
    CategoryModel(id: 'other', name: 'Lainnya', icon: '📙'),
  ];

  static CategoryModel getById(String id) {
    return all.firstWhere(
      (cat) => cat.id == id,
      orElse: () => all.last, // Return 'Lainnya' if not found
    );
  }

  static String getIconById(String id) {
    return getById(id).icon;
  }

  static String getNameById(String id) {
    return getById(id).name;
  }
}