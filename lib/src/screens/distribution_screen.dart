import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'add_distribution_screen.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class DistributionScreen extends StatefulWidget {
  const DistributionScreen({super.key});

  @override
  State<DistributionScreen> createState() => _DistributionScreenState();
}

class _DistributionScreenState extends State<DistributionScreen> {
  int _selectedTab =
      0; // 0: Dağıtım İşlemleri, 1: Dağıtım Noktaları, 2: Dükkan Borçları, 3: Harita
  DistributionRoute? _selectedRoute;
  // Add this new variable to track expanded cards
  final Set<String> _expandedCards = <String>{};

  // Use a single list for all distribution points (will be populated from database)
  List<DistributionRoute> _distributionPoints = [];

  // Distribution stops (will be populated from database)
  final List<DistributionStop> _stops = [];

  // Add this variable to store shop debts
  List<ShopDebt> _shopDebts = [];
  bool _isLoadingDebts = false;

  // Load shop debts from database
  void _loadShopDebts() async {
    setState(() {
      _isLoadingDebts = true;
    });

    try {
      final debts = await DatabaseService.getDebts();
      setState(() {
        _shopDebts = debts;
        _isLoadingDebts = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingDebts = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Dükkan borçları yüklenirken hata oluştu')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadDistributionData();
  }

  // Load distribution data from database
  void _loadDistributionData() async {
    try {
      final points = await DatabaseService.getDistributionPoints();
      setState(() {
        _distributionPoints = points;
      });
    } catch (e) {
      // Use ScaffoldMessenger for user-facing error messages instead of print
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Dağıtım verileri yüklenirken hata oluştu')),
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
          _buildMainTabs(),
          Expanded(
            child: _selectedRoute == null
                ? _buildRouteList()
                : _buildStopDetails(),
          ),
        ],
      ),
      floatingActionButton:
          _selectedRoute == null && (_selectedTab == 0 || _selectedTab == 1)
              ? _buildFAB()
              : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
      child: const Text(
        'Dağıtım',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  Widget _buildMainTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTab = 0;
                    _selectedRoute = null;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedTab == 0
                      ? const Color(0xFFFF6600)
                      : Colors.white,
                  foregroundColor: _selectedTab == 0
                      ? Colors.white
                      : const Color(0xFF333333),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                ),
                child: const Text(
                  'Dağıtım İşlemleri',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTab = 1;
                    _selectedRoute = null;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedTab == 1
                      ? const Color(0xFFFF6600)
                      : Colors.white,
                  foregroundColor: _selectedTab == 1
                      ? Colors.white
                      : const Color(0xFF333333),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                ),
                child: const Text(
                  'Dağıtım Noktaları',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTab = 2;
                    _selectedRoute = null;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedTab == 2
                      ? const Color(0xFFFF6600)
                      : Colors.white,
                  foregroundColor: _selectedTab == 2
                      ? Colors.white
                      : const Color(0xFF333333),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                ),
                child: const Text(
                  'Dükkan Borçları',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTab = 3;
                    _selectedRoute = null;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedTab == 3
                      ? const Color(0xFFFF6600)
                      : Colors.white,
                  foregroundColor: _selectedTab == 3
                      ? Colors.white
                      : const Color(0xFF333333),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                ),
                child: const Text(
                  'Harita',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteList() {
    // For map tab, show map view
    if (_selectedTab == 3) {
      return _buildMapView();
    }

    // For debts tab, show debts view
    if (_selectedTab == 2) {
      return _buildDebtsView();
    }

    // For "Dağıtım Noktaları" tab (index 1), use the special distribution point cards
    if (_selectedTab == 1) {
      return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _distributionPoints.length,
        itemBuilder: (context, index) {
          return _buildDistributionPointCard(_distributionPoints[index]);
        },
      );
    }

    // For "Dağıtım İşlemleri" tab (index 0), use the regular route cards
    List<DistributionRoute> routes = _distributionPoints
        .where((route) =>
            route.status == 'in_progress' || route.status == 'completed')
        .toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: routes.length,
      itemBuilder: (context, index) {
        return _buildRouteCard(routes[index]);
      },
    );
  }

  // Fix the _buildRouteCard method to use correct properties
  Widget _buildRouteCard(DistributionRoute route) {
    // Create a sample date for demonstration (in a real app, this would come from the route data)
    DateTime sampleDate = DateTime.now();
    String formattedDate = DateFormat('dd/MM/yyyy').format(sampleDate);
    String formattedTime = DateFormat('HH:mm').format(sampleDate);

    // Calculate the total price based on completed stops
    int completedStops =
        route.stops.where((stop) => stop.status == 'Tamamlandı').length;
    double totalPrice = completedStops * 150.0; // Example calculation

    // Check if this card is expanded
    bool isExpanded = _expandedCards.contains(route.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main card content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (_expandedCards.contains(route.id)) {
                    _expandedCards.remove(route.id);
                  } else {
                    _expandedCards.add(route.id);
                  }
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Distribution location name at top left
                        Text(
                          route.routeName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Date and time below location name in requested format
                        Text(
                          '$formattedDate $formattedTime', // day/month/year hour:minute
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Price information in green on the right side
                  Text(
                    '${totalPrice.toStringAsFixed(2)} TL', // Use calculated price
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Expanded details section
          if (isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Text(
                    'Gönderilenler (${totalPrice.toStringAsFixed(2)} TL)', // Use calculated price
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Sample product details - in a real app, this would come from route data
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ekmek',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '$completedStops x ${(150.0 / (completedStops > 0 ? completedStops : 1)).toStringAsFixed(2)}', // Calculate unit price
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        totalPrice.toStringAsFixed(2), // Use calculated price
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Sample personnel information - in a real app, this would come from route data
                  const Text(
                    'Personel: Mehmet Öztürk',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Update the distribution point card to make the toggle fully functional
  Widget _buildDistributionPointCard(DistributionRoute route) {
    // Determine if the route is active (not planned)
    bool isActive = route.status != 'Planlandı';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: isActive
          ? Colors.white
          : Colors.grey.shade200, // Faded background when inactive
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Distribution location name on the left
            Expanded(
              child: Text(
                route.routeName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isActive
                      ? const Color(0xFF333333)
                      : Colors.grey.shade500, // Faded text when inactive
                ),
              ),
            ),
            // Action icons on the right
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle switch for active/inactive with color based on state
                Switch(
                  value: isActive,
                  onChanged: (bool value) {
                    setState(() {
                      // Update the route status in place
                      _updateRouteStatus(route, value);
                    });
                  },
                  activeThumbColor: Colors.green, // Green when active
                  inactiveThumbColor: Colors.grey, // Grey when inactive
                  inactiveTrackColor:
                      Colors.grey.shade300, // Light grey track when inactive
                ),
                const SizedBox(width: 8),
                // Edit icon (matching stock screen style)
                _buildActionButton(
                  Icons.edit,
                  () {
                    // Handle edit action
                    _showEditDistributionPointDialog(route);
                  },
                ),
                const SizedBox(width: 8),
                // Delete icon (matching stock screen style)
                _buildActionButton(
                  Icons.delete,
                  () {
                    // Handle delete action
                    _showDeleteConfirmationDialog(route);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopDetails() {
    if (_selectedRoute == null) return const SizedBox.shrink();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedRoute = null;
                  });
                },
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 8),
              Text(
                _selectedRoute!.routeName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Devam Ediyor',
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: _stops.length,
            itemBuilder: (context, index) {
              return _buildStopCard(_stops[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStopCard(DistributionStop stop) {
    Color statusColor = Colors.grey;
    String statusText = 'Beklemede';
    IconData statusIcon = Icons.schedule;

    switch (stop.status) {
      case 'Beklemede':
        statusColor = Colors.grey;
        statusText = 'Beklemede';
        statusIcon = Icons.schedule;
        break;
      case 'Devam Ediyor':
        statusColor = Colors.orange;
        statusText = 'Devam Ediyor';
        statusIcon = Icons.delivery_dining;
        break;
      case 'Tamamlandı':
        statusColor = Colors.green;
        statusText = 'Tamamlandı';
        statusIcon = Icons.check_circle;
        break;
      case 'Atlandı':
        statusColor = Colors.red;
        statusText = 'Atlandı';
        statusIcon = Icons.cancel;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.location.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stop.location.address,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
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
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  stop.location.phone,
                  style: const TextStyle(fontSize: 14),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    // Handle call action
                  },
                  icon: const Icon(Icons.call, color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Ürünler:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ...stop.items
                .map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const SizedBox(width: 20),
                          Text(
                            '${item['product_name']}: ${item['quantity']} ${item['unit']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ))
                .toList(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    // Handle map action
                  },
                  icon: const Icon(Icons.map, size: 16),
                  label: const Text('Haritada Göster'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    // Handle complete stop action
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: stop.status == 'Tamamlandı'
                        ? Colors.grey
                        : const Color(0xFFFF6600),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    stop.status == 'Tamamlandı'
                        ? 'Tamamlandı'
                        : stop.status == 'Devam Ediyor'
                            ? 'Bitir'
                            : 'Başlat',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            'Harita Görünümü',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Dağıtım rotaları harita üzerinde gösterilecek',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement map view using google_maps_flutter or similar package
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6600),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Haritayı Aç'),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtsView() {
    // Load debts when this view is shown
    if (_shopDebts.isEmpty && !_isLoadingDebts) {
      _loadShopDebts();
    }

    if (_isLoadingDebts) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _shopDebts.length,
      itemBuilder: (context, index) {
        return _buildShopDebtCard(_shopDebts[index]);
      },
    );
  }

  // Add this new method for building shop debt cards
  Widget _buildShopDebtCard(ShopDebt debt) {
    // Calculate the remaining debt amount
    double remainingAmount = debt.amount - debt.paidAmount;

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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left side: Shop name and payment button
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Shop name on the left
                  Text(
                    debt.shopName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // "Ödeme Al" button below shop name
                  ElevatedButton(
                    onPressed: () {
                      // Handle payment action
                      _showPaymentDialog(debt);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6600),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Ödeme Al'),
                  ),
                ],
              ),
            ),
            // Right side: Price in red and document icon
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Price in red on the right side
                Text(
                  '${remainingAmount.toStringAsFixed(2)} TL',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 8),
                // Document icon below price information
                GestureDetector(
                  onTap: () {
                    // Show debt history
                    _showDebtHistory(debt);
                  },
                  child: const Icon(
                    Icons.description, // Document icon
                    color: Colors.grey,
                    size: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB() {
    if (_selectedTab == 0) {
      // For Dağıtım İşlemleri tab
      return FloatingActionButton.extended(
        onPressed: () {
          // Handle add new distribution route
          _showAddDistributionDialog();
        },
        backgroundColor: const Color(0xFFFF6600),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Yeni Dağıtım Gir'),
      );
    } else {
      // For Dağıtım Noktaları tab
      return FloatingActionButton.extended(
        onPressed: () {
          // Handle add new distribution point
          _showAddDistributionPointDialog();
        },
        backgroundColor: const Color(0xFFFF6600),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Yeni Nokta Ekle'),
      );
    }
  }

  void _showAddDistributionDialog() {
    // Navigate to the new AddDistributionScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddDistributionScreen(),
      ),
    );
  }

  void _showAddDistributionPointDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController latitudeController = TextEditingController();
    final TextEditingController longitudeController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController discountController =
        TextEditingController(text: '1');

    // Product prices - in a real app, this would come from a product list
    final Map<String, String> productPrices = {
      'Ekmek': 'Fiyat Yok',
      'Simit': '7.00 TL',
      'Poğaça': '12.00 TL',
    };

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Yeni Dağıtım Noktası Ekle'),
              content: Container(
                width: 500,
                height: 600,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Dağıtım Yeri Adı *',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Dağıtım yeri adını girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Telefon Numarası',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Telefon numarasını girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Adres',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Adresi girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Enlem',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: latitudeController,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: 'Enlem',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Boylam',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: longitudeController,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: 'Boylam',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Açıklama',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Açıklama girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Genel İskonto Oranı',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                          'Bu oran, özel fiyat tanımlanmamış ürünler için geçerlidir. 1 = İskonto yok.',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: discountController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Özel Fiyatlar',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...productPrices.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key),
                              SizedBox(
                                width: 100,
                                child: TextField(
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: entry.value,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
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
                    // Handle saving the new distribution point
                    // In a real app, you would validate inputs and save to backend
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Dağıtım noktası kaydedildi')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6600),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Noktayı Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Add this method to update route status
  void _updateRouteStatus(DistributionRoute route, bool activate) {
    // Find the route in the list and update its status
    for (int i = 0; i < _distributionPoints.length; i++) {
      if (_distributionPoints[i].id == route.id) {
        String newStatus = activate ? 'in_progress' : 'planned';

        _distributionPoints[i] = DistributionRoute(
          id: _distributionPoints[i].id,
          routeName: _distributionPoints[i].routeName,
          driverId: _distributionPoints[i].driverId,
          vehiclePlate: _distributionPoints[i].vehiclePlate,
          status: newStatus,
          startTime: _distributionPoints[i].startTime,
          estimatedEndTime: _distributionPoints[i].estimatedEndTime,
          actualEndTime: _distributionPoints[i].actualEndTime,
          createdAt: _distributionPoints[i].createdAt,
          stops: _distributionPoints[i].stops,
        );
        break;
      }
    }
  }

  // Add this method to show an edit dialog for distribution points
  void _showEditDistributionPointDialog(DistributionRoute route) {
    final TextEditingController nameController =
        TextEditingController(text: route.routeName);
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController latitudeController = TextEditingController();
    final TextEditingController longitudeController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController discountController =
        TextEditingController(text: '1');

    // Product prices - in a real app, this would come from a product list
    final Map<String, String> productPrices = {
      'Ekmek': 'Fiyat Yok',
      'Simit': '7.00 TL',
      'Poğaça': '12.00 TL',
    };

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Dağıtım Noktası Düzenle'),
              content: Container(
                width: 500,
                height: 600,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Dağıtım Yeri Adı *',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Dağıtım yeri adını girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Telefon Numarası',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Telefon numarasını girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Adres',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Adresi girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Enlem',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: latitudeController,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: 'Enlem',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Boylam',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: longitudeController,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: 'Boylam',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Açıklama',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Açıklama girin',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Genel İskonto Oranı',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                          'Bu oran, özel fiyat tanımlanmamış ürünler için geçerlidir. 1 = İskonto yok.',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: discountController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Özel Fiyatlar',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...productPrices.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key),
                              SizedBox(
                                width: 100,
                                child: TextField(
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: entry.value,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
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
                    // Handle saving the updated distribution point
                    // In a real app, you would validate inputs and save to backend
                    setState(() {
                      // Update the route with new name
                      _updateRouteName(route, nameController.text);
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Dağıtım noktası güncellendi')),
                    );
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
      },
    );
  }

  // Add this method to update route name
  void _updateRouteName(DistributionRoute route, String newName) {
    // Update in the distribution points list
    for (int i = 0; i < _distributionPoints.length; i++) {
      if (_distributionPoints[i].id == route.id) {
        _distributionPoints[i] = DistributionRoute(
          id: _distributionPoints[i].id,
          routeName: newName,
          driverId: _distributionPoints[i].driverId,
          vehiclePlate: _distributionPoints[i].vehiclePlate,
          status: _distributionPoints[i].status,
          startTime: _distributionPoints[i].startTime,
          estimatedEndTime: _distributionPoints[i].estimatedEndTime,
          actualEndTime: _distributionPoints[i].actualEndTime,
          createdAt: _distributionPoints[i].createdAt,
          stops: _distributionPoints[i].stops,
        );
        break;
      }
    }
  }

  // Add this method to show a delete confirmation dialog
  void _showDeleteConfirmationDialog(DistributionRoute route) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Silme Onayı'),
          content: Text(
            '"${route.routeName}" adlı dağıtım noktasını silmek istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  // Remove from distribution points list
                  _distributionPoints.removeWhere((r) => r.id == route.id);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Dağıtım noktası silindi')),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );
  }

  // Add this method to show a payment dialog
  void _showPaymentDialog(ShopDebt debt) {
    TextEditingController amountController = TextEditingController(
      text: debt.amount.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ödeme Al'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Dükkan: ${debt.shopName}'),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ödeme Tutarı (TL)',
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
                // Handle payment processing
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ödeme alındı')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6600),
                foregroundColor: Colors.white,
              ),
              child: const Text('Ödeme Yap'),
            ),
          ],
        );
      },
    );
  }

  // Add this method to show debt history
  void _showDebtHistory(ShopDebt debt) {
    // Show a simple dialog indicating this feature would show debt history
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${debt.shopName} - Borç Geçmişi'),
          content: const Text(
              'Bu alanda dükkanın borç geçmişi detayları gösterilecektir.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Kapat'),
            ),
          ],
        );
      },
    );
  }

  // Add this helper method for building action buttons (matching stock screen style)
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
}
