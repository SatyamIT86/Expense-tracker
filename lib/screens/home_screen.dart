import 'package:expense_manager/models/expense_category_model.dart';
import 'package:expense_manager/models/expense_model.dart';
import 'package:expense_manager/provider/expense_provider.dart';
import 'package:expense_manager/screens/addexpense_screen.dart';
import 'package:expense_manager/screens/statistics_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(context, provider),
      drawer: _buildDrawer(context),
      body: Column(
        children: [
          _buildSummaryCard(provider),
          _buildFilterBar(provider),
          Expanded(child: _buildExpenseList(context, provider)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
        ),
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Expense", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ).animate().scale(delay: 400.ms, duration: 400.ms, curve: Curves.easeOutBack),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ExpenseProvider provider) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.black,
      title: const Text("Expense Manager", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
      actions: [
        IconButton(
          icon: const FaIcon(FontAwesomeIcons.chartPie, size: 20),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const StatisticsScreen()),
          ),
        ),
        _buildCurrencyPicker(provider),
      ],
    );
  }

  Widget _buildCurrencyPicker(ExpenseProvider provider) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.currency_exchange, size: 20),
      onSelected: (currency) => provider.updateSelectedCurrency(currency),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'INR', child: Text('INR (₹)')),
        const PopupMenuItem(value: 'USD', child: Text('USD (\$)')),
        const PopupMenuItem(value: 'CAD', child: Text('CAD (C\$)')),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white, size: 30),
                ),
                SizedBox(height: 12),
                Text('Welcome Back!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categories'),
            onTap: () => Navigator.pushNamed(context, '/manage_categories'),
          ),
          ListTile(
            leading: const Icon(Icons.tag_outlined),
            title: const Text('Tags'),
            onTap: () => Navigator.pushNamed(context, '/manage_tags'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(ExpenseProvider provider) {
    final total = provider.expenses.fold(0.0, (sum, e) => sum + e.amount);
    final currency = provider.selectedCurrency;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Total Expenses", style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                "$currency ${total.toStringAsFixed(2)}",
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              if (provider.isLoadingRates)
                const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildFilterBar(ExpenseProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => provider.setSearchQuery(v),
            decoration: InputDecoration(
              hintText: "Search expenses...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: "Sort",
                  icon: Icons.sort,
                  onTap: () => _showSortDialog(provider),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: provider.filterCategoryId == null ? "Category" : provider.categories.firstWhere((c) => c.id == provider.filterCategoryId).name,
                  icon: Icons.category_outlined,
                  onTap: () => _showCategoryFilterDialog(provider),
                  isActive: provider.filterCategoryId != null,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: provider.filterDateRange == null ? "Date Range" : "Custom Range",
                  icon: Icons.date_range_outlined,
                  onTap: () => _showDateRangePicker(provider),
                  isActive: provider.filterDateRange != null,
                ),
                if (provider.filterCategoryId != null || provider.filterDateRange != null || provider.searchQuery.isNotEmpty)
                  IconButton(onPressed: () => provider.clearFilters(), icon: const Icon(Icons.clear_all, color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({required String label, required IconData icon, required VoidCallback onTap, bool isActive = false}) {
    return ActionChip(
      onPressed: onTap,
      avatar: Icon(icon, size: 16, color: isActive ? Colors.white : Colors.black54),
      label: Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.black87)),
      backgroundColor: isActive ? const Color(0xFF6366F1) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide.none,
    );
  }

  Widget _buildExpenseList(BuildContext context, ExpenseProvider provider) {
    final expenses = provider.filteredExpenses;

    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text("No expenses found", style: TextStyle(color: Colors.grey[500], fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        final category = provider.categories.firstWhere((c) => c.id == expense.categoryId, orElse: () => provider.categories.first);

        return Dismissible(
          key: Key(expense.id),
          direction: DismissDirection.endToStart,
          onDismissed: (direction) => provider.removeExpense(expense.id),
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.shopping_bag_outlined, color: const Color(0xFF6366F1)),
              ),
              title: Text(expense.payee, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text("${DateFormat('MMM dd, yyyy').format(expense.date)} • ${category.name}"),
                  if (expense.tag.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)),
                      child: Text(expense.tag, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                    ),
                  ],
                ],
              ),
              trailing: Text(
                "${provider.selectedCurrency} ${expense.amount.toStringAsFixed(2)}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1F2937)),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddExpenseScreen(initialExpense: expense)),
              ),
            ),
          ).animate().fadeIn(delay: (index * 50).ms, duration: 400.ms).slideX(begin: 0.1, end: 0),
        );
      },
    );
  }

  void _showSortDialog(ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Sort By", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            _buildSortOption(provider, SortType.dateDesc, "Newest First", Icons.calendar_month),
            _buildSortOption(provider, SortType.dateAsc, "Oldest First", Icons.calendar_month_outlined),
            _buildSortOption(provider, SortType.amountDesc, "Highest Amount", Icons.arrow_upward),
            _buildSortOption(provider, SortType.amountAsc, "Lowest Amount", Icons.arrow_downward),
            _buildSortOption(provider, SortType.category, "Category", Icons.category),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(ExpenseProvider provider, SortType type, String label, IconData icon) {
    final isSelected = provider.sortBy == type;
    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFF6366F1) : Colors.black54),
      title: Text(label, style: TextStyle(color: isSelected ? const Color(0xFF6366F1) : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF6366F1)) : null,
      onTap: () {
        provider.setSortBy(type);
        Navigator.pop(context);
      },
    );
  }

  void _showCategoryFilterDialog(ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Filter by Category", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            ListTile(
              title: const Text("All Categories"),
              onTap: () {
                provider.setFilterCategoryId(null);
                Navigator.pop(context);
              },
            ),
            ...provider.categories.map((c) => ListTile(
              title: Text(c.name),
              trailing: provider.filterCategoryId == c.id ? const Icon(Icons.check, color: Color(0xFF6366F1)) : null,
              onTap: () {
                provider.setFilterCategoryId(c.id);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  Future<void> _showDateRangePicker(ExpenseProvider provider) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: provider.filterDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF6366F1)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      provider.setFilterDateRange(picked);
    }
  }
}
