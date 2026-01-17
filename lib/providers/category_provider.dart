import 'package:bookborrow/kategori/category_model.dart';
import 'package:flutter/material.dart';

class CategoryProvider with ChangeNotifier {
  String _selectedCategoryId = 'all';

  String get selectedCategoryId => _selectedCategoryId;

  CategoryModel get selectedCategory {
    return BookCategories.getById(_selectedCategoryId);
  }

  List<CategoryModel> get allCategories => BookCategories.all;

  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void reset() {
    _selectedCategoryId = 'all';
    notifyListeners();
  }
}