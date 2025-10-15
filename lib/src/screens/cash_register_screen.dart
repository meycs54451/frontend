// File: frontend/lib/src/screens/cash_register_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add this import for DateTime formatting
import '../services/database_service.dart';
import '../models/models.dart';

class CashRegisterScreen extends StatefulWidget {
  const CashRegisterScreen({super.key});

  @override
  State<CashRegisterScreen> createState() => _CashRegisterScreenState();
}

// Create a custom product class for the cash register that includes quantity
class CashRegisterProduct {
  final Product product;
  final double quantity;

  CashRegisterProduct({
    required this.product,
    required this.quantity,
  });

  String get name => product.name;
  double get price => product.basePrice;
  String? get icon => product.icon;
}

class _CashRegisterScreenState extends State<CashRegisterScreen> {
  List<CashRegisterProduct> products = [];
  bool _isLoading = false;
  final List<CartItem> cartItems = [];
  double totalAmount = 0.0;
  bool isSalesTab = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fetchedProducts = await DatabaseService.getProducts();
      // TODO: Get actual quantities from stock items
      // For now, we'll use a placeholder quantity
      final cashRegisterProducts = fetchedProducts
          .map((product) => CashRegisterProduct(
                product: product,
                quantity: 100.0, // Placeholder quantity
              ))
          .toList();

