import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../models/machinery_model.dart';
import '../../models/maintenance_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/database_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../../widgets/language_switcher.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/notifications_view.dart';
import '../../widgets/status_badge.dart';
import '../monitoring/monitoring_dashboard_screen.dart';

/// Complete Vendor / Custom Hiring Centre (CHC) Dashboard.
class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  int _tabIndex = 0;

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
    final isWide = MediaQuery.of(context).size.width >= 900;

    final destinations = [
      NavigationRailDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard),
        label: Text(l10n.tr('nav_overview')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.agriculture_outlined),
        selectedIcon: const Icon(Icons.agriculture),
        label: Text(l10n.tr('nav_machinery')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.inbox_outlined),
        selectedIcon: const Icon(Icons.inbox),
        label: Text(l10n.tr('nav_bookings')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.build_outlined),
        selectedIcon: const Icon(Icons.build),
        label: Text(l10n.tr('nav_maintenance')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.gps_fixed_outlined),
        selectedIcon: const Icon(Icons.gps_fixed),
        label: Text(l10n.tr('nav_monitoring')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.notifications_outlined),
        selectedIcon: const Icon(Icons.notifications),
        label: Text(l10n.tr('nav_alerts')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person),
        label: Text(l10n.tr('nav_profile')),
      ),
    ];

    Widget body;
    switch (_tabIndex) {
      case 0:
        body = _buildOverview();
        break;
      case 1:
        body = _buildMachineryTab();
        break;
      case 2:
        body = _buildBookingsTab();
        break;
      case 3:
        body = _buildMaintenanceTab();
        break;
      case 4:
        body = const MonitoringDashboardScreen(embedded: true);
        break;
      case 5:
        body = const NotificationsView();
        break;
      default:
        body = _buildVendorProfileTab();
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
          if (user != null && isWide)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user.organizationName.isNotEmpty
                          ? user.organizationName
                          : user.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge.fromStatus(
                      user.isVerified ? 'Verified' : 'Unverified',
                    ),
                  ],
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
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.dashboard_outlined),
                  label: l10n.tr('nav_home'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.agriculture_outlined),
                  label: l10n.tr('nav_fleet'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.inbox_outlined),
                  label: l10n.tr('nav_orders'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.build_outlined),
                  label: l10n.tr('nav_service'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.gps_fixed_outlined),
                  label: l10n.tr('nav_gps'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.notifications_outlined),
                  label: l10n.tr('nav_alerts'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  label: l10n.tr('nav_profile'),
                ),
              ],
            ),
    );
  }

  Widget _buildOverview() {
    final user = context.watch<AuthService>().currentUser;
    final db = context.watch<DatabaseService>();
    final bookingService = context.watch<BookingService>();
    final l10n = context.watch<AppLocalizations>();

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        db.getMachinery(vendorId: user?.uid),
        bookingService.getBookings(vendorId: user?.uid),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_vendor_overview'));
        }
        final machinery = (snapshot.data?[0] as List<MachineryModel>?) ?? [];
        final bookings = (snapshot.data?[1] as List<BookingModel>?) ?? [];
        final available = machinery.where((m) => m.isAvailable).length;
        final bookedOrBusy = machinery.length - available;
        final pending = bookings
            .where((b) => b.status == AppConstants.statusPending)
            .length;
        final completed = bookings
            .where((b) => b.status == AppConstants.statusCompleted)
            .length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Green Welcome Banner with cartoon vendor/CHC shop illustration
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
                          child: Text(
                            l10n.tr('vendor_portal'),
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.trParams('vendor_dashboard_title', {
                            'name': user?.organizationName.isNotEmpty == true
                                ? user!.organizationName
                                : (user?.fullName ?? 'CHC'),
                          }),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${l10n.tr('manager_label')}: ${user?.fullName ?? ''} • ${user?.locationText ?? ''}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            StatusBadge.fromStatus(
                              user?.isVerified == true
                                  ? 'Verified'
                                  : 'Unverified',
                            ),
                          ],
                        ),
                      ],
                    );

                    const illustration = AgriIllustration(
                      assetPath: 'assets/images/vendor_chc_shop.jpg',
                      width: 210,
                      height: 145,
                      fallbackIcon: Icons.storefront,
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
                  final cols = constraints.maxWidth >= 900
                      ? 5
                      : constraints.maxWidth >= 600
                          ? 3
                          : 2;
                  final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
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
                          title: l10n.tr('available'),
                          value: '$available',
                          icon: Icons.check_circle_outline,
                          color: AppColors.success,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('booked_busy'),
                          value: '$bookedOrBusy',
                          icon: Icons.event_busy,
                          color: AppColors.error,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('pending_requests'),
                          value: '$pending',
                          icon: Icons.pending_actions,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: StatCard(
                          title: l10n.tr('completed'),
                          value: '$completed',
                          icon: Icons.task_alt,
                          color: AppColors.info,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  CustomButton(
                    label: l10n.tr('register_new_machinery'),
                    icon: Icons.add,
                    onPressed: _openAddMachineryDialog,
                  ),
                  CustomButton(
                    label: l10n.tr('manage_booking_requests'),
                    icon: Icons.inbox_outlined,
                    isOutlined: true,
                    onPressed: () => setState(() => _tabIndex = 2),
                  ),
                  CustomButton(
                    label: l10n.tr('log_maintenance'),
                    icon: Icons.build_outlined,
                    isOutlined: true,
                    onPressed: () => setState(() => _tabIndex = 3),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMachineryTab() {
    final user = context.watch<AuthService>().currentUser;
    final db = context.watch<DatabaseService>();
    final l10n = context.watch<AppLocalizations>();

    return FutureBuilder<List<MachineryModel>>(
      future: db.getMachinery(vendorId: user?.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_your_machinery'));
        }
        final list = snapshot.data ?? [];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.tr('my_machinery_fleet'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  CustomButton(
                    label: l10n.tr('add_machinery'),
                    icon: Icons.add,
                    onPressed: _openAddMachineryDialog,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                EmptyStateWidget(
                  icon: Icons.agriculture_outlined,
                  title: l10n.tr('no_machinery_added'),
                  subtitle: l10n.tr('tap_add_machinery'),
                )
              else
                ...list.map(
                  (m) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.softGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: m.imageUrl.isNotEmpty
                                ? Image.network(
                                    m.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      AppConstants.categoryIcon(m.category),
                                      color: AppColors.primary,
                                    ),
                                  )
                                : Icon(
                                    AppConstants.categoryIcon(m.category),
                                    color: AppColors.primary,
                                    size: 30,
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${m.category} • ₹${m.pricePerHour.toStringAsFixed(0)}/hr • ₹${m.pricePerDay.toStringAsFixed(0)}/day',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  m.locationText,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Switch(
                                value: m.isAvailable,
                                activeThumbColor: AppColors.primary,
                                onChanged: (val) async {
                                  await db.updateMachineryAvailability(
                                    m.id,
                                    val,
                                  );
                                },
                              ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StatusBadge.fromStatus(
                                      m.isAvailable ? 'Available' : 'Unavailable',
                                    ),
                                    IconButton(
                                      tooltip: l10n.tr('edit'),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                      onPressed: () =>
                                          _openAddMachineryDialog(existing: m),
                                    ),
                                    IconButton(
                                      tooltip: l10n.tr('delete'),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppColors.error,
                                        size: 20,
                                      ),
                                      onPressed: () async {
                                        final messenger =
                                            ScaffoldMessenger.of(context);
                                        final confirmed = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: Text(
                                              l10n.tr('remove_machinery'),
                                            ),
                                            content: Text(
                                              l10n.trParams(
                                                'confirm_delete_machinery',
                                                {'name': m.name},
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, false),
                                                child: Text(l10n.tr('cancel')),
                                              ),
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, true),
                                                child: Text(
                                                  l10n.tr('delete'),
                                                  style: const TextStyle(
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirmed != true) return;
                                        await db.deleteMachinery(m.id);
                                        messenger.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.tr('machinery_removed'),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openAddMachineryDialog({MachineryModel? existing}) async {
    final user = context.read<AuthService>().currentUser;
    if (user == null) return;
    final isEditing = existing != null;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final modelCtrl = TextEditingController(text: existing?.model ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final specsCtrl =
        TextEditingController(text: existing?.specifications ?? '');
    final hourCtrl = TextEditingController(
      text: existing != null ? existing.pricePerHour.toStringAsFixed(0) : '',
    );
    final dayCtrl = TextEditingController(
      text: existing != null ? existing.pricePerDay.toStringAsFixed(0) : '',
    );
    final villageCtrl =
        TextEditingController(text: existing?.village ?? user.village);
    final districtCtrl =
        TextEditingController(text: existing?.district ?? user.district);
    final stateCtrl =
        TextEditingController(text: existing?.state ?? user.state);
    final deviceCtrl = TextEditingController(text: existing?.deviceId ?? '');
    String category = existing?.category ?? AppConstants.machineryCategories.first;
    bool isAvailable = existing?.isAvailable ?? true;
    Uint8List? pickedImageBytes;
    String? pickedImageName;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Machinery' : 'Register New Machinery'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      controller: nameCtrl,
                      label: 'Machinery Name',
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: AppConstants.machineryCategories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => category = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: modelCtrl,
                      label: 'Model / HP',
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: descCtrl,
                      label: 'Description',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: specsCtrl,
                      label: 'Specifications',
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: hourCtrl,
                            label: 'Price / Hour (₹)',
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                double.tryParse(v ?? '') == null ? 'Number' : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            controller: dayCtrl,
                            label: 'Price / Day (₹)',
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                double.tryParse(v ?? '') == null ? 'Number' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: villageCtrl,
                            label: 'Village',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            controller: districtCtrl,
                            label: 'District',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(controller: stateCtrl, label: 'State'),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: deviceCtrl,
                      label: 'ESP8266 Device ID (Optional)',
                      hint: 'e.g. ESP8266-HM-004',
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Available for booking'),
                      value: isAvailable,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => setDialogState(() => isAvailable = v),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(
                        pickedImageName == null
                            ? 'Upload Machinery Photo'
                            : 'Selected: $pickedImageName',
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: () async {
                        final picker = ImagePicker();
                        final xFile = await picker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1024,
                        );
                        if (xFile != null) {
                          final bytes = await xFile.readAsBytes();
                          setDialogState(() {
                            pickedImageBytes = bytes;
                            pickedImageName = xFile.name;
                          });
                        }
                      },
                    ),
                    if (pickedImageBytes != null && !FirebaseService.isInitialized)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Demo Mode: photo selected locally. Upload to Firebase Storage once Firebase is configured.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            CustomButton(
              label: 'Save Machinery',
              isLoading: saving,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                setDialogState(() => saving = true);
                final db = context.read<DatabaseService>();
                String imageUrl = existing?.imageUrl ?? '';
                if (pickedImageBytes != null && FirebaseService.isInitialized) {
                  imageUrl = await db.uploadMachineryImage(
                        bytes: pickedImageBytes!,
                        fileName: pickedImageName ?? 'photo.jpg',
                        vendorId: user.uid,
                      ) ??
                      imageUrl;
                }
                final modelObj = MachineryModel(
                  id: existing?.id ?? '',
                  vendorId: existing?.vendorId ?? user.uid,
                  vendorName: existing?.vendorName ?? user.fullName,
                  organizationName:
                      existing?.organizationName ?? user.organizationName,
                  name: nameCtrl.text.trim(),
                  category: category,
                  model: modelCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  specifications: specsCtrl.text.trim(),
                  suitableActivities: existing?.suitableActivities ?? const [],
                  pricePerHour: double.parse(hourCtrl.text.trim()),
                  pricePerDay: double.parse(dayCtrl.text.trim()),
                  village: villageCtrl.text.trim(),
                  district: districtCtrl.text.trim(),
                  state: stateCtrl.text.trim(),
                  isAvailable: isAvailable,
                  isApproved: existing?.isApproved ?? true,
                  imageUrl: imageUrl,
                  deviceId: deviceCtrl.text.trim(),
                  createdAt: existing?.createdAt ?? DateTime.now(),
                );
                if (isEditing) {
                  await db.updateMachinery(modelObj);
                } else {
                  await db.addMachinery(modelObj);
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEditing
                          ? 'Machinery updated successfully!'
                          : 'Machinery registered successfully!',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsTab() {
    final user = context.watch<AuthService>().currentUser;
    final bookingService = context.watch<BookingService>();
    final db = context.watch<DatabaseService>();
    final l10n = context.watch<AppLocalizations>();
    final fmt = DateFormat('dd MMM yyyy');

    return FutureBuilder<List<BookingModel>>(
      future: bookingService.getBookings(vendorId: user?.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_booking_requests'));
        }
        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.inbox_outlined,
            title: l10n.tr('no_booking_requests'),
            subtitle: l10n.tr('incoming_requests_sub'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: bookings.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  l10n.tr('incoming_active_bookings'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
            }
            final b = bookings[index - 1];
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
                      '${l10n.tr('farmer_label')}: ${b.farmerName} (${b.farmerPhone})',
                    ),
                    Text(
                      '${l10n.tr('activity')}: ${l10n.trActivity(b.agriculturalActivity)} • ${fmt.format(b.startDate)} – ${fmt.format(b.endDate)}',
                    ),
                    Text('${l10n.tr('location')}: ${b.farmerLocation}'),
                    if (b.notes.isNotEmpty)
                      Text('${l10n.tr('notes_label')}: ${b.notes}'),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.tr('estimated_label')}: ₹${b.estimatedCost.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (b.status == AppConstants.statusPending) ...[
                          CustomButton(
                            label: l10n.tr('accept'),
                            icon: Icons.check,
                            height: 36,
                            onPressed: () async {
                              await bookingService.updateBookingStatus(
                                booking: b,
                                newStatus: AppConstants.statusAccepted,
                                databaseService: db,
                              );
                            },
                          ),
                          CustomButton(
                            label: l10n.tr('reject'),
                            icon: Icons.close,
                            height: 36,
                            isOutlined: true,
                            color: AppColors.error,
                            onPressed: () async {
                              await bookingService.updateBookingStatus(
                                booking: b,
                                newStatus: AppConstants.statusRejected,
                                databaseService: db,
                              );
                            },
                          ),
                        ],
                        if (b.status == AppConstants.statusAccepted)
                          CustomButton(
                            label: l10n.tr('mark_in_progress'),
                            icon: Icons.play_arrow,
                            height: 36,
                            color: AppColors.info,
                            onPressed: () async {
                              await bookingService.updateBookingStatus(
                                booking: b,
                                newStatus: AppConstants.statusInProgress,
                                databaseService: db,
                              );
                            },
                          ),
                        if (b.status == AppConstants.statusAccepted ||
                            b.status == AppConstants.statusInProgress)
                          CustomButton(
                            label: l10n.tr('mark_completed'),
                            icon: Icons.task_alt,
                            height: 36,
                            onPressed: () async {
                              await bookingService.updateBookingStatus(
                                booking: b,
                                newStatus: AppConstants.statusCompleted,
                                databaseService: db,
                              );
                            },
                          ),
                      ],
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

  Widget _buildMaintenanceTab() {
    final user = context.watch<AuthService>().currentUser;
    final db = context.watch<DatabaseService>();
    final l10n = context.watch<AppLocalizations>();
    final fmt = DateFormat('dd MMM yyyy');

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        db.getMaintenanceRecords(vendorId: user?.uid),
        db.getMachinery(vendorId: user?.uid),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_maintenance'));
        }
        final records = (snapshot.data?[0] as List<MaintenanceModel>?) ?? [];
        final machines = (snapshot.data?[1] as List<MachineryModel>?) ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.tr('maintenance_records'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  CustomButton(
                    label: l10n.tr('add_service_log'),
                    icon: Icons.add,
                    onPressed: machines.isEmpty
                        ? null
                        : () => _openAddMaintenanceDialog(machines),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (records.isEmpty)
                EmptyStateWidget(
                  icon: Icons.build_outlined,
                  title: l10n.tr('no_maintenance_logs'),
                  subtitle: l10n.tr('maintenance_sub'),
                )
              else
                ...records.map(
                  (r) => Card(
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
                                  r.machineryName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              StatusBadge.fromStatus(r.condition),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(r.details),
                          const SizedBox(height: 6),
                          Text(
                            'Serviced: ${fmt.format(r.serviceDate)} • Next Service: ${fmt.format(r.nextServiceDate)}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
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
      },
    );
  }

  Future<void> _openAddMaintenanceDialog(List<MachineryModel> machines) async {
    final user = context.read<AuthService>().currentUser;
    if (user == null) return;

    MachineryModel selectedMachine = machines.first;
    DateTime serviceDate = DateTime.now();
    DateTime nextServiceDate = DateTime.now().add(const Duration(days: 90));
    String condition = AppConstants.machineryConditions.first;
    final detailsCtrl = TextEditingController();
    final fmt = DateFormat('dd MMM yyyy');

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Log Maintenance Record'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<MachineryModel>(
                    initialValue: selectedMachine,
                    decoration: InputDecoration(
                      labelText: 'Select Machinery',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: machines
                        .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedMachine = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: condition,
                    decoration: InputDecoration(
                      labelText: 'Machinery Condition',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: AppConstants.machineryConditions
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => condition = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: Text('Service Date: ${fmt.format(serviceDate)}'),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: serviceDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (d != null) setDialogState(() => serviceDate = d);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event),
                    title: Text('Next Service: ${fmt.format(nextServiceDate)}'),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: nextServiceDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2032),
                      );
                      if (d != null) setDialogState(() => nextServiceDate = d);
                    },
                  ),
                  CustomTextField(
                    controller: detailsCtrl,
                    label: 'Maintenance Details',
                    hint: 'Oil change, blades sharpened, tyre check...',
                    maxLines: 3,
                  ),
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
              label: 'Save Log',
              onPressed: () async {
                if (detailsCtrl.text.trim().isEmpty) return;
                await context.read<DatabaseService>().addMaintenanceRecord(
                      MaintenanceModel(
                        id: '',
                        vendorId: user.uid,
                        machineryId: selectedMachine.id,
                        machineryName: selectedMachine.name,
                        serviceDate: serviceDate,
                        details: detailsCtrl.text.trim(),
                        condition: condition,
                        nextServiceDate: nextServiceDate,
                        createdAt: DateTime.now(),
                      ),
                    );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorProfileTab() {
    final auth = context.watch<AuthService>();
    final l10n = context.watch<AppLocalizations>();
    final user = auth.currentUser;
    if (user == null) {
      return const EmptyStateWidget(
        icon: Icons.person_outline,
        title: 'Not signed in',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Container(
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
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AgriIllustration(
                    assetPath: 'assets/images/vendor_chc_shop.jpg',
                    width: 82,
                    height: 82,
                    borderRadius: 18,
                    fallbackIcon: Icons.storefront,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.organizationName.isNotEmpty
                              ? user.organizationName
                              : user.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Text(
                          user.email,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        StatusBadge.fromStatus(
                          user.isVerified ? 'Verified' : 'Unverified',
                        ),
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
                    Text('${l10n.tr('vendor_name')}: ${user.fullName}'),
                    const SizedBox(height: 6),
                    Text('${l10n.tr('mobile_number')}: ${user.phone}'),
                    const SizedBox(height: 6),
                    Text(
                      l10n.trParams('location_label', {
                        'location': user.locationText,
                      }),
                    ),
                    if (user.address.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('${l10n.tr('address_label')}: ${user.address}'),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.language, color: AppColors.primary),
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
                    label: l10n.tr('edit_profile'),
                    icon: Icons.edit_outlined,
                    height: 40,
                    onPressed: () => _openEditVendorProfileDialog(user),
                  ),
                  if (!auth.isDemoMode && !auth.isEmailVerified)
                    CustomButton(
                      label: l10n.tr('verify_email'),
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
                                  ? l10n.trParams('verification_sent', {
                                      'email': user.email,
                                    })
                                  : (auth.errorMessage ??
                                      l10n.tr('verification_failed')),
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
      ),
    );
  }

  Future<void> _openEditVendorProfileDialog(dynamic user) async {
    final l10n = context.read<AppLocalizations>();
    final nameCtrl = TextEditingController(text: user.fullName as String);
    final orgCtrl =
        TextEditingController(text: user.organizationName as String);
    final phoneCtrl = TextEditingController(text: user.phone as String);
    final villageCtrl = TextEditingController(text: user.village as String);
    final districtCtrl = TextEditingController(text: user.district as String);
    final addressCtrl = TextEditingController(text: user.address as String);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.tr('edit_vendor_profile')),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameCtrl,
                  label: l10n.tr('vendor_name'),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: orgCtrl,
                  label: l10n.tr('chc_org_name'),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: phoneCtrl,
                  label: l10n.tr('mobile_number'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: villageCtrl,
                  label: l10n.tr('village'),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: districtCtrl,
                  label: l10n.tr('district'),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: addressCtrl,
                  label: l10n.tr('address_label'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.tr('cancel')),
          ),
          CustomButton(
            label: l10n.tr('save'),
            onPressed: () async {
              final ok = await context.read<AuthService>().updateProfile(
                    fullName: nameCtrl.text,
                    phone: phoneCtrl.text,
                    organizationName: orgCtrl.text,
                    village: villageCtrl.text,
                    district: districtCtrl.text,
                    address: addressCtrl.text,
                  );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? l10n.tr('profile_updated')
                        : l10n.tr('profile_update_failed'),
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
