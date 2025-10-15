import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/stock_screen.dart';
import '../screens/production_screen.dart';
import '../screens/cash_register_screen.dart';
import '../screens/distribution_screen.dart';
import '../screens/accounting_screen.dart';
import '../screens/system_screen.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with TickerProviderStateMixin {
  int _currentIndex = 3; // Default to dashboard/home
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isHovering = false;
  bool _isHomeSelected = true; // Track if home is selected

  final List<Widget> _screens = [
    const StockScreen(),
    ProductionScreen(), // StatefulWidget, can't be const
    CashRegisterScreen(), // StatefulWidget, can't be const
    const DashboardScreen(),
    const DistributionScreen(),
    const AccountingScreen(), // Placeholder - you'll need to create this
    const SystemScreen(), // Placeholder - you'll need to create this
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    // Start with the button scaled up since we're on the home screen
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _buildBottomNavigationBar(),
          // 🔹 Floating Ana Sayfa Butonu
          Positioned(
            top: -25,
            child: MouseRegion(
              onEnter: (_) => setState(() => _isHovering = true),
              onExit: (_) => setState(() => _isHovering = false),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _currentIndex = 3; // Ana sayfa index
                    _isHomeSelected = true;
                    _isHovering = false; // Reset hover state on tap
                  });
                  _animationController.forward(); // Scale up and stay scaled
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: _isHovering
                              ? const Color(
                                  0xFFE65100) // Darker orange when hovering
                              : (_isHomeSelected
                                  ? const Color(
                                      0xFFFF9800) // Normal orange when selected
                                  : const Color(0xFFFF9800)), // Normal orange
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _isHovering
                                ? const Color(
                                    0xFFE65100) // Darker orange border when hovering
                                : (_isHomeSelected
                                    ? const Color(
                                        0xFFFF9800) // Normal orange border when selected
                                    : const Color(
                                        0xFFFF9800)), // Normal orange border
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.home_filled,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ana Sayfa',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: _isHomeSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: _isHomeSelected
                            ? const Color(0xFFFF9800)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F5ED),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            if (index == 3) {
              // Navigating to home screen
              _isHomeSelected = true;
              _animationController.forward(); // Scale up and stay scaled
            } else {
              // Navigating away from home screen
              _isHomeSelected = false;
              _animationController.reverse(); // Scale down
            }
          });
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFFF9800),
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Stok',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build_outlined),
            label: 'Üretim',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Kasa',
          ),
          BottomNavigationBarItem(
            icon: SizedBox.shrink(), // Ana sayfa ortada, burada boş bırakıyoruz
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            label: 'Dağıtım',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Muhasebe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Sistem',
          ),
        ],
      ),
    );
  }
}