      setState(() {
        products = cashRegisterProducts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürünler yüklenirken hata oluştu')),
        );
      }
    }
  }

  void addToCart(CashRegisterProduct product) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        TextEditingController quantityController = TextEditingController();

        return Container(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                product.name,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Stok: ${product.quantity.toInt()} adet'),
              SizedBox(height: 16),
              Text('Adet Girin'),
              SizedBox(height: 8),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Adet girin',
                ),
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text('İptal'),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      int quantity = int.tryParse(quantityController.text) ?? 0;
                      if (quantity > 0 && quantity <= product.quantity) {
                        setState(() {
                          cartItems.add(CartItem(
                            product: product,
                            quantity: quantity,
                          ));
                          totalAmount += product.price * quantity;
                        });
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.add),
                        SizedBox(width: 4),
                        Text('Sepete Ekle'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void removeFromCart(int index) {
    setState(() {
      CartItem item = cartItems[index];
      totalAmount -= item.product.price * item.quantity;
      cartItems.removeAt(index);
    });
  }

  void completeSale() async {
    if (cartItems.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sepet boş')),
        );
      }
      return;
    }

    try {
      // Create invoice for the sale
      final invoice = await DatabaseService.createInvoice(Invoice(
        id: '', // Will be generated by backend
        invoiceNumber: '', // Will be generated by backend
        saleId: '', // Will be generated by backend
        cashierId: '1', // TODO: Get actual cashier ID
        totalAmount: totalAmount,
        paymentMethod: 'Nakit',
        status: 'Tamamlandı',
        refundedAt: null,
        refundedBy: null,
        createdAt: DateTime.now(),
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Satış tamamlandı. Fatura No: ${invoice.invoiceNumber}')),
        );
      }

      // Clear cart after sale
      setState(() {
        cartItems.clear();
        totalAmount = 0.0;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Satış tamamlanırken hata oluştu')),
        );
      }
    }
  }

  void showRefundConfirmation(String invoiceId, double amount) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('İade Onayı'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  'F-$invoiceId numaralı fişi iade etmek istediğinizden emin misiniz?'),
              SizedBox(height: 8),
              Text('Toplam: ${amount.toStringAsFixed(2)} TL',
                  style: TextStyle(color: Colors.red)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('İptal'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  // Implement refund logic
                  await DatabaseService.refundInvoice(
                      invoiceId, '1'); // TODO: Get actual user ID
                  Navigator.pop(context);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('İade işlemi tamamlandı')),
                    );
                  }
                } catch (e) {
                  Navigator.pop(context);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('İade işlemi sırasında hata oluştu')),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text('İade Et'),
            ),
          ],
        );
      },
    );
  }

  void _showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.all(16),
                    height: 5,
                    width: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(Icons.shopping_cart_outlined,
                            color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Sepet',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Spacer(),
                        Text(
                          '${totalAmount.toStringAsFixed(2)} TL',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        CartItem item = cartItems[index];
                        return ListTile(
                          leading: Text(item.product.name),
                          title: Text(
                              '${item.quantity} adet x ${item.product.price.toStringAsFixed(2)} TL'),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                totalAmount -=
                                    item.product.price * item.quantity;
                                cartItems.removeAt(index);
                              });
                            },
                          ),
                          subtitle: Text(
                              '${(item.product.price * item.quantity).toStringAsFixed(2)} TL'),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        completeSale();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding:
                            EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                      child: Text('Satışı Tamamla'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Added header text similar to stock screen
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                  top: 50, bottom: 20, left: 20, right: 20),
              child: const Text(
                'Kasa',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isSalesTab = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isSalesTab
                                  ? const Color(0xFFFF6600)
                                  : Colors.white,
                              foregroundColor: isSalesTab
                                  ? Colors.white
                                  : const Color(0xFF333333),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              'Satış',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isSalesTab = false;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !isSalesTab
                                  ? const Color(0xFFFF6600)
                                  : Colors.white,
                              foregroundColor: !isSalesTab
                                  ? Colors.white
                                  : const Color(0xFF333333),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              'Geçmiş İşlemler',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Visibility(
                    visible:
                        isSalesTab, // Only show "Satıştaki Ürünler" when on sales tab
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Satıştaki Ürünler',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh, color: Colors.orange),
                              onPressed: _loadProducts,
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        _isLoading
                            ? Center(child: CircularProgressIndicator())
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 1.0,
                                ),
                                itemCount: products.length,
                                itemBuilder: (context, index) {
                                  CashRegisterProduct product = products[index];
                                  return Card(
                                    elevation: 4,
                                    child: InkWell(
                                      onTap: () {
                                        addToCart(product);
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.all(16.0),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              _getIconFromString(product.icon),
                                              color: Colors.orange,
                                              size: 40,
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                              product.name,
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              '${product.quantity.toInt()} adet',
                                              style: TextStyle(
                                                  color: Colors.orange,
                                                  fontSize: 16),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              '${product.price.toStringAsFixed(2)} TL',
                                              style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: 16),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  Visibility(
                    visible: isSalesTab,
                    child: Column(
                      children: [
                        // Removed the "Sepeti Aç" button as requested
                      ],
                    ),
                  ),
                  Visibility(
                    visible: !isSalesTab,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Geçmiş İşlemler',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh, color: Colors.orange),
                              onPressed:
                                  _loadProducts, // TODO: Load actual invoices
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        // TODO: Load actual invoices from DatabaseService
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: 4,
                          itemBuilder: (context, index) {
                            String invoiceId =
                                ['F-6504', 'F-6882', 'F-4935', 'F-0001'][index];
                            DateTime date = [
                              DateTime(2025, 10, 12, 18, 12, 13),
                              DateTime(2025, 10, 12, 11, 50, 31),
                              DateTime(2025, 10, 12, 9, 34, 18),
                              DateTime(2025, 10, 10, 15, 35, 43)
                            ][index];
                            double amount =
                                [94.00, 70.00, 1250.00, 200.00][index];
                            bool isRefunded = index == 1; // F-6882 is refunded

                            return Card(
                              margin: EdgeInsets.only(bottom: 8),
                              // Add red border for refunded transactions
                              shape: isRefunded
                                  ? RoundedRectangleBorder(
                                      side: BorderSide(
                                          color: Colors.red, width: 2),
                                      borderRadius: BorderRadius.circular(4),
                                    )
                                  : null,
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(invoiceId,
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                            DateFormat('dd.MM.yyyy HH:mm:ss')
                                                .format(date),
                                            style: TextStyle(fontSize: 12)),
                                        SizedBox(height: 4),
                                        Text('${amount.toStringAsFixed(2)} TL',
                                            style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    isRefunded
                                        ? Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text('İADE EDİLDİ',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10)),
                                          )
                                        : IconButton(
                                            icon: Icon(Icons.arrow_back,
                                                color: Colors.red),
                                            onPressed: () {
                                              showRefundConfirmation(
                                                  invoiceId, amount);
                                            },
                                          ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: cartItems.isNotEmpty
          ? FloatingActionButton(
              onPressed: _showCartBottomSheet, // Show cart when FAB is pressed
              backgroundColor: Colors.orange,
              child: Stack(
                children: [
                  Icon(Icons.shopping_cart, color: Colors.white),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${cartItems.length}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  IconData _getIconFromString(String? iconName) {
    if (iconName == null) return Icons.production_quantity_limits;

    switch (iconName) {
      case 'bread':
        return Icons.local_dining;
      case 'pastry':
        return Icons.cake;
      case 'drink':
        return Icons.local_drink;
      default:
        return Icons.production_quantity_limits;
    }
  }
}

class CartItem {
  final CashRegisterProduct product;
  final int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });
}
