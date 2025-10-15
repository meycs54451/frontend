import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _selectedCategory = 'Tümü';
  bool _isSearchVisible = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Stock items (will be populated from database)
  List<StockItem> _stockItems = [];
  bool _isLoading = false;

  // Stock movements (will be populated from database)
  List<StockMovement> _stockMovements = [];
  bool _isLoadingMovements = false;

  @override
  void initState() {
    super.initState();
    _loadStockData();
  }

  // Load stock data from database
  void _loadStockData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final items = await DatabaseService.getStockItems();
      setState(() {
        _stockItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Use ScaffoldMessenger for user-facing error messages instead of print
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Stok verileri yüklenirken hata oluştu')),
        );
      }
    }
  }

  // Load stock movements for a specific item
  void _loadStockMovements(String stockItemId) async {
    setState(() {
      _isLoadingMovements = true;
    });

    try {
      final movements = await DatabaseService.getStockMovements(stockItemId);
      setState(() {
        _stockMovements = movements;
        _isLoadingMovements = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMovements = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Stok hareketleri yüklenirken hata oluştu')),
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
          _buildCategoryTabs(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildStockList(),
          ),
        ],
      ),
      floatingActionButton: _buildFAB(),
      // Removed bottomNavigationBar since it's now handled at the app level
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Stok Yönetimi',
            style: TextStyle(
              fontSize: 28,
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
                      const Icon(Icons.search, color: Colors.grey, size: 20),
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
                            hintText: 'Ürün ara...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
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
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.orange),
                onPressed: _loadStockData,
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
    );
  }

  Widget _buildCategoryTabs() {
    final categories = ['Tümü', 'Hammadde', 'Ambalaj'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: categories.map((category) {
          bool isSelected = _selectedCategory == category;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isSelected ? const Color(0xFFFF6600) : Colors.white,
                  foregroundColor:
                      isSelected ? Colors.white : const Color(0xFF333333),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStockList() {
    final filteredItems = _selectedCategory == 'Tümü'
        ? _stockItems
        : _stockItems
            .where((item) => item.category == _selectedCategory)
            .toList();

    // Apply search filter
    final searchFilteredItems = _searchQuery.isEmpty
        ? filteredItems
        : filteredItems
            .where((item) =>
                item.name.toLowerCase().contains(_searchQuery) ||
                item.category.toLowerCase().contains(_searchQuery))
            .toList();

    if (searchFilteredItems.isEmpty) {
      return const Center(
        child: Text(
          'Stok bulunamadı',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: searchFilteredItems.length,
      itemBuilder: (context, index) {
        final item = searchFilteredItems[index];
        return _buildStockCard(item);
      },
    );
  }

  Widget _buildStockCard(StockItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Item icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F5ED),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Icon(
                _getIconFromString(item.icon ?? 'package'),
                color: const Color(0xFF8B4513),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // Item details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.currentQuantity.toStringAsFixed(2)} ${item.unit} / min. ${item.minQuantity.toInt()} ${item.unit}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildStockStatusIndicator(item),
                ],
              ),
            ),
            // Action buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionButton(
                    Icons.visibility, () => _showStockDetails(item)),
                const SizedBox(width: 8),
                _buildActionButton(Icons.edit, () => _showEditStock(item)),
                const SizedBox(width: 8),
                _buildActionButton(
                    Icons.delete, () => _showDeleteConfirmation(item)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockStatusIndicator(StockItem item) {
    Color statusColor;
    String statusText;

    if (item.currentQuantity <= item.minQuantity) {
      statusColor = Colors.red;
      statusText = 'Düşük stok';
    } else if (item.currentQuantity <= item.minQuantity * 1.5) {
      statusColor = Colors.orange;
      statusText = 'Düşük stok yaklaşıyor';
    } else {
      statusColor = Colors.green;
      statusText = 'Yeterli stok';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'flour':
        return Icons.grain;
      case 'sugar':
        return Icons.scatter_plot;
      case 'salt':
        return Icons.opacity;
      case 'oil':
        return Icons.water_drop;
      case 'package':
        return Icons.inventory_2;
      default:
        return Icons.inventory_2;
    }
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          icon,
          size: 18,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _showAddStock,
      backgroundColor: const Color(0xFFFF6600),
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Yeni Stok Ekle'),
    );
  }

  void _showStockDetails(StockItem item) {
    _loadStockMovements(item.id);
    showDialog(
      context: context,
      builder: (context) => _buildStockDetailsModal(item),
    );
  }

  void _showEditStock(StockItem item) {
    showDialog(
      context: context,
      builder: (context) => _buildEditStockModal(item),
    );
  }

  void _showAddStock() {
    showDialog(
      context: context,
      builder: (context) => _buildAddStockModal(),
    );
  }

  void _showDeleteConfirmation(StockItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text(
            '"${item.name}" adlı ürünü stoktan kalıcı olarak silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteStockItem(item);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStockItem(StockItem item) async {
    try {
      await DatabaseService.deleteStockItem(item.id);
      _loadStockData(); // Refresh the list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün başarıyla silindi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün silinirken hata oluştu')),
        );
      }
    }
  }

  Widget _buildStockDetailsModal(StockItem item) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${item.name} Stok Detayları',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildStockInfoCard(item),
            const SizedBox(height: 20),
            _buildPeriodTabs(),
            const SizedBox(height: 20),
            _buildStockGraph(),
            const SizedBox(height: 20),
            const Text(
              'Stok Hareketleri',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoadingMovements
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _stockMovements.length,
                      itemBuilder: (context, index) {
                        final movement = _stockMovements[index];
                        return _buildMovementCard(movement);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockInfoCard(StockItem item) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6600).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.category,
                    style: const TextStyle(
                      color: Color(0xFFFF6600),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildInfoItem('Mevcut Miktar',
                    '${item.currentQuantity.toStringAsFixed(2)} ${item.unit}'),
                const SizedBox(width: 20),
                _buildInfoItem(
                    'Min. Miktar', '${item.minQuantity.toInt()} ${item.unit}'),
                const SizedBox(width: 20),
                _buildInfoItem(
                    'Birim Maliyet', '${item.unitCost.toStringAsFixed(2)} TL'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodTabs() {
    final periods = ['Haftalık', 'Aylık', 'Yıllık'];
    return Row(
      children: periods.map((period) {
        bool isSelected = period == 'Haftalık';
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isSelected ? const Color(0xFFFF6600) : Colors.grey.shade200,
                foregroundColor: isSelected ? Colors.white : Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: Text(period),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStockGraph() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Stok Değişim Grafiği (weekly)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: const Text(
                'Preview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovementCard(StockMovement movement) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movement.movementType,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: movement.quantity > 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  Text(
                    movement.referenceType,
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    movement.performedBy,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${movement.quantity > 0 ? '+' : ''}${movement.quantity.toInt()} ${movement.quantity > 0 ? 'Giriş' : 'Çıkış'}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${movement.createdAt.day}/${movement.createdAt.month}/${movement.createdAt.year}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditStockModal(StockItem item) {
    final nameController = TextEditingController(text: item.name);
    final quantityController =
        TextEditingController(text: item.currentQuantity.toString());
    final unitController = TextEditingController(text: item.unit);
    final unitCostController =
        TextEditingController(text: item.unitCost.toString());
    final minQuantityController =
        TextEditingController(text: item.minQuantity.toString());

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stok Düzenle',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField('Ürün Adı', nameController),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child:
                        _buildTextField('Mevcut Miktar', quantityController)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField('Birim', unitController)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(
                        'Birim Maliyet (TL)', unitCostController)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildTextField(
                        'Min. Stok Miktarı', minQuantityController)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    _updateStockItem(
                        item,
                        nameController.text,
                        quantityController.text,
                        unitController.text,
                        unitCostController.text,
                        minQuantityController.text);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6600),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Güncelle'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStockItem(StockItem item, String name, String quantity,
      String unit, String unitCost, String minQuantity) async {
    try {
      final updatedItem = StockItem(
        id: item.id,
        name: name,
        category: item.category,
        currentQuantity: double.tryParse(quantity) ?? item.currentQuantity,
        unit: unit,
        minQuantity: double.tryParse(minQuantity) ?? item.minQuantity,
        unitCost: double.tryParse(unitCost) ?? item.unitCost,
        icon: item.icon,
        imageUrl: item.imageUrl,
        createdAt: item.createdAt,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateStockItem(updatedItem);
      _loadStockData(); // Refresh the list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün başarıyla güncellendi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün güncellenirken hata oluştu')),
        );
      }
    }
  }

  Widget _buildAddStockModal() {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final unitController = TextEditingController(text: 'kg');
    final unitCostController = TextEditingController();
    final minQuantityController = TextEditingController();
    String selectedCategory = 'Hammadde';

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Yeni Stok Ekle',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField('Ürün Adı', nameController),
            const SizedBox(height: 16),
            _buildDropdownField(
                'Kategori', selectedCategory, ['Hammadde', 'Ambalaj'], (value) {
              if (value != null) {
                setState(() {
                  selectedCategory = value;
                });
              }
            }),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child:
                        _buildTextField('Mevcut Miktar', quantityController)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField('Birim', unitController)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(
                        'Birim Maliyet (TL)', unitCostController)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildTextField(
                        'Min. Stok Miktarı', minQuantityController)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    _addStockItem(
                        nameController.text,
                        selectedCategory,
                        quantityController.text,
                        unitController.text,
                        unitCostController.text,
                        minQuantityController.text);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6600),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Stoka Ekle'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addStockItem(String name, String category, String quantity,
      String unit, String unitCost, String minQuantity) async {
    try {
      final newItem = StockItem(
        id: '', // Will be generated by the backend
        name: name,
        category: category,
        currentQuantity: double.tryParse(quantity) ?? 0,
        unit: unit,
        minQuantity: double.tryParse(minQuantity) ?? 0,
        unitCost: double.tryParse(unitCost) ?? 0,
        icon: _getRandomIcon(),
        imageUrl: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.addStockItem(newItem);
      _loadStockData(); // Refresh the list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün başarıyla eklendi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün eklenirken hata oluştu')),
        );
      }
    }
  }

  String _getRandomIcon() {
    final icons = ['flour', 'sugar', 'salt', 'oil', 'package'];
    return icons[DateTime.now().millisecondsSinceEpoch % icons.length];
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items,
      Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
              isExpanded: true,
            ),
          ),
        ),
      ],
    );
  }
}
