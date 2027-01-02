import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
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
import '../../widgets/language_switcher.dart';
import '../../widgets/status_badge.dart';
import '../monitoring/monitoring_dashboard_screen.dart';

/// Displays complete machinery information and allows a Farmer to submit a booking request.
class MachineryDetailScreen extends StatefulWidget {
  final MachineryModel machinery;

  const MachineryDetailScreen({super.key, required this.machinery});

  @override
  State<MachineryDetailScreen> createState() => _MachineryDetailScreenState();
}

class _MachineryDetailScreenState extends State<MachineryDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  late String _selectedActivity;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedActivity = widget.machinery.suitableActivities.isNotEmpty
        ? widget.machinery.suitableActivities.first
        : AppConstants.agriculturalActivities.first;
    final user = context.read<AuthService>().currentUser;
    if (user != null) {
      _locationCtrl.text = user.locationText == 'Not specified'
          ? ''
          : user.locationText;
    }
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _days {
    final diff = _endDate.difference(_startDate).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  double get _estimatedCost => _days * widget.machinery.pricePerDay;

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) _endDate = _startDate;
      } else {
        _endDate = picked.isBefore(_startDate) ? _startDate : picked;
      }
    });
  }

  Future<void> _submitBooking() async {
    final user = context.read<AuthService>().currentUser;
    final l10n = context.read<AppLocalizations>();
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('login_as_farmer_to_book')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final booking = BookingModel(
        id: '',
        machineryId: widget.machinery.id,
        machineryName: widget.machinery.name,
        machineryCategory: widget.machinery.category,
        farmerId: user.uid,
        farmerName: user.fullName,
        farmerPhone: user.phone,
        vendorId: widget.machinery.vendorId,
        vendorName: widget.machinery.vendorName,
        startDate: _startDate,
        endDate: _endDate,
        farmerLocation: _locationCtrl.text.trim(),
        agriculturalActivity: _selectedActivity,
        notes: _notesCtrl.text.trim(),
        status: AppConstants.statusPending,
        estimatedCost: _estimatedCost,
        pricePerDay: widget.machinery.pricePerDay,
        createdAt: DateTime.now(),
      );

      await context.read<BookingService>().createBooking(
            booking: booking,
            databaseService: context.read<DatabaseService>(),
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('booking_sent_msg')),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.trParams('booking_failed_msg', {'error': e.toString()}),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.machinery;
    final l10n = context.watch<AppLocalizations>();
    final dateFmt = DateFormat('dd MMM yyyy');
    final isWide = MediaQuery.of(context).size.width >= 900;

    final infoPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 240,
            width: double.infinity,
            child: m.imageUrl.isNotEmpty
                ? Image.network(
                    m.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _placeholder(m),
                  )
                : _placeholder(m),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge.fromStatus(m.isAvailable ? 'Available' : 'Unavailable'),
            StatusBadge(
              text: m.category,
              color: AppColors.primaryDark,
              backgroundColor: AppColors.softGreen,
            ),
            if (m.deviceId.isNotEmpty)
              StatusBadge(
                text: 'GPS: ${m.deviceId}',
                color: AppColors.info,
                backgroundColor: AppColors.infoBg,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          m.name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        if (m.model.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Model: ${m.model}',
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.softGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('hourly_rate'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '₹${m.pricePerHour.toStringAsFixed(0)} ${l10n.tr('per_hour')}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('daily_rate'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '₹${m.pricePerDay.toStringAsFixed(0)} ${l10n.tr('per_day')}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _detailRow(
          Icons.storefront,
          l10n.tr('vendor_chc'),
          m.organizationName.isNotEmpty
              ? '${m.vendorName} (${m.organizationName})'
              : m.vendorName,
        ),
        _detailRow(
          Icons.location_on_outlined,
          l10n.tr('location'),
          m.locationText,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.tr('description'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          m.description.isEmpty ? l10n.tr('no_description') : m.description,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        if (m.specifications.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            l10n.tr('specifications'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            m.specifications,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (m.deviceId.isNotEmpty) ...[
          const SizedBox(height: 16),
          CustomButton(
            label: l10n.tr('track_machinery_gps'),
            icon: Icons.gps_fixed,
            isOutlined: true,
            color: AppColors.info,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MonitoringDashboardScreen(),
              ),
            ),
          ),
        ],
      ],
    );

    final bookingForm = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tr('request_booking'),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.trParams('selected_machine', {'name': m.name}),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: true),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.tr('start_date'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      child: Text(dateFmt.format(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: false),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.tr('end_date'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(
                          Icons.event,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      child: Text(dateFmt.format(_endDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedActivity,
              decoration: InputDecoration(
                labelText: l10n.tr('agricultural_activity'),
                prefixIcon: const Icon(
                  Icons.eco_outlined,
                  color: AppColors.primary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: AppConstants.agriculturalActivities
                  .map(
                    (a) => DropdownMenuItem(
                      value: a,
                      child: Text(l10n.trActivity(a)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedActivity = v);
              },
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _locationCtrl,
              label: l10n.tr('farmer_field_location'),
              hint: l10n.tr('field_location_hint'),
              prefixIcon: Icons.location_on_outlined,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.tr('val_field_location')
                  : null,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _notesCtrl,
              label: l10n.tr('additional_notes'),
              hint: l10n.tr('notes_hint'),
              prefixIcon: Icons.notes_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.trParams('estimated_days', {
                      'days': '$_days',
                      'unit': l10n.tr('days_unit'),
                    }),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '₹${_estimatedCost.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              label: m.isAvailable
                  ? l10n.tr('send_booking_request')
                  : l10n.tr('currently_unavailable'),
              icon: Icons.send_outlined,
              isLoading: _submitting,
              fullWidth: true,
              onPressed: m.isAvailable ? _submitBooking : null,
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.primaryDark,
        title: Text(m.name),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: LanguageSwitcher(darkBackground: true)),
          ),
        ],
      ),
      body: AgriBackground(
        landscapeOpacity: 0.22,
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: infoPanel),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: bookingForm),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      infoPanel,
                      const SizedBox(height: 22),
                      bookingForm,
                    ],
                  ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(MachineryModel m) {
    return Container(
      color: AppColors.softGreen,
      child: Center(
        child: Icon(
          AppConstants.categoryIcon(m.category),
          size: 72,
          color: AppColors.primary.withValues(alpha: 0.75),
        ),
      ),
    );
  }
}
