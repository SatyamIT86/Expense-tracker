import 'package:expense_manager/models/expense_model.dart';
import 'package:expense_manager/provider/expense_provider.dart';
import 'package:expense_manager/screens/addcategorydialog_screen.dart';
import 'package:expense_manager/screens/addtagdialog_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? initialExpense;

  const AddExpenseScreen({Key? key, this.initialExpense}) : super(key: key);

  @override
  _AddExpenseScreenState createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late TextEditingController _amountController;
  late TextEditingController _payeeController;
  late TextEditingController _noteController;

  String? _selectedCategoryId;
  String? _selectedTag;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.initialExpense?.amount.toString() ?? '');
    _payeeController = TextEditingController(text: widget.initialExpense?.payee ?? '');
    _noteController = TextEditingController(text: widget.initialExpense?.note ?? '');
    _selectedDate = widget.initialExpense?.date ?? DateTime.now();
    _selectedCategoryId = widget.initialExpense?.categoryId;
    _selectedTag = widget.initialExpense?.tag;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        title: Text(widget.initialExpense == null ? 'Add Expense' : 'Edit Expense', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAmountField(provider),
            const SizedBox(height: 24),
            _buildTextField(_payeeController, 'Payee', Icons.person_outline),
            const SizedBox(height: 16),
            _buildTextField(_noteController, 'Note', Icons.notes_outlined),
            const SizedBox(height: 24),
            _buildSectionTitle('Details'),
            const SizedBox(height: 12),
            _buildDatePicker(),
            const SizedBox(height: 12),
            _buildCategorySelector(provider),
            const SizedBox(height: 12),
            _buildTagSelector(provider),
          ],
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            shadowColor: const Color(0xFF6366F1).withOpacity(0.4),
          ),
          onPressed: _saveExpense,
          child: const Text('Save Expense', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87));
  }

  Widget _buildAmountField(ExpenseProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Amount", style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(provider.selectedCurrency, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF6366F1))),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(border: InputBorder.none, hintText: "0.00"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF6366F1)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return _buildSelectorTile(
      label: "Date",
      value: DateFormat('MMM dd, yyyy').format(_selectedDate),
      icon: Icons.calendar_today_outlined,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) setState(() => _selectedDate = picked);
      },
    );
  }

  Widget _buildCategorySelector(ExpenseProvider provider) {
    final categoryName = provider.categories.firstWhere((c) => c.id == _selectedCategoryId, orElse: () => provider.categories.first).name;
    return _buildSelectorTile(
      label: "Category",
      value: _selectedCategoryId == null ? "Select Category" : categoryName,
      icon: Icons.category_outlined,
      onTap: () => _showCategoryPicker(provider),
    );
  }

  Widget _buildTagSelector(ExpenseProvider provider) {
    return _buildSelectorTile(
      label: "Tag",
      value: _selectedTag ?? "Select Tag",
      icon: Icons.tag_outlined,
      onTap: () => _showTagPicker(provider),
    );
  }

  Widget _buildSelectorTile({required String label, required String value, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF6366F1), size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _showCategoryPicker(ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Select Category", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            ...provider.categories.map((c) => ListTile(
              title: Text(c.name),
              trailing: _selectedCategoryId == c.id ? const Icon(Icons.check, color: Color(0xFF6366F1)) : null,
              onTap: () {
                setState(() => _selectedCategoryId = c.id);
                Navigator.pop(context);
              },
            )),
            ListTile(
              leading: const Icon(Icons.add_circle_outline, color: Color(0xFF6366F1)),
              title: const Text("Add New Category"),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AddCategoryDialog(onAdd: (cat) {
                    provider.addCategory(cat);
                    setState(() => _selectedCategoryId = cat.id);
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTagPicker(ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Select Tag", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            ...provider.tags.map((t) => ListTile(
              title: Text(t.name),
              trailing: _selectedTag == t.name ? const Icon(Icons.check, color: Color(0xFF6366F1)) : null,
              onTap: () {
                setState(() => _selectedTag = t.name);
                Navigator.pop(context);
              },
            )),
            ListTile(
              leading: const Icon(Icons.add_circle_outline, color: Color(0xFF6366F1)),
              title: const Text("Add New Tag"),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AddTagDialog(onAdd: (tag) {
                    provider.addTag(tag);
                    setState(() => _selectedTag = tag.name);
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _saveExpense() {
    if (_amountController.text.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in amount and category!')));
      return;
    }

    final expense = Expense(
      id: widget.initialExpense?.id ?? DateTime.now().toString(),
      amount: double.parse(_amountController.text),
      categoryId: _selectedCategoryId!,
      payee: _payeeController.text,
      note: _noteController.text,
      date: _selectedDate,
      tag: _selectedTag ?? '',
    );

    Provider.of<ExpenseProvider>(context, listen: false).addOrUpdateExpense(expense);
    Navigator.pop(context);
  }
}
