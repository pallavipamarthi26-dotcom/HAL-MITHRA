import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../models/complaint_model.dart';
import '../../models/machinery_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/machinery_card.dart';
import '../../widgets/notifications_view.dart';
import '../../widgets/status_badge.dart';
import '../monitoring/monitoring_dashboard_screen.dart';
import 'machinery_detail_screen.dart';

/// Complete Farmer Dashboard with responsive sidebar/bottom navigation.
class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key});

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  int _tabIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedActivity = 'All';
  final _villageCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  DateTime? _filterDate;

  @override
  void dispose() {
    _villageCtrl.dispose();
    _districtCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await context.read<AuthService>().logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    final isWide = MediaQuery.of(context).size.width >= 900;

    final destinations = const [
      NavigationRailDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: Text('Dashboard'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.search),
        selectedIcon: Icon(Icons.search),
        label: Text('Search'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: Text('Bookings'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.gps_fixed_outlined),
        selectedIcon: Icon(Icons.gps_fixed),
        label: Text('Tracking'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.notifications_outlined),
        selectedIcon: Icon(Icons.notifications),
        label: Text('Alerts'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: Text('Profile'),
      ),
    ];

    Widget body;
    switch (_tabIndex) {
      case 0:
        body = _buildOverview();
        break;
      case 1:
        body = _buildSearchMachinery();
        break;
      case 2:
        body = _buildBookingsHistory();
        break;
      case 3:
        body = const MonitoringDashboardScreen(embedded: true);
        break;
      case 4:
        body = const NotificationsView();
        break;
      default:
        body = _buildProfileTab();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.primaryDark,
        title: const HalaMitraLogo(size: 32, lightText: true),
        actions: [
          if (user != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  isWide ? user.fullName : 'Farmer',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: AppColors.primaryLight),
            onPressed: _logout,
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              extended: MediaQuery.of(context).size.width >= 1150,
              destinations: destinations,
            ),
          if (isWide) const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: AgriBackground(
              landscapeOpacity: 0.25,
              child: Column(
                children: [
                  if (auth.isDemoMode)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: DemoBanner(),
                    ),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Bookings',
                ),
                NavigationDestination(
                  icon: Icon(Icons.gps_fixed_outlined),
                  label: 'GPS',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_outlined),
                  label: 'Alerts',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }

  Widget _buildOverview() {
    final user = context.watch<AuthService>().currentUser;
    final db = context.watch<DatabaseService>();
    final bookingService = context.watch<BookingService>();

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        db.getMachinery(),
        bookingService.getBookings(farmerId: user?.uid),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading farmer dashboard...');
        }
        final machinery = (snapshot.data?[0] as List<MachineryModel>?) ?? [];
        final bookings = (snapshot.data?[1] as List<BookingModel>?) ?? [];
        final availableCount = machinery.where((m) => m.isAvailable).length;
        final pendingCount = bookings
            .where((b) => b.status == AppConstants.statusPending)
            .length;
        final completedCount = bookings
            .where((b) => b.status == AppConstants.statusCompleted)
            .length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Green Welcome Banner with cartoon farmer illustration
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.16),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, bannerConstraints) {
                    final showSideBySide = bannerConstraints.maxWidth >= 560;
                    final greetingColumn = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'HALA-MITRA • FARMER PORTAL',
                            style: TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Welcome, ${user?.fullName ?? 'Farmer'}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Location: ${user?.locationText ?? 'Not set'}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () => setState(() => _tabIndex = 1),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primaryDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.search, size: 18),
                          label: const Text(
                            'Search Machinery',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    );

                    const illustration = AgriIllustration(
                      assetPath: 'assets/images/farmer_welcome.jpg',
                      width: 210,
                      height: 145,
                      fallbackIcon: Icons.agriculture,
                      borderRadius: 18,
                    );

                    if (showSideBySide) {
                      return Row(
                        children: [
                          Expanded(child: greetingColumn),
                          const SizedBox(width: 18),
                          illustration,
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        greetingColumn,
                        const SizedBox(height: 16),
                        const Center(child: illustration),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 800
                      ? 4
                      : constraints.maxWidth >= 500
                          ? 2
                          : 1;
                  final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Available Machinery',
                          value: '$availableCount',
                          icon: Icons.agriculture,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Total Bookings',
                          value: '${bookings.length}',
                          icon: Icons.receipt_long,
                          color: AppColors.info,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Pending Requests',
                          value: '$pendingCount',
                          icon: Icons.pending_actions,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Completed Rentals',
                          value: '$completedCount',
                          icon: Icons.check_circle_outline,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Featured Available Machinery',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _tabIndex = 1),
                    child: const Text('Search All'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _machineryGrid(machinery.take(4).toList()),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Bookings',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _tabIndex = 2),
                    child: const Text('View History'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (bookings.isEmpty)
                const EmptyStateWidget(
                  icon: Icons.event_note_outlined,
                  title: 'No bookings yet',
                  subtitle: 'Browse available machinery to send your first request.',
                )
              else
                ...bookings.take(3).map((b) => _bookingTile(b, allowCancel: false)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchMachinery() {
    final db = context.watch<DatabaseService>();
    final dateFmt = DateFormat('dd MMM yyyy');

    return FutureBuilder<List<MachineryModel>>(
      future: db.getMachinery(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading machinery...');
        }
        final all = snapshot.data ?? [];
        final filtered = all.where((m) {
          final q = _searchQuery.trim().toLowerCase();
          final matchesName = q.isEmpty ||
              m.name.toLowerCase().contains(q) ||
              m.model.toLowerCase().contains(q) ||
              m.description.toLowerCase().contains(q);
          final matchesCategory =
              _selectedCategory == 'All' || m.category == _selectedCategory;
          final matchesActivity = _selectedActivity == 'All' ||
              m.suitableActivities.contains(_selectedActivity);
          final v = _villageCtrl.text.trim().toLowerCase();
          final d = _districtCtrl.text.trim().toLowerCase();
          final matchesVillage =
              v.isEmpty || m.village.toLowerCase().contains(v);
          final matchesDistrict =
              d.isEmpty || m.district.toLowerCase().contains(d);
          return matchesName &&
              matchesCategory &&
              matchesActivity &&
              matchesVillage &&
              matchesDistrict;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search Agricultural Machinery',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _searchCtrl,
                      label: 'Search by machinery name or model',
                      prefixIcon: Icons.search,
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 210,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedActivity,
                            decoration: InputDecoration(
                              labelText: 'Activity',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            items: ['All', ...AppConstants.agriculturalActivities]
                                .map((a) => DropdownMenuItem(
                                      value: a,
                                      child: Text(a, overflow: TextOverflow.ellipsis),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedActivity = v);
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 175,
                          child: CustomTextField(
                            controller: _villageCtrl,
                            label: 'Village',
                            prefixIcon: Icons.home_outlined,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        SizedBox(
                          width: 175,
                          child: CustomTextField(
                            controller: _districtCtrl,
                            label: 'District',
                            prefixIcon: Icons.location_city_outlined,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        SizedBox(
                          width: 190,
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _filterDate ??
                                    DateTime.now().add(const Duration(days: 1)),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                              );
                              if (picked != null) {
                                setState(() => _filterDate = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Rental Date',
                                prefixIcon: const Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                              child: Text(
                                _filterDate == null
                                    ? 'Any date'
                                    : dateFmt.format(_filterDate!),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', ...AppConstants.machineryCategories]
                            .map((cat) {
                          final selected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: selected,
                              selectedColor: AppColors.softGreen,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${filtered.length} machine(s) found',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              if (filtered.isEmpty)
                const EmptyStateWidget(
                  icon: Icons.search_off,
                  title: 'No matching machinery found',
                  subtitle: 'Try clearing some filters or selecting "All".',
                )
              else
                _machineryGrid(filtered),
            ],
          ),
        );
      },
    );
  }

  Widget _machineryGrid(List<MachineryModel> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1050
            ? 3
            : constraints.maxWidth >= 620
                ? 2
                : 1;
        final w = (constraints.maxWidth - (cols - 1) * 14) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: items
              .map(
                (m) => SizedBox(
                  width: w,
                  child: MachineryCard(
                    machinery: m,
                    actionLabel: m.isAvailable ? 'Book / View' : 'View',
                    onTap: () async {
                      final booked = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MachineryDetailScreen(machinery: m),
                        ),
                      );
                      if (booked == true && mounted) {
                        setState(() => _tabIndex = 2);
                      }
                    },
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildBookingsHistory() {
    final user = context.watch<AuthService>().currentUser;
    final bookingService = context.watch<BookingService>();

    return FutureBuilder<List<BookingModel>>(
      future: bookingService.getBookings(farmerId: user?.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading booking history...');
        }
        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'No booking history yet',
            subtitle: 'Use Search Machinery to book a tractor or implement.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: bookings.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text(
                  'My Rental Bookings',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              );
            }
            return _bookingTile(bookings[index - 1], allowCancel: true);
          },
        );
      },
    );
  }

  Widget _bookingTile(BookingModel b, {required bool allowCancel}) {
    final fmt = DateFormat('dd MMM yyyy');
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    b.machineryName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusBadge.fromStatus(b.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Vendor: ${b.vendorName} • Activity: ${b.agriculturalActivity}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Dates: ${fmt.format(b.startDate)} – ${fmt.format(b.endDate)} (${b.totalDays} day${b.totalDays > 1 ? 's' : ''})',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Location: ${b.farmerLocation}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estimated: ₹${b.estimatedCost.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
                if (allowCancel && b.status == AppConstants.statusPending)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Cancel Request'),
                    onPressed: () async {
                      await context.read<BookingService>().updateBookingStatus(
                            booking: b,
                            newStatus: AppConstants.statusCancelled,
                            databaseService: context.read<DatabaseService>(),
                          );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Booking cancelled.')),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab() {
    final auth = context.watch<AuthService>();
    final l10n = context.watch<AppLocalizations>();
    final user = auth.currentUser;
    if (user == null) {
      return const EmptyStateWidget(
        icon: Icons.person_outline,
        title: 'Not signed in',
      );
    }

    final db = context.watch<DatabaseService>();
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Light-green profile card with cartoon farmer illustration
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.paleGreen, Color(0xFFD6F2D1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AgriIllustration(
                        assetPath: 'assets/images/farmer_avatar.jpg',
                        width: 78,
                        height: 78,
                        borderRadius: 39,
                        fallbackIcon: Icons.agriculture,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.fullName,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            StatusBadge.fromStatus('Farmer'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.phone_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Phone: ${user.phone}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Location: ${user.locationText}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Language selector (English / Telugu)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.language,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.tr('language'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const Spacer(),
                        ChoiceChip(
                          label: const Text('English'),
                          selected: !l10n.isTelugu,
                          onSelected: (_) => l10n.setLanguage('en'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('తెలుగు'),
                          selected: l10n.isTelugu,
                          onSelected: (_) => l10n.setLanguage('te'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      CustomButton(
                        label: 'Edit Profile',
                        icon: Icons.edit_outlined,
                        height: 40,
                        onPressed: () => _openEditFarmerProfileDialog(user),
                      ),
                      if (!auth.isDemoMode && !auth.isEmailVerified)
                        CustomButton(
                          label: 'Verify Email',
                          icon: Icons.mark_email_read_outlined,
                          height: 40,
                          color: AppColors.primaryDark,
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final ok = await auth.sendEmailVerification();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Verification email sent to ${user.email}.'
                                      : (auth.errorMessage ??
                                          'Could not send verification email.'),
                                ),
                              ),
                            );
                          },
                        ),
                      CustomButton(
                        label: l10n.tr('logout'),
                        icon: Icons.logout,
                        height: 40,
                        isOutlined: true,
                        color: AppColors.primaryDark,
                        onPressed: _logout,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Raise a Complaint or Support Request',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: subjectCtrl,
                    label: 'Subject',
                    prefixIcon: Icons.subject,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: descCtrl,
                    label: 'Description',
                    maxLines: 3,
                    prefixIcon: Icons.feedback_outlined,
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    label: 'Submit Complaint',
                    icon: Icons.send,
                    onPressed: () async {
                      if (subjectCtrl.text.trim().isEmpty ||
                          descCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill both subject and description.'),
                          ),
                        );
                        return;
                      }
                      final messenger = ScaffoldMessenger.of(context);
                      await db.submitComplaint(
                        ComplaintModel(
                          id: '',
                          userId: user.uid,
                          userName: user.fullName,
                          userRole: user.role,
                          subject: subjectCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          createdAt: DateTime.now(),
                        ),
                      );
                      subjectCtrl.clear();
                      descCtrl.clear();
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Complaint submitted for Admin review.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'My Submitted Complaints',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<ComplaintModel>>(
              future: db.getComplaints(userId: user.uid),
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Card(
                    elevation: 0,
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No complaints submitted yet.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }
                return Column(
                  children: items
                      .map(
                        (c) => Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: ListTile(
                            title: Text(
                              c.subject,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              c.adminRemarks.isNotEmpty
                                  ? '${c.description}\nAdmin: ${c.adminRemarks}'
                                  : c.description,
                            ),
                            isThreeLine: c.adminRemarks.isNotEmpty,
                            trailing: StatusBadge.fromStatus(c.status),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditFarmerProfileDialog(dynamic user) async {
    final nameCtrl = TextEditingController(text: user.fullName as String);
    final phoneCtrl = TextEditingController(text: user.phone as String);
    final villageCtrl = TextEditingController(text: user.village as String);
    final districtCtrl = TextEditingController(text: user.district as String);
    final stateCtrl = TextEditingController(text: user.state as String);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Farmer Profile'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(controller: nameCtrl, label: 'Full Name'),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: phoneCtrl,
                  label: 'Mobile Number',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                CustomTextField(controller: villageCtrl, label: 'Village'),
                const SizedBox(height: 10),
                CustomTextField(controller: districtCtrl, label: 'District'),
                const SizedBox(height: 10),
                CustomTextField(controller: stateCtrl, label: 'State'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          CustomButton(
            label: 'Save',
            onPressed: () async {
              final ok = await context.read<AuthService>().updateProfile(
                    fullName: nameCtrl.text,
                    phone: phoneCtrl.text,
                    village: villageCtrl.text,
                    district: districtCtrl.text,
                    state: stateCtrl.text,
                  );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok ? 'Profile updated.' : 'Could not update profile.',
                  ),
                  backgroundColor: ok ? AppColors.success : AppColors.error,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
