import 'package:flutter/material.dart';
import '../services/database_service.dart';

// Responsive helper class
class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 768 &&
        MediaQuery.of(context).size.width < 1024;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  static double getResponsiveValue(
    BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }

  static int getGridCrossAxisCount(BuildContext context) {
    if (isMobile(context)) return 2;
    if (isTablet(context)) return 3;
    return 4;
  }

  static double getCardAspectRatio(BuildContext context) {
    if (isMobile(context)) return 1.2;
    if (isTablet(context)) return 1.1;
    return 1.0;
  }
}

// Activity data model
class Activity {
  final IconData icon;
  final Color iconColor;
  final String description;
  final String timeAgo;

  Activity({
    required this.icon,
    required this.iconColor,
    required this.description,
    required this.timeAgo,
  });
}

// KPI data model
class KPIData {
  final String title;
  final String value;
  final Color valueColor;
  final IconData icon;

  KPIData({
    required this.title,
    required this.value,
    required this.valueColor,
    required this.icon,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 0; // 0: Genel Bakış, 1: Son İşlemler, 2: Rapor

  // Activities (will be populated from database)
  List<Activity> _activities = [];
  bool _activitiesLoading = false;

  // KPI data (will be populated from database)
  List<KPIData> _kpiData = [
    KPIData(
      title: 'Bugünkü Satış',
      value: '0 TL',
      valueColor: Colors.green,
      icon: Icons.trending_up,
    ),
    KPIData(
      title: 'Aktif Sipariş',
      value: '0',
      valueColor: Colors.orange,
      icon: Icons.shopping_cart,
    ),
    KPIData(
      title: 'Tamamlanan',
      value: '0',
      valueColor: Colors.blue,
      icon: Icons.check_circle,
    ),
    KPIData(
      title: 'İptal Edilen',
      value: '0',
      valueColor: Colors.red,
      icon: Icons.cancel,
    ),
  ];
  bool _kpiLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    // Load KPI data
    setState(() {
      _kpiLoading = true;
    });

    try {
      final kpiData = await DatabaseService.getDashboardKPIs();

      setState(() {
        _kpiData = [
          KPIData(
            title: 'Bugünkü Satış',
            value: '${kpiData['todaySales']?.toStringAsFixed(2) ?? '0'} TL',
            valueColor: Colors.green,
            icon: Icons.trending_up,
          ),
          KPIData(
            title: 'Aktif Sipariş',
            value: (kpiData['activeOrders'] ?? 0).toString(),
            valueColor: Colors.orange,
            icon: Icons.shopping_cart,
          ),
          KPIData(
            title: 'Tamamlanan',
            value: (kpiData['completedToday'] ?? 0).toString(),
            valueColor: Colors.blue,
            icon: Icons.check_circle,
          ),
          KPIData(
            title: 'İptal Edilen',
            value: (kpiData['cancelledToday'] ?? 0).toString(),
            valueColor: Colors.red,
            icon: Icons.cancel,
          ),
        ];
        _kpiLoading = false;
      });
    } catch (e) {
      setState(() {
        _kpiLoading = false;
      });
      // Handle error
      // Log error appropriately in a real implementation
    }

    // Load activities data
    setState(() {
      _activitiesLoading = true;
    });

    try {
      final activitiesData = await DatabaseService.getRecentActivities();

      // Convert activitiesData to Activity objects
      final activities = <Activity>[];

      // Add sales activities
      if (activitiesData['sales'] != null) {
        for (var sale in activitiesData['sales']) {
          activities.add(Activity(
            icon: Icons.shopping_cart,
            iconColor: Colors.green,
            description:
                'Yeni satış: ${(sale['total'] as num?)?.toStringAsFixed(2) ?? '0'} TL',
            timeAgo: 'Az önce',
          ));
        }
      }

      // Add production activities
      if (activitiesData['production'] != null) {
        for (var production in activitiesData['production']) {
          activities.add(Activity(
            icon: Icons.factory,
            iconColor: Colors.blue,
            description:
                'Üretim planı güncellendi: ${production['product']?['name'] ?? 'Bilinmeyen ürün'}',
            timeAgo: 'Az önce',
          ));
        }
      }

      setState(() {
        _activities = activities;
        _activitiesLoading = false;
      });
    } catch (e) {
      setState(() {
        _activitiesLoading = false;
      });
      // Handle error
      // Log error appropriately in a real implementation
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5ED), // Light beige background
      body: Column(
        children: [
          _buildHeader(),
          _buildMainTabs(),
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      // Removed bottomNavigationBar since it's now handled at the app level
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 50,
          tablet: 60,
          desktop: 70,
        ),
        bottom: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 30,
          tablet: 40,
          desktop: 50,
        ),
        left: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 20,
          tablet: 40,
          desktop: 60,
        ),
        right: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 20,
          tablet: 40,
          desktop: 60,
        ),
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF8C00), Color(0xFFFFA500)], // Orange gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hoş Geldiniz!',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 36,
                tablet: 42,
                desktop: 48,
              ),
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveValue(
              context,
              mobile: 8,
              tablet: 12,
              desktop: 16,
            ),
          ),
          Text(
            'Fırın Yönetim Sistemi',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 20,
                tablet: 24,
                desktop: 28,
              ),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTabs() {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 20.0,
          tablet: 24.0,
          desktop: 28.0,
        ),
        horizontal: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 16.0,
          tablet: 32.0,
          desktop: 48.0,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedTab = 0;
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
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Genel Bakış',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getResponsiveValue(
                      context,
                      mobile: 16,
                      tablet: 18,
                      desktop: 20,
                    ),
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
                    _selectedTab = 1;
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
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Son İşlemler',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getResponsiveValue(
                      context,
                      mobile: 16,
                      tablet: 18,
                      desktop: 20,
                    ),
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
                    _selectedTab = 2;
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
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Rapor',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getResponsiveValue(
                      context,
                      mobile: 16,
                      tablet: 18,
                      desktop: 20,
                    ),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewContent();
      case 1:
        return _buildActivitiesContent();
      case 2:
        return _buildReportsContent();
      default:
        return _buildOverviewContent();
    }
  }

  Widget _buildOverviewContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveHelper.getResponsiveValue(
            context,
            mobile: 16.0,
            tablet: 24.0,
            desktop: 32.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Genel Bakış',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getResponsiveValue(
                      context,
                      mobile: 24,
                      tablet: 28,
                      desktop: 32,
                    ),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF333333),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: const Color(0xFFFF6600)),
                  onPressed: _loadDashboardData,
                ),
              ],
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 16,
                tablet: 20,
                desktop: 24,
              ),
            ),
            _buildKPICards(),
          ],
        ),
      ),
    );
  }

  Widget _buildKPICards() {
    if (_kpiLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFFF6600)),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ResponsiveHelper.getGridCrossAxisCount(context),
        crossAxisSpacing: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 16,
          tablet: 20,
          desktop: 24,
        ),
        mainAxisSpacing: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 16,
          tablet: 20,
          desktop: 24,
        ),
        childAspectRatio: ResponsiveHelper.getCardAspectRatio(context),
      ),
      itemCount: _kpiData.length,
      itemBuilder: (context, index) {
        final kpi = _kpiData[index];
        return _buildKPICard(kpi);
      },
    );
  }

  Widget _buildKPICard(KPIData kpi) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        onPressed: () {
          // Handle KPI card tap if needed
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF333333),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              kpi.icon,
              color: kpi.valueColor,
              size: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 32,
                tablet: 36,
                desktop: 40,
              ),
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 8,
                tablet: 10,
                desktop: 12,
              ),
            ),
            Text(
              kpi.value,
              style: TextStyle(
                fontSize: ResponsiveHelper.getResponsiveValue(
                  context,
                  mobile: 28,
                  tablet: 32,
                  desktop: 36,
                ),
                fontWeight: FontWeight.bold,
                color: kpi.valueColor,
              ),
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 4,
                tablet: 6,
                desktop: 8,
              ),
            ),
            Text(
              kpi.title,
              style: TextStyle(
                fontSize: ResponsiveHelper.getResponsiveValue(
                  context,
                  mobile: 14,
                  tablet: 16,
                  desktop: 18,
                ),
                color: const Color(0xFF333333),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitiesContent() {
    if (_activitiesLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFFF6600)),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveHelper.getResponsiveValue(
            context,
            mobile: 16.0,
            tablet: 24.0,
            desktop: 32.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Son İşlemler',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getResponsiveValue(
                      context,
                      mobile: 24,
                      tablet: 28,
                      desktop: 32,
                    ),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF333333),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: const Color(0xFFFF6600)),
                  onPressed: _loadDashboardData,
                ),
              ],
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 16,
                tablet: 20,
                desktop: 24,
              ),
            ),
            ..._activities
                .map((activity) => _buildActivityCard(activity))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(Activity activity) {
    return Card(
      margin: EdgeInsets.only(
        bottom: ResponsiveHelper.getResponsiveValue(
          context,
          mobile: 12,
          tablet: 16,
          desktop: 20,
        ),
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveHelper.getResponsiveValue(
            context,
            mobile: 16.0,
            tablet: 20.0,
            desktop: 24.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              activity.icon,
              color: activity.iconColor,
              size: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 28,
                tablet: 32,
                desktop: 36,
              ),
            ),
            SizedBox(
              width: ResponsiveHelper.getResponsiveValue(
                context,
                mobile: 16,
                tablet: 20,
                desktop: 24,
              ),
            ),
            Expanded(
              child: Text(
                activity.description,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveValue(
                    context,
                    mobile: 16,
                    tablet: 18,
                    desktop: 20,
                  ),
                  color: const Color(0xFF333333),
                ),
              ),
            ),
            Text(
              activity.timeAgo,
              style: TextStyle(
                fontSize: ResponsiveHelper.getResponsiveValue(
                  context,
                  mobile: 14,
                  tablet: 16,
                  desktop: 18,
                ),
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rapor',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 16),
            _buildPeriodTabs(),
            const SizedBox(height: 20),
            _buildReportCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodTabs() {
    final periods = ['Günlük', 'Haftalık', 'Aylık', 'Yıllık'];
    return Row(
      children: periods.map((period) {
        bool isSelected = period == 'Aylık'; // Default selected
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFF6600) : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                period,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF333333),
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReportCards() {
    final reports = [
      'Üretim Raporu',
      'Kasa Raporu',
      'Dağıtım Raporu',
      'Muhasebe Raporu',
    ];

    return Column(
      children: reports.map((report) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.white,
          child: ListTile(
            title: Text(
              report,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // Handle report tap
            },
          ),
        );
      }).toList(),
    );
  }
}
