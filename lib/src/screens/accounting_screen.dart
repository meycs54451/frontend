import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class AccountingScreen extends StatefulWidget {
  const AccountingScreen({super.key});

  @override
  State<AccountingScreen> createState() => _AccountingScreenState();
}

class _AccountingScreenState extends State<AccountingScreen> {
  bool _isSearchVisible = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  double _totalIncome = 0.0;
  double _totalExpenses = 0.0;
  double _netProfit = 0.0;
  double get _profitMargin =>
      _totalIncome > 0 ? (_netProfit / _totalIncome) * 100 : 0;

  // Transactions (will be populated from database)
  List<Transaction> _transactions = [];

  // Controllers for the add expense dialog
  final TextEditingController _expenseNameController = TextEditingController();
  final TextEditingController _expenseAmountController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAccountingData();
  }

  // Load accounting data from database
  void _loadAccountingData() async {
    try {
      final transactions = await DatabaseService.getAccountingTransactions();
      setState(() {
        _transactions = transactions;
      });
    } catch (e) {
      // Use ScaffoldMessenger for user-facing error messages instead of print
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Muhasebe verileri yüklenirken hata oluştu')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5ED),
      body: Column(
        children: [
          _buildHeader(),
          _buildFinancialSummary(),
          _buildTransactionHistory(),
        ],
      ),
      floatingActionButton: _buildAddExpenseButton(),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
      child: const Text(
        'Muhasebe',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  Widget _buildFinancialSummary() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // First row with two cards
          Row(
            children: [
              // Total Income Card
              Expanded(
                child: Card(
                  color: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color:
                                    Color(0xFF000080), // Navy blue background
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.attach_money, // Dollar icon
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Toplam Gelir',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_totalIncome.toStringAsFixed(2)} TL',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Total Expenses Card
              Expanded(
                child: Card(
                  color: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color:
                                    Color(0xFF000080), // Navy blue background
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.trending_down, // Falling graph icon
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Toplam Gider',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_totalExpenses.toStringAsFixed(2)} TL',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Second row with two cards
          Row(
            children: [
              // Net Profit Card
              Expanded(
                child: Card(
                  color: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color:
                                    Color(0xFF000080), // Navy blue background
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons
                                    .account_balance, // Gold/Account balance icon
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Net Kâr',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_netProfit.toStringAsFixed(2)} TL',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Profit Margin Card
              Expanded(
                child: Card(
                  color: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color:
                                    Color(0xFF000080), // Navy blue background
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.trending_up, // Rising graph icon
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Kâr Marjı',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '%${_profitMargin.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'İşlem Geçmişi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Row(
                  children: [
                    if (_isSearchVisible)
                      Container(
                        width: 250,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            const Icon(Icons.search,
                                color: Colors.grey, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value.toLowerCase();
                                  });
                                },
                                decoration: const InputDecoration(
                                  hintText: 'İşlem ara...',
                                  border: InputBorder.none,
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.grey),
                              onPressed: () {
                                setState(() {
                                  _isSearchVisible = false;
                                  _searchQuery = '';
                                  _searchController.clear();
                                });
                              },
                              padding: const EdgeInsets.all(0),
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                    if (!_isSearchVisible)
                      IconButton(
                        icon: const Icon(Icons.search, color: Colors.orange),
                        onPressed: () {
                          setState(() {
                            _isSearchVisible = true;
                          });
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _getFilteredTransactions().length,
              itemBuilder: (context, index) {
                return _buildTransactionCard(_getFilteredTransactions()[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Transaction> _getFilteredTransactions() {
    if (_searchQuery.isEmpty) {
      return _transactions;
    }

    return _transactions.where((transaction) {
      return transaction.id.toLowerCase().contains(_searchQuery) ||
          transaction.type.toLowerCase().contains(_searchQuery) ||
          (transaction.description?.toLowerCase().contains(_searchQuery) ??
              false);
    }).toList();
  }

  Widget _buildTransactionCard(Transaction transaction) {
    Color typeColor;
    if (transaction.type == 'SATIŞ') {
      typeColor = Colors.green;
    } else if (transaction.type == 'İADE') {
      typeColor = Colors.red;
    } else {
      typeColor = Colors.red;
    }

    Color amountColor = transaction.amount >= 0 ? Colors.green : Colors.red;
    String amountText = transaction.amount >= 0
        ? '+${transaction.amount.toStringAsFixed(2)} TL'
        : '${transaction.amount.toStringAsFixed(2)} TL';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: const Color(0xFFFFF8E1), // Light beige/cream color
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  transaction.id,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    transaction.type,
                    style: TextStyle(
                      color: typeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              transaction.description ?? '',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${transaction.createdAt.day.toString().padLeft(2, '0')}.${transaction.createdAt.month.toString().padLeft(2, '0')}.${transaction.createdAt.year} ${transaction.createdAt.hour.toString().padLeft(2, '0')}:${transaction.createdAt.minute.toString().padLeft(2, '0')}:${transaction.createdAt.second.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  amountText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: amountColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddExpenseButton() {
    return FloatingActionButton.extended(
      onPressed: _showAddExpenseDialog,
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Yeni Gider Ekle'),
    );
  }

  void _showAddExpenseDialog() {
    _expenseNameController.clear();
    _expenseAmountController.clear();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Yeni Gider Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _expenseNameController,
                decoration: const InputDecoration(
                  labelText: 'Gider Adı',
                  hintText: 'örn: Elektrik Faturası',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _expenseAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Gider Tutarı (TL)',
                  hintText: 'örn: 250.50',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                _addExpense();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  void _addExpense() {
    String name = _expenseNameController.text.trim();
    String amountText = _expenseAmountController.text.trim();

    if (name.isEmpty || amountText.isEmpty) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun')),
      );
      return;
    }

    double? amount = double.tryParse(amountText);
    if (amount == null) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli bir tutar girin')),
      );
      return;
    }

    // Update financial data
    setState(() {
      _totalExpenses += amount;
      // Add to transactions list
      _transactions.insert(
        0,
        Transaction(
          id: 'G-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
          type: 'GİDER',
          category: 'Diğer',
          description: name,
          amount: -amount,
          createdAt: DateTime.now(),
        ),
      );
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gider başarıyla eklendi')),
    );
  }
}
