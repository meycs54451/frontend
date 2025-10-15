import 'package:flutter/material.dart';

class AddDistributionScreen extends StatefulWidget {
  const AddDistributionScreen({super.key});

  @override
  State<AddDistributionScreen> createState() => _AddDistributionScreenState();
}

class _AddDistributionScreenState extends State<AddDistributionScreen> {
  // Controllers for form fields
  final TextEditingController _locationController = TextEditingController();

  // Distribution location options
  final List<String> _locations = [
    'Merkez İlçe Turu',
    'Doğu Mahallesi',
    'Batı Mahallesi',
    'Kuzey Semti',
    'Güney Bölgesi'
  ];
  String? _selectedLocation;

  // Product options
  final List<Product> _availableProducts = [
    Product(name: 'Simit', price: 7.00),
    Product(name: 'Poğaça', price: 12.00),
    Product(name: 'Ekmek', price: 2.50),
    Product(name: 'Çörek', price: 15.00),
    Product(name: 'Börek', price: 20.00),
    Product(name: 'Kurabiye', price: 25.00),
  ];

  // Fresh product distribution items
  final List<DistributionItem> _freshProducts = [];

  // Return product items
  final List<DistributionItem> _returnProducts = [];

  // Totals
  double get _freshTotal =>
      _freshProducts.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get _returnTotal => _returnProducts.fold(
      0, (sum, item) => sum + (item.price * item.quantity));
  double get _netAmount => _freshTotal - _returnTotal;

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5ED),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Yeni Dağıtım Ekle',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Distribution Location Section
            const Text(
              'Dağıtım Yeri',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedLocation,
              hint: const Text('Dağıtım Yeri Seçin...'),
              items: _locations.map((String location) {
                return DropdownMenuItem<String>(
                  value: location,
                  child: Text(location),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedLocation = newValue;
                });
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Fresh Product Distribution Section
            const Text(
              'Taze Ürün Dağıtımı',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 12),
            _buildProductTable(_freshProducts, false),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _addFreshProduct,
              child: const Text(
                '+ Yeni Ürün Ekle',
                style: TextStyle(
                  color: Color(0xFFFF6600),
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Return Product Entry Section
            const Text(
              'İade Ürün Girişi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 12),
            _buildProductTable(_returnProducts, true),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _addReturnProduct,
              child: const Text(
                '+ Yeni İade Ekle',
                style: TextStyle(
                  color: Color(0xFFFF6600),
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Summary Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Taze Ürün Toplamı:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '${_freshTotal.toStringAsFixed(2)} TL',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'İade Toplamı:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '- ${_returnTotal.toStringAsFixed(2)} TL',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NET TUTAR:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '${_netAmount.toStringAsFixed(2)} TL',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade300,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'İptal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveDistribution,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6600),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Dağıtımı Kaydet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTable(List<DistributionItem> items, bool isReturn) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF5E6),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Ürün',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Fiyat',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Adet',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Toplam',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 40), // For delete icon
              ],
            ),
          ),
          // Table Rows
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            DistributionItem item = entry.value;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: index < items.length - 1
                    ? Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      )
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: item.product,
                      items: _availableProducts.map((Product product) {
                        return DropdownMenuItem<String>(
                          value: product.name,
                          child: Text(product.name),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          Product selectedProduct =
                              _availableProducts.firstWhere(
                            (product) => product.name == newValue,
                            orElse: () =>
                                Product(name: newValue, price: item.price),
                          );
                          setState(() {
                            items[index].product = newValue;
                            items[index].price = selectedProduct.price;
                          });
                        }
                      },
                      decoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      controller: TextEditingController(
                          text: item.price.toStringAsFixed(2)),
                      onChanged: (value) {
                        double price = double.tryParse(value) ?? item.price;
                        setState(() {
                          items[index].price = price;
                        });
                      },
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      onChanged: (value) {
                        int quantity = int.tryParse(value) ?? 0;
                        setState(() {
                          items[index].quantity = quantity;
                        });
                      },
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${(item.price * item.quantity).toStringAsFixed(2)} TL',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: IconButton(
                      icon:
                          const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _removeItem(items, index),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              child: Text(
                isReturn ? 'İade ürün ekleyin' : 'Ürün ekleyin',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _addFreshProduct() {
    setState(() {
      _freshProducts.add(DistributionItem(
        product: _availableProducts.isNotEmpty
            ? _availableProducts[0].name
            : 'Yeni Ürün',
        price:
            _availableProducts.isNotEmpty ? _availableProducts[0].price : 0.00,
        quantity: 0,
      ));
    });
  }

  void _addReturnProduct() {
    setState(() {
      _returnProducts.add(DistributionItem(
        product: _availableProducts.isNotEmpty
            ? _availableProducts[0].name
            : 'İade Ürün',
        price:
            _availableProducts.isNotEmpty ? _availableProducts[0].price : 0.00,
        quantity: 0,
      ));
    });
  }

  void _removeItem(List<DistributionItem> items, int index) {
    setState(() {
      items.removeAt(index);
    });
  }

  void _saveDistribution() {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen bir dağıtım yeri seçin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dağıtım başarıyla kaydedildi'),
        backgroundColor: Colors.green,
      ),
    );

    // Navigate back after a short delay
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }
}

class DistributionItem {
  String product;
  double price;
  int quantity;

  DistributionItem({
    required this.product,
    required this.price,
    required this.quantity,
  });
}

class Product {
  final String name;
  final double price;

  Product({required this.name, required this.price});
}
