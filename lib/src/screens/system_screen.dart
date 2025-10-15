import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class SystemScreen extends StatefulWidget {
  const SystemScreen({super.key});

  @override
  State<SystemScreen> createState() => _SystemScreenState();
}

class _SystemScreenState extends State<SystemScreen> {
  int _selectedTab = 0; // 0: Genel Ayarlar, 1: Kullanıcı İşlemleri, etc.
  List<SystemItem> _systemItems = [];
  List<Unit> _units = []; // Add units list
  bool _isLoading = false;
  String _selectedFilter = 'Tümü'; // For filtering items

  // Controllers that are actually used
  final TextEditingController _bakeryNameController =
      TextEditingController(text: 'Lezzet Fırını');
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemUnitController = TextEditingController();
  String _selectedItemType = 'Hammadde'; // Default type

  // Add controllers for unit management
  final TextEditingController _unitNameController = TextEditingController();
  final TextEditingController _unitTypeController = TextEditingController();
  final TextEditingController _unitBaseFactorController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    if (_selectedTab == 2) {
      _loadSystemItems();
    } else if (_selectedTab == 3) {
      _loadUnits(); // Load units when switching to unit management tab
    }
  }

  // Load system items from database
  void _loadSystemItems() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final items = await DatabaseService.getSystemItems();
      setState(() {
        _systemItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sistem öğeleri yüklenirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Load units from database
  void _loadUnits() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final units = await DatabaseService.getUnits();
      setState(() {
        _units = units;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birimler yüklenirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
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
          _buildTabs(),
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      // Add floating action button for unit management tab
      floatingActionButton: _selectedTab == 3
          ? FloatingActionButton(
              onPressed: _showAddUnitDialog,
              backgroundColor: const Color(0xFFFF6600),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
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
            'Sistem Parametreleri',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          if (_selectedTab ==
              2) // Only show filter icon on "Ürün Hammadde ve Ambalaj Ekle" tab
            IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.orange),
              onPressed: _showFilterMenu,
              iconSize: 30,
            ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = [
      'Genel Ayarlar',
      'Kullanıcı İşlemleri',
      'Ürün Hammadde ve Ambalaj Ekle',
      'Birim Tanımlama',
      'Birim Karşılığı',
      'Hamur Değerleri',
      'Taze Ekmek Fiyatları',
      'Bayat Ekmek Fiyatları',
      'Yedekleme ve Geri Yükleme',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            int index = tabs.indexOf(tab);
            bool isSelected = _selectedTab == index;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTab = index;
                    // Load system items when switching to the item management tab
                    if (index == 2) {
                      _loadSystemItems();
                    } else if (index == 3) {
                      _loadUnits(); // Load units when switching to unit management tab
                    }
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
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
                child: Text(
                  tab,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0:
        return _buildGeneralSettings();
      case 1:
        return _buildUserManagement();
      case 2:
        return _buildItemManagement();
      case 3:
        return _buildUnitManagement();
      case 4:
        return _buildUnitConversionManagement();
      case 5:
        return _buildRecipeManagement();
      case 6:
        return _buildFreshPriceManagement();
      case 7:
        return _buildStalePriceManagement();
      case 8:
        return _buildBackupManagement();
      default:
        return _buildGeneralSettings();
    }
  }

  Widget _buildGeneralSettings() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Genel Ayarlar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Fırın Adı',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _bakeryNameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Fırın adını girin',
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Para Birimi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              const TextField(
                enabled: false,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'TL (Türk Lirası)',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemManagement() {
    final filteredItems = _selectedFilter == 'Tümü'
        ? _systemItems
        : _systemItems.where((item) => item.type == _selectedFilter).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Add new item form
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Yeni Öğe Ekle',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _itemNameController,
                    decoration: const InputDecoration(
                      labelText: 'Öğe Adı',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedItemType,
                          items: const [
                            DropdownMenuItem(
                              value: 'Hammadde',
                              child: Text('Hammadde'),
                            ),
                            DropdownMenuItem(
                              value: 'Ürün',
                              child: Text('Ürün'),
                            ),
                            DropdownMenuItem(
                              value: 'Ambalaj',
                              child: Text('Ambalaj'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedItemType = value;
                              });
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: 'Tür',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _itemUnitController,
                          decoration: const InputDecoration(
                            labelText: 'Birim (opsiyonel)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _addItem,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6600),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Ekle',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Filter buttons
          Row(
            children: [
              _buildFilterButton('Tümü', _selectedFilter == 'Tümü'),
              const SizedBox(width: 8),
              _buildFilterButton('Hammadde', _selectedFilter == 'Hammadde'),
              const SizedBox(width: 8),
              _buildFilterButton('Ürün', _selectedFilter == 'Ürün'),
              const SizedBox(width: 8),
              _buildFilterButton('Ambalaj', _selectedFilter == 'Ambalaj'),
            ],
          ),
          const SizedBox(height: 16),
          // Items list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: Colors.white,
                        child: ListTile(
                          title: Text(item.name),
                          subtitle: Text('${item.type} - ${item.unit}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteItem(item.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitManagement() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Units list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _units.length,
                    itemBuilder: (context, index) {
                      final unit = _units[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: Colors.white,
                        child: ListTile(
                          title: Text(unit.name),
                          subtitle: Text('${unit.unitType} - ${unit.symbol}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.orange),
                                onPressed: () => _showEditUnitDialog(unit),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteUnit(unit.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitConversionManagement() => Container();
  Widget _buildRecipeManagement() => Container();
  Widget _buildFreshPriceManagement() => Container();
  Widget _buildStalePriceManagement() => Container();
  Widget _buildBackupManagement() => Container();

  Widget _buildFilterButton(String label, bool isSelected) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isSelected ? const Color(0xFFFF6600) : Colors.grey.shade200,
        foregroundColor: isSelected ? Colors.white : Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(label),
    );
  }

  void _addItem() async {
    if (_itemNameController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Öğe adı boş olamaz'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final newItem = SystemItem(
        id: '', // Will be set by the backend
        name: _itemNameController.text.trim(),
        type: _selectedItemType,
        unit: _itemUnitController.text.trim(),
        icon: null,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.addSystemItem(newItem);

      // Clear form
      _itemNameController.clear();
      _itemUnitController.clear();

      // Reload items
      _loadSystemItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Öğe başarıyla eklendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Öğe eklenirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _deleteItem(String itemId) async {
    try {
      await DatabaseService.deleteSystemItem(itemId);
      _loadSystemItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Öğe başarıyla silindi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Öğe silinirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddUnitDialog() {
    _unitNameController.clear();
    _unitTypeController.clear();
    _unitBaseFactorController.clear();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Yeni Birim Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _unitNameController,
                decoration: const InputDecoration(
                  labelText: 'Birim Adı',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _unitTypeController,
                decoration: const InputDecoration(
                  labelText: 'Birim Türü',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _unitBaseFactorController,
                decoration: const InputDecoration(
                  labelText: 'Temel Faktör',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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
                _addUnit();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6600),
                foregroundColor: Colors.white,
              ),
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  void _showEditUnitDialog(Unit unit) {
    _unitNameController.text = unit.name;
    _unitTypeController.text = unit.unitType;
    _unitBaseFactorController.text = unit.toBaseFactor.toString();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Birim Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _unitNameController,
                decoration: const InputDecoration(
                  labelText: 'Birim Adı',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _unitTypeController,
                decoration: const InputDecoration(
                  labelText: 'Birim Türü',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _unitBaseFactorController,
                decoration: const InputDecoration(
                  labelText: 'Temel Faktör',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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
                _updateUnit(unit);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6600),
                foregroundColor: Colors.white,
              ),
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  void _addUnit() async {
    if (_unitNameController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim adı boş olamaz'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final newUnit = Unit(
        id: '', // Will be set by the backend
        name: _unitNameController.text.trim(),
        unitType: _unitTypeController.text.trim(),
        toBaseFactor:
            double.tryParse(_unitBaseFactorController.text.trim()) ?? 1.0,
        symbol: '', // Default empty symbol
        baseUnit: '', // Will be set by the backend
        isActive: true,
        createdAt: DateTime.now(),
      );

      await DatabaseService.createUnit(newUnit);

      // Reload units
      _loadUnits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim başarıyla eklendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim eklenirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _updateUnit(Unit unit) async {
    try {
      final updatedUnit = Unit(
        id: unit.id,
        name: _unitNameController.text.trim(),
        unitType: _unitTypeController.text.trim(),
        toBaseFactor: double.tryParse(_unitBaseFactorController.text.trim()) ??
            unit.toBaseFactor,
        symbol: unit.symbol,
        baseUnit: unit.baseUnit,
        isActive: unit.isActive,
        createdAt: unit.createdAt,
      );

      await DatabaseService.updateUnit(updatedUnit);

      // Reload units
      _loadUnits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim başarıyla güncellendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim güncellenirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _deleteUnit(String unitId) async {
    try {
      await DatabaseService.deleteUnit(unitId);
      _loadUnits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim başarıyla silindi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Birim silinirken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Placeholder methods that need to be implemented
  void _showFilterMenu() {}
  Widget _buildUserManagement() => Container();
}
