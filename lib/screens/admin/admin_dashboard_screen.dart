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
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../../widgets/language_switcher.dart';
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
    final l10n = context.watch<AppLocalizations>();
    final user = auth.currentUser;

    // Enforce admin-only access on the client (real enforcement lives in firestore.rules).
    if (user == null || !user.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(l10n.tr('admin_login_title'))),
        body: EmptyStateWidget(
          icon: Icons.lock_outline,
          title: l10n.tr('admin_access_required'),
          subtitle: l10n.tr('admin_access_sub'),
        ),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 900;

    final destinations = [
      NavigationRailDestination(
        icon: const Icon(Icons.analytics_outlined),
        selectedIcon: const Icon(Icons.analytics),
        label: Text(l10n.tr('nav_reports')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.verified_user_outlined),
        selectedIcon: const Icon(Icons.verified_user),
        label: Text(l10n.tr('nav_users')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.agriculture_outlined),
        selectedIcon: const Icon(Icons.agriculture),
        label: Text(l10n.tr('nav_machinery')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.receipt_long_outlined),
        selectedIcon: const Icon(Icons.receipt_long),
        label: Text(l10n.tr('nav_bookings')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.support_agent_outlined),
        selectedIcon: const Icon(Icons.support_agent),
        label: Text(l10n.tr('nav_complaints')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.gps_fixed_outlined),
        selectedIcon: const Icon(Icons.gps_fixed),
        label: Text(l10n.tr('nav_gps')),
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
          const Center(child: LanguageSwitcher(darkBackground: true)),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(
              child: StatusBadge(
                text: 'Admin',
                color: AppColors.primaryDark,
                backgroundColor: AppColors.primaryLight,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.tr('logout'),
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
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.analytics_outlined),
                  label: l10n.tr('nav_reports'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.verified_user_outlined),
                  label: l10n.tr('nav_users'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.agriculture_outlined),
                  label: l10n.tr('nav_fleet'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: l10n.tr('nav_orders'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.support_agent_outlined),
                  label: l10n.tr('nav_issues'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.gps_fixed_outlined),
                  label: l10n.tr('nav_gps'),
                ),
              ],
            ),
    );
  }

  Widget _buildReportsOverview() {
    final db = context.watch<DatabaseService>();
    final bookingService = context.watch<BookingService>();
    final l10n = context.watch<AppLocalizations>();

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        db.getAllUsers(),
        db.getMachinery(),
        bookingService.getBookings(),
        db.getComplaints(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_reports'));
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
              Text(
                l10n.tr('admin_overview_reports'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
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
                          title: l10n.tr('registered_farmers'),
                          value: '$farmers',
                          icon: Icons.people_outline,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.trParams('registered_vendors_pending', {
                            'count': '$unverifiedVendors',
                          }),
                          value: '$vendors',
                          icon: Icons.storefront,
                          color: AppColors.info,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('total_machinery'),
                          value: '${machinery.length}',
                          icon: Icons.agriculture,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('total_bookings'),
                          value: '${bookings.length}',
                          icon: Icons.receipt_long,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('pending_bookings'),
                          value: '$pendingBookings',
                          icon: Icons.pending_actions,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('completed_bookings'),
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
                    Text(
                      l10n.tr('machinery_by_category'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (categoryCounts.isEmpty)
                      Text(l10n.tr('no_machinery_data'))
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
                                  Text(l10n.trCategory(e.key)),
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
                l10n.trParams('open_complaints_count', {
                  'count':
                      '${complaints.where((c) => c.status != 'Resolved').length}',
                }),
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
    final l10n = context.watch<AppLocalizations>();
    return FutureBuilder<List<AppUser>>(
      future: db.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_users'));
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
                    Text(
                      l10n.tr('user_management_title'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: {
                          'All': l10n.tr('filter_all'),
                          'Farmers': l10n.tr('filter_farmers'),
                          'Vendors': l10n.tr('filter_vendors'),
                          'Pending Verification':
                              l10n.tr('filter_pending_verification'),
                        }.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(entry.value),
                              selected: _userFilter == entry.key,
                              selectedColor: AppColors.softGreen,
                              onSelected: (_) =>
                                  setState(() => _userFilter = entry.key),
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
                  '${l10n.trStatus(u.role)} • ${u.email}\n${u.locationText}',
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
                              child: Text(l10n.tr('verified_check')),
                            )
                          : CustomButton(
                              label: l10n.tr('verify'),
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
    final l10n = context.watch<AppLocalizations>();
    return FutureBuilder<List<MachineryModel>>(
      future: db.getMachinery(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_all_machinery'));
        }
        final list = snapshot.data ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: list.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  l10n.tr('all_machinery_listings'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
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
                  '${l10n.tr('vendor_label')}: ${m.vendorName} • ${m.locationText}\n₹${m.pricePerHour.toStringAsFixed(0)}${l10n.tr('per_hour')} • ₹${m.pricePerDay.toStringAsFixed(0)}${l10n.tr('per_day')}',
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
                      tooltip: m.isApproved
                          ? l10n.tr('hide_listing')
                          : l10n.tr('approve_listing'),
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
                      tooltip: l10n.tr('delete'),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l10n.tr('remove_listing')),
                            content: Text(
                              l10n.trParams(
                                'confirm_admin_delete',
                                {'name': m.name},
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(l10n.tr('cancel')),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(
                                  l10n.tr('delete'),
                                  style: const TextStyle(color: AppColors.error),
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
    final l10n = context.watch<AppLocalizations>();
    final fmt = DateFormat('dd MMM yyyy');
    return FutureBuilder<List<BookingModel>>(
      future: bookingService.getBookings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_all_bookings'));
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
                    Text(
                      l10n.tr('all_system_bookings'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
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
                              label: Text(
                                s == 'All'
                                    ? l10n.tr('filter_all')
                                    : l10n.trStatus(s),
                              ),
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
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: EmptyStateWidget(
                          icon: Icons.receipt_long_outlined,
                          title: l10n.tr('no_bookings_filter'),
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
                  '${l10n.tr('farmer_label')}: ${b.farmerName} → ${l10n.tr('vendor_label')}: ${b.vendorName}\n${fmt.format(b.startDate)} – ${fmt.format(b.endDate)} • ₹${b.estimatedCost.toStringAsFixed(0)}',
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
    final l10n = context.watch<AppLocalizations>();
    return FutureBuilder<List<ComplaintModel>>(
      future: db.getComplaints(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_complaints'));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.check_circle_outline,
            title: l10n.tr('no_complaints_disputes'),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  l10n.tr('complaints_disputes'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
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
                      l10n.trParams('from_user', {
                        'name': c.userName,
                        'role': l10n.trStatus(c.userRole),
                      }),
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
                        l10n.trParams('admin_remarks', {
                          'remarks': c.adminRemarks,
                        }),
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
                          child: Text(l10n.trStatus(status)),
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
