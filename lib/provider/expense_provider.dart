import 'package:expense_manager/models/expense_category_model.dart';
import 'package:expense_manager/models/expense_model.dart';
import 'package:expense_manager/models/tag_model.dart';
import 'package:expense_manager/services/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:convert';
import 'package:collection/collection.dart';

enum SortType { dateAsc, dateDesc, amountAsc, amountDesc, category }

class ExpenseProvider with ChangeNotifier {
  final LocalStorage storage;
  // List of expenses
  List<Expense> _expenses = [];
  // List of categories
  final List<ExpenseCategory> _categories = [
    ExpenseCategory(id: '1', name: 'Food', isDefault: true),
    ExpenseCategory(id: '2', name: 'Transport', isDefault: true),
    ExpenseCategory(id: '3', name: 'Entertainment', isDefault: true),
    ExpenseCategory(id: '4', name: 'Office', isDefault: true),
    ExpenseCategory(id: '5', name: 'Gym', isDefault: true),
  ];
  // List of tags
  final List<Tag> _tags = [
    Tag(id: '1', name: 'Breakfast'),
    Tag(id: '2', name: 'Lunch'),
    Tag(id: '3', name: 'Dinner'),
    Tag(id: '4', name: 'Treat'),
    Tag(id: '5', name: 'Cafe'),
    Tag(id: '6', name: 'Restaurant'),
    Tag(id: '7', name: 'Train'),
    Tag(id: '8', name: 'Vacation'),
    Tag(id: '9', name: 'Birthday'),
    Tag(id: '10', name: 'Diet'),
    Tag(id: '11', name: 'MovieNight'),
    Tag(id: '12', name: 'Tech'),
    Tag(id: '13', name: 'CarStuff'),
    Tag(id: '14', name: 'SelfCare'),
    Tag(id: '15', name: 'Streaming'),
  ];

  // Filter and Sort State
  SortType _sortBy = SortType.dateDesc;
  String? _filterCategoryId;
  DateTimeRange? _filterDateRange;
  String _searchQuery = '';

  // Currency State
  final CurrencyService _currencyService = CurrencyService();
  String _selectedCurrency = 'INR';
  Map<String, double> _exchangeRates = {'INR': 1.0, 'USD': 0.012, 'CAD': 0.016};
  bool _isLoadingRates = false;
  // Getters
  List<Expense> get expenses => _expenses;
  List<ExpenseCategory> get categories => _categories;
  List<Tag> get tags => _tags;

  SortType get sortBy => _sortBy;
  String? get filterCategoryId => _filterCategoryId;
  DateTimeRange? get filterDateRange => _filterDateRange;
  String get searchQuery => _searchQuery;

  String get selectedCurrency => _selectedCurrency;
  bool get isLoadingRates => _isLoadingRates;
  Map<String, double> get exchangeRates => _exchangeRates;

  double convertAmount(double amount, String from, String to) {
    if (_exchangeRates.isEmpty) return amount;
    // Base is usually USD or INR depending on API. For simplicity, assume rates are relative to base.
    // If base is INR, and we want to convert from INR to USD: amount * rate_usd
    // This depends on how the API returns rates. Exchangerate-api returns rates relative to base.
    return amount * (_exchangeRates[to] ?? 1.0);
  }

  Future<void> updateSelectedCurrency(String currency) async {
    _selectedCurrency = currency;
    _isLoadingRates = true;
    notifyListeners();
    try {
      // For this API, we fetch rates relative to the new base currency
      _exchangeRates = await _currencyService.fetchExchangeRates(currency);
    } catch (e) {
      debugPrint('Error fetching rates: $e');
    } finally {
      _isLoadingRates = false;
      notifyListeners();
    }
  }

  List<Expense> get filteredExpenses {
    List<Expense> filtered = _expenses.where((expense) {
      // Category Filter
      if (_filterCategoryId != null &&
          expense.categoryId != _filterCategoryId) {
        return false;
      }
      // Date Range Filter
      if (_filterDateRange != null) {
        if (expense.date.isBefore(_filterDateRange!.start) ||
            expense.date.isAfter(_filterDateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      // Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return expense.payee.toLowerCase().contains(query) ||
            expense.note.toLowerCase().contains(query) ||
            expense.tag.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    // Sorting
    switch (_sortBy) {
      case SortType.dateAsc:
        filtered.sort((a, b) => a.date.compareTo(b.date));
        break;
      case SortType.dateDesc:
        filtered.sort((a, b) => b.date.compareTo(a.date));
        break;
      case SortType.amountAsc:
        filtered.sort((a, b) => a.amount.compareTo(b.amount));
        break;
      case SortType.amountDesc:
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case SortType.category:
        filtered.sort((a, b) {
          final catA = _categories.firstWhereOrNull((c) => c.id == a.categoryId)?.name ?? '';
          final catB = _categories.firstWhereOrNull((c) => c.id == b.categoryId)?.name ?? '';
          return catA.compareTo(catB);
        });
        break;
    }
    return filtered;
  }

  // Setters for Filter and Sort
  void setSortBy(SortType sortType) {
    _sortBy = sortType;
    notifyListeners();
  }

  void setFilterCategoryId(String? categoryId) {
    _filterCategoryId = categoryId;
    notifyListeners();
  }

  void setFilterDateRange(DateTimeRange? dateRange) {
    _filterDateRange = dateRange;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _filterCategoryId = null;
    _filterDateRange = null;
    _searchQuery = '';
    _sortBy = SortType.dateDesc;
    notifyListeners();
  }
  ExpenseProvider(this.storage) {
    _loadExpensesFromStorage();
  }
  void _loadExpensesFromStorage() {
    var storedExpenses = storage.getItem('expenses');
    if (storedExpenses != null) {
      final List<dynamic> decoded = jsonDecode(storedExpenses as String);
      _expenses = decoded
          .map((item) => Expense.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      notifyListeners();
    }
  }

  void _saveExpensesToStorage() {
    storage.setItem(
      'expenses',
      jsonEncode(_expenses.map((e) => e.toJson()).toList()),
    );
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    _saveExpensesToStorage();
    notifyListeners();
  }

  void addOrUpdateExpense(Expense expense) {
    int index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      // Update existing expense
      _expenses[index] = expense;
    } else {
      // Add new expense
      _expenses.add(expense);
    }
    _saveExpensesToStorage(); // Save the updated list to local storage
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    _saveExpensesToStorage();
    notifyListeners();
  }

  void addCategory(ExpenseCategory category) {
    if (!_categories.any((cat) => cat.name == category.name)) {
      _categories.add(category);
      notifyListeners();
    }
  }

  void deleteCategory(String id) {
    _categories.removeWhere((category) => category.id == id);
    notifyListeners();
  }

  void addTag(Tag tag) {
    if (!_tags.any((t) => t.name == tag.name)) {
      _tags.add(tag);
      notifyListeners();
    }
  }

  void deleteTag(String id) {
    _tags.removeWhere((tag) => tag.id == id);
    notifyListeners();
  }
}
