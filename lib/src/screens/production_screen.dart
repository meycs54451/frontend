// lib/src/screens/production_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/database_service.dart';
import '../models/models.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  int _selectedFilter =
      0; // 0: Tümü, 1: Planlandı, 2: Başladı, 3: Tamamlandı, 4: Tükendi
  String? _expandedPlanId;

  // Date filter variables
  DateTime? _startDateFilter;
  DateTime? _endDateFilter;

  // Production plans (will be populated from database)
  List<ProductionPlan> _productionPlans = [];

  // Products for the dropdown
  List<Product> _products = [];
  String? _selectedProductId;

  @override
  void initState() {
    super.initState();
    _loadProductionData();
    _loadProducts();
  }

  // Load production data from database
  void _loadProductionData() async {
    try {
      final plans = await DatabaseService.getProductionPlans();
      setState(() {
        _productionPlans = plans;
      });
    } catch (e) {
      // Use ScaffoldMessenger for user-facing error messages instead of print
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Üretim verileri yüklenirken hata oluştu')),
        );
      }
    }
  }

  // Load products for dropdown
  void _loadProducts() async {
    try {
      final products = await DatabaseService.getProducts();
      setState(() {
        _products = products;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürünler yüklenirken hata oluştu')),
        );
      }
    }
  }

  // Start production
  void _startProduction(String planId) async {
    try {
      // In a real app, you would get the current user ID
      final startedBy = 'current_user_id';
      final updatedPlan =
          await DatabaseService.startProduction(planId, startedBy);

      setState(() {
        final index = _productionPlans.indexWhere((p) => p.id == planId);
        if (index != -1) {
          _productionPlans[index] = updatedPlan;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Üretim başlatıldı')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Üretim başlatılırken hata oluştu: $e')),
        );
      }
    }
  }

  // Complete production
  void _completeProduction(String planId, double producedQuantity) async {
    try {
      // In a real app, you would get the current user ID
      final completedBy = 'current_user_id';
      final updatedPlan = await DatabaseService.completeProduction(
          planId, completedBy, producedQuantity);

      setState(() {
        final index = _productionPlans.indexWhere((p) => p.id == planId);
        if (index != -1) {
          _productionPlans[index] = updatedPlan;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Üretim tamamlandı')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Üretim tamamlanırken hata oluştu: $e')),
        );
      }
    }
  }

  // Create new production plan
  void _createProductionPlan() async {
    // Reset selected product
    setState(() {
      _selectedProductId = null;
    });

    // Show dialog to create new production plan
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return _CreateProductionPlanDialog(
          products: _products,
          onCreate: (productId, quantity) async {
            try {
              // In a real app, you would get the current user ID
              final createdBy = 'current_user_id';

              // Call the reserve endpoint through DatabaseService
              final plan = await DatabaseService.reserveProductionPlan(
                  productId, quantity, createdBy);

              // Add the new plan to the list
              setState(() {
                _productionPlans.insert(0, plan);
              });

              if (mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Üretim planı oluşturuldu')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text('Üretim planı oluşturulurken hata oluştu: $e')),
                );
              }
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5ED),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Üretim Planları',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.filter_list, color: Colors.orange),
                  onPressed: _showDateFilterDialog,
                ),
              ],
            ),
          ),
          _buildFilterTabs(),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Production plans list
                    Column(
                      children: _getFilteredPlans().map((plan) {
                        final isExpanded = _expandedPlanId == plan.id;
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 8.0),
                          elevation: 2,
                          color: Colors.white, // White background
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.yellow[100],
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: Colors.yellow[200]!),
                                  ),
                                  child: Icon(
                                    Icons.kitchen,
                                    color: Colors.orange,
                                    size: 24,
                                  ),
                                ),
                                title: Text('Ürün ID: ${plan.productId}',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Miktar: ${plan.quantity} adet',
                                        style: TextStyle(fontSize: 14)),
                                    if (plan.producedQuantity != null)
                                      Text(
                                          'Üretilen: ${plan.producedQuantity} adet',
                                          style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 14)),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(plan.status),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        plan.status,
                                        style: TextStyle(
                                          color:
                                              _getStatusTextColor(plan.status),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    if (plan.status == 'PLANLANDI')
                                      GestureDetector(
                                        onTap: () {
                                          // Start production via API
                                          _startProduction(plan.id);
                                        },
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: Colors.green[100],
                                          child: Icon(Icons.play_arrow,
                                              color: Colors.green[700],
                                              size: 18),
                                        ),
                                      ),
                                    if (plan.status == 'BAŞLADI')
                                      GestureDetector(
                                        onTap: () {
                                          // Show completion dialog
                                          _showCompleteProductionDialog(
                                              context, plan);
                                        },
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: Colors.blue[100],
                                          child: Icon(Icons.flag,
                                              color: Colors.blue[700],
                                              size: 18),
                                        ),
                                      ),
                                  ],
                                ),
                                onTap: () {
                                  setState(() {
                                    if (isExpanded) {
                                      _expandedPlanId =
                                          null; // Collapse if already expanded
                                    } else {
                                      _expandedPlanId =
                                          plan.id; // Expand this plan
                                    }
                                  });
                                },
                              ),
                              if (isExpanded)
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Plan Detayları',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      SizedBox(height: 12),
                                      // Always show creator
                                      Text('Oluşturan:',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500)),
                                      Text('Ahmet Yılmaz (09.10.2025 16:35)',
                                          style: TextStyle(
                                              color: Colors.grey[700],
                                              fontSize: 14)),
                                      SizedBox(height: 8),
                                      // Show starter only for BAŞLADI, TAMAMLANDI, and TÜKENDİ
                                      if (plan.status == 'BAŞLADI' ||
                                          plan.status == 'TAMAMLANDI' ||
                                          plan.status == 'TÜKENDİ') ...[
                                        Text('Başlatan:',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500)),
                                        Text('Ayşe Kaya (10.10.2025 04:35)',
                                            style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 14)),
                                        SizedBox(height: 8),
                                      ],
                                      // Show completer only for TAMAMLANDI and TÜKENDİ
                                      if (plan.status == 'TAMAMLANDI' ||
                                          plan.status == 'TÜKENDİ') ...[
                                        Text('Tamamlayan:',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500)),
                                        Text('Ayşe Kaya (10.10.2025 15:35)',
                                            style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 14)),
                                        SizedBox(height: 8),
                                      ],
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createProductionPlan,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        icon: Icon(Icons.add),
        label: Text('Yeni Plan Oluştur'),
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = [
      {'label': 'Tümü', 'index': 0},
      {'label': 'Planlandı', 'index': 1},
      {'label': 'Başladı', 'index': 2},
      {'label': 'Tamamlandı', 'index': 3},
      {'label': 'Tükendi', 'index': 4},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            bool isSelected = _selectedFilter == filter['index'];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedFilter = filter['index'] as int;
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
                  filter['label'] as String,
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

  List<ProductionPlan> _getFilteredPlans() {
    // First filter by status
    List<ProductionPlan> statusFilteredPlans;
    switch (_selectedFilter) {
      case 0: // Tümü
        statusFilteredPlans = _productionPlans;
        break;
      case 1: // Planlandı
        statusFilteredPlans = _productionPlans
            .where((plan) => plan.status == 'PLANLANDI')
            .toList();
        break;
      case 2: // Başladı
        statusFilteredPlans =
            _productionPlans.where((plan) => plan.status == 'BAŞLADI').toList();
        break;
      case 3: // Tamamlandı
        statusFilteredPlans = _productionPlans
            .where((plan) => plan.status == 'TAMAMLANDI')
            .toList();
        break;
      case 4: // Tükendi
        statusFilteredPlans =
            _productionPlans.where((plan) => plan.status == 'TÜKENDİ').toList();
        break;
      default:
        statusFilteredPlans = _productionPlans;
    }

    // Then filter by date if date filters are set
    if (_startDateFilter != null || _endDateFilter != null) {
      // For demo purposes, we'll return all plans since we don't have actual dates in our data
      // In a real application, you would filter based on plan creation dates
      return statusFilteredPlans;
    }

    return statusFilteredPlans;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PLANLANDI':
        return Colors.grey.shade300;
      case 'TÜKENDİ':
        return Colors.pink.shade300;
      case 'TAMAMLANDI':
        return Colors.green.shade300;
      case 'BAŞLADI':
        return Colors.blue.shade300;
      default:
        return Colors.grey.shade300;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'PLANLANDI':
        return Colors.grey.shade800;
      case 'TÜKENDİ':
        return Colors.pink.shade800;
      case 'TAMAMLANDI':
        return Colors.green.shade800;
      case 'BAŞLADI':
        return Colors.blue.shade800;
      default:
        return Colors.grey.shade800;
    }
  }

  void _showCompleteProductionDialog(
      BuildContext context, ProductionPlan plan) {
    final quantityController =
        TextEditingController(text: plan.quantity.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Üretimi Tamamla'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  '${quantityController.text} için gerçekleşen üretim miktarını girin.'),
              SizedBox(height: 10),
              Text('Planlanan Miktar: ${plan.quantity} adet'),
              SizedBox(height: 16),
              Text('Gerçekleşen Miktar'),
              SizedBox(height: 8),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '0',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('İptal'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.green),
              ),
              child: Text('Üretimi Bitir'),
              onPressed: () {
                // Handle completing production by calling the API
                final producedQuantity =
                    double.tryParse(quantityController.text) ?? plan.quantity;
                _completeProduction(plan.id, producedQuantity);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showDateFilterDialog() {
    DateTime? startDate;
    DateTime? endDate;

    if (_startDateFilter != null) {
      // Parse existing date if needed
      // For now, we'll just reset the values
    }

    if (_endDateFilter != null) {
      // Parse existing date if needed
      // For now, we'll just reset the values
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Tarih Aralığı Seç'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Bir tarih veya tarih aralığı seçin:'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      // Show date range picker with proper localization
                      DateTimeRange? pickedRange = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        locale:
                            Locale('tr', 'TR'), // Explicitly set Turkish locale
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(
                                primary: Colors.orange, // Header background
                                onPrimary: Colors.white, // Header text
                                onSurface: Colors.black, // Calendar text
                              ),
                              textButtonTheme: TextButtonThemeData(
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      Colors.orange, // Calendar button text
                                ),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (pickedRange != null) {
                        setState(() {
                          startDate = pickedRange.start;
                          endDate = pickedRange.end;
                          _startDateFilter = startDate;
                          _endDateFilter = endDate;
                        });
                      }
                    },
                    child: Text('Takvimden Seç'),
                  ),
                  SizedBox(height: 16),
                  Text(
                    startDate != null
                        ? endDate != null &&
                                !startDate!.isAtSameMomentAs(endDate!)
                            ? 'Seçilen: ${startDate!.day}.${startDate!.month}.${startDate!.year} - ${endDate!.day}.${endDate!.month}.${endDate!.year}'
                            : 'Seçilen: ${startDate!.day}.${startDate!.month}.${startDate!.year}'
                        : 'Henüz tarih seçilmedi',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Tamam'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// Dialog for creating new production plan
class _CreateProductionPlanDialog extends StatefulWidget {
  final List<Product> products;
  final Function(String productId, double quantity) onCreate;

  const _CreateProductionPlanDialog({
    Key? key,
    required this.products,
    required this.onCreate,
  }) : super(key: key);

  @override
  _CreateProductionPlanDialogState createState() =>
      _CreateProductionPlanDialogState();
}

class _CreateProductionPlanDialogState
    extends State<_CreateProductionPlanDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProductId;
  final TextEditingController _quantityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Yeni Üretim Planı Oluştur'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedProductId,
              decoration: InputDecoration(
                labelText: 'Ürün',
                border: OutlineInputBorder(),
              ),
              items: widget.products.map((Product product) {
                return DropdownMenuItem<String>(
                  value: product.id,
                  child: Text(product.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedProductId = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen bir ürün seçin';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: 'Miktar',
                border: OutlineInputBorder(),
                hintText: 'Üretim miktarını girin',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen miktarı girin';
                }
                final quantity = double.tryParse(value);
                if (quantity == null || quantity <= 0) {
                  return 'Lütfen geçerli bir miktar girin';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('İptal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onCreate(
                  _selectedProductId!, double.parse(_quantityController.text));
            }
          },
          child: Text('Oluştur'),
        ),
      ],
    );
  }
}
