import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../models/complaint_model.dart';
import '../../models/machinery_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';
import '../monitoring/monitoring_dashboard_screen.dart';

/// Administrator Dashboard protected by role check in UI AND Firestore rules.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tabIndex = 0;
  String _userFilter = 'All';
  String _bookingFilter = 'All';

  Future<void> _logout() async {
    await context.read<AuthService>().logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;

    // Enforce admin-only access on the client (real enforcement lives in firestore.rules).
    if (user == null || !user.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const EmptyStateWidget(
          icon: Icons.lock_outline,
          title: 'Administrator Access Required',
          subtitle:
              'Only authorized HALA-MITRA administrators can access this dashboard. '
              'Admin roles must be assigned securely via Firebase Console / trusted Admin SDK.',
        ),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 900;

    final destinations = const [
      NavigationRailDestination(
        icon: Icon(Icons.analytics_outlined),
        selectedIcon: Icon(Icons.analytics),
        label: Text('Reports'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.verified_user_outlined),
        selectedIcon: Icon(Icons.verified_user),
        label: Text('Users'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.agriculture_outlined),
        selectedIcon: Icon(Icons.agriculture),
        label: Text('Machinery'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: Text('Bookings'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.support_agent_outlined),
        selectedIcon: Icon(Icons.support_agent),
        label: Text('Complaints'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.gps_fixed_outlined),
        selectedIcon: Icon(Icons.gps_fixed),
        label: Text('GPS'),
      ),
    ];

    Widget body;
    switch (_tabIndex) {
      case 0:
        body = _buildReportsOverview();
        break;
      case 1:
        body = _buildUsersTab();
        break;
      case 2:
        body = _buildMachineryTab();
        break;
      case 3:
        body = _buildBookingsTab();
        break;
      case 4:
        body = _buildComplaintsTab();
        break;
      default:
        body = const MonitoringDashboardScreen(embedded: true);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.primaryDark,
        title: const HalaMitraLogo(size: 32, lightText: true),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(
              child: StatusBadge(
                text: 'ADMIN',
                color: AppColors.primaryDark,
                backgroundColor: AppColors.primaryLight,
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
              landscapeOpacity: 0.22,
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
                  icon: Icon(Icons.analytics_outlined),
                  label: 'Reports',
                ),
                NavigationDestination(
                  icon: Icon(Icons.verified_user_outlined),
                  label: 'Users',
                ),
                NavigationDestination(
                  icon: Icon(Icons.agriculture_outlined),
                  label: 'Fleet',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Orders',
                ),
                NavigationDestination(
                  icon: Icon(Icons.support_agent_outlined),
                  label: 'Issues',
                ),
                NavigationDestination(
                  icon: Icon(Icons.gps_fixed_outlined),
                  label: 'GPS',
                ),
              ],
            ),
    );
  }

  Widget _buildReportsOverview() {
    final db = context.watch<DatabaseService>();
    final bookingService = context.watch<BookingService>();

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        db.getAllUsers(),
        db.getMachinery(),
        bookingService.getBookings(),
        db.getComplaints(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading system reports...');
        }
        final users = (snapshot.data?[0] as List<AppUser>?) ?? [];
        final machinery = (snapshot.data?[1] as List<MachineryModel>?) ?? [];
        final bookings = (snapshot.data?[2] as List<BookingModel>?) ?? [];
        final complaints = (snapshot.data?[3] as List<ComplaintModel>?) ?? [];

        final farmers = users.where((u) => u.isFarmer).length;
        final vendors = users.where((u) => u.isVendor).length;
        final unverifiedVendors =
            users.where((u) => u.isVendor && !u.isVerified).length;
        final pendingBookings = bookings
            .where((b) => b.status == AppConstants.statusPending)
            .length;
        final completedBookings = bookings
            .where((b) => b.status == AppConstants.statusCompleted)
            .length;

        final Map<String, int> categoryCounts = {};
        for (final m in machinery) {
          categoryCounts[m.category] = (categoryCounts[m.category] ?? 0) + 1;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Administrator Overview & Reports',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 3
                      : constraints.maxWidth >= 560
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
                          title: 'Registered Farmers',
                          value: '$farmers',
                          icon: Icons.people_outline,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Registered Vendors ($unverifiedVendors pending)',
                          value: '$vendors',
                          icon: Icons.storefront,
                          color: AppColors.info,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Total Machinery',
                          value: '${machinery.length}',
                          icon: Icons.agriculture,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Total Bookings',
                          value: '${bookings.length}',
                          icon: Icons.receipt_long,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Pending Bookings',
                          value: '$pendingBookings',
                          icon: Icons.pending_actions,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: 'Completed Bookings',
                          value: '$completedBookings',
                          icon: Icons.check_circle_outline,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Machinery Listings by Category',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    if (categoryCounts.isEmpty)
                      const Text('No machinery data available.')
                    else
                      ...categoryCounts.entries.map((e) {
                        final ratio = machinery.isEmpty
                            ? 0.0
                            : e.value / machinery.length;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.key),
                                  Text(
                                    '${e.value}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: AppColors.softGreen,
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Open complaints / disputes: ${complaints.where((c) => c.status != 'Resolved').length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUsersTab() {
    final db = context.watch<DatabaseService>();
    return FutureBuilder<List<AppUser>>(
      future: db.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading users...');
        }
        final allUsers = snapshot.data ?? [];
        final users = allUsers.where((u) {
          switch (_userFilter) {
            case 'Farmers':
              return u.isFarmer;
            case 'Vendors':
              return u.isVendor;
            case 'Pending Verification':
              return u.isVendor && !u.isVerified;
            default:
              return true;
          }
        }).toList();
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: users.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'User Management & Vendor Verification',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          'All',
                          'Farmers',
                          'Vendors',
                          'Pending Verification',
                        ].map((f) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: _userFilter == f,
                              selectedColor: AppColors.softGreen,
                              onSelected: (_) =>
                                  setState(() => _userFilter = f),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            }
            final u = users[index - 1];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.softGreen,
                  child: Icon(
                    u.isAdmin
                        ? Icons.admin_panel_settings
                        : u.isVendor
                            ? Icons.storefront
                            : Icons.agriculture,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(
                  u.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${u.role.toUpperCase()} • ${u.email}\n${u.locationText}',
                ),
                isThreeLine: true,
                trailing: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (u.isVendor)
                      u.isVerified
                          ? TextButton(
                              onPressed: () =>
                                  db.setVendorVerified(u.uid, false),
                              child: const Text('Verified ✓'),
                            )
                          : CustomButton(
                              label: 'Verify',
                              height: 34,
                              onPressed: () =>
                                  db.setVendorVerified(u.uid, true),
                            ),
                    if (!u.isAdmin)
                      Switch(
                        value: u.isActive,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) => db.setUserActive(u.uid, v),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMachineryTab() {
    final db = context.watch<DatabaseService>();
    return FutureBuilder<List<MachineryModel>>(
      future: db.getMachinery(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading all machinery...');
        }
        final list = snapshot.data ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: list.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text(
                  'All Machinery Listings',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              );
            }
            final m = list[index - 1];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                leading: Icon(
                  AppConstants.categoryIcon(m.category),
                  color: AppColors.primary,
                  size: 30,
                ),
                title: Text(
                  m.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Vendor: ${m.vendorName} • ${m.locationText}\n₹${m.pricePerHour.toStringAsFixed(0)}/hr • ₹${m.pricePerDay.toStringAsFixed(0)}/day',
                ),
                isThreeLine: true,
                trailing: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge.fromStatus(
                      m.isApproved ? 'Verified' : 'Unverified',
                    ),
                    IconButton(
                      tooltip: m.isApproved ? 'Hide listing' : 'Approve listing',
                      icon: Icon(
                        m.isApproved ? Icons.visibility : Icons.visibility_off,
                        color: m.isApproved
                            ? AppColors.primary
                            : AppColors.warning,
                      ),
                      onPressed: () =>
                          db.updateMachineryApproval(m.id, !m.isApproved),
                    ),
                    StatusBadge.fromStatus(
                      m.isAvailable ? 'Available' : 'Unavailable',
                    ),
                    IconButton(
                      tooltip: 'Delete machinery',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Remove Listing'),
                            content: Text('Delete "${m.name}" from HALA-MITRA?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) await db.deleteMachinery(m.id);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBookingsTab() {
    final bookingService = context.watch<BookingService>();
    final fmt = DateFormat('dd MMM yyyy');
    return FutureBuilder<List<BookingModel>>(
      future: bookingService.getBookings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading all bookings...');
        }
        final allBookings = snapshot.data ?? [];
        final bookings = _bookingFilter == 'All'
            ? allBookings
            : allBookings.where((b) => b.status == _bookingFilter).toList();
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: bookings.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'All System Bookings',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', ...AppConstants.bookingStatuses]
                            .map((s) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: _bookingFilter == s,
                              selectedColor: AppColors.softGreen,
                              onSelected: (_) =>
                                  setState(() => _bookingFilter = s),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (bookings.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: EmptyStateWidget(
                          icon: Icons.receipt_long_outlined,
                          title: 'No bookings match this filter',
                        ),
                      ),
                  ],
                ),
              );
            }
            final b = bookings[index - 1];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                title: Text(
                  b.machineryName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Farmer: ${b.farmerName} → Vendor: ${b.vendorName}\n${fmt.format(b.startDate)} – ${fmt.format(b.endDate)} • ₹${b.estimatedCost.toStringAsFixed(0)}',
                ),
                isThreeLine: true,
                trailing: StatusBadge.fromStatus(b.status),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildComplaintsTab() {
    final db = context.watch<DatabaseService>();
    return FutureBuilder<List<ComplaintModel>>(
      future: db.getComplaints(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading complaints...');
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.check_circle_outline,
            title: 'No complaints or disputes',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text(
                  'Complaints & Disputes',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              );
            }
            final c = items[index - 1];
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
                            c.subject,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        StatusBadge.fromStatus(c.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From: ${c.userName} (${c.userRole})',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(c.description),
                    if (c.adminRemarks.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Admin remarks: ${c.adminRemarks}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.primaryDark,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: AppConstants.complaintStatuses.map((status) {
                        return OutlinedButton(
                          onPressed: () => db.updateComplaintStatus(
                            c.id,
                            status,
                            status == 'Resolved'
                                ? 'Marked resolved by administrator.'
                                : 'Updated to $status.',
                          ),
                          child: Text(status),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
