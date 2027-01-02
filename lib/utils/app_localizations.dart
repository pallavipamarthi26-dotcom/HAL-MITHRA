import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central English ('en') and Telugu ('te') localization system for HALA-MITRA.
///
/// - Persists the user's selected language in [SharedPreferences].
/// - Updates the entire application immediately without logout or page refresh.
/// - Translates UI labels, navigation, forms, validation, errors, statuses,
///   categories, and Help Centre content while preserving technical terms like
///   GPS, IoT, Firebase, and ESP8266.
class AppLocalizations extends ChangeNotifier {
  static const String _prefsKey = 'hala_mitra_language_code';

  String _languageCode = 'en';

  AppLocalizations() {
    _loadSavedLanguage();
  }

  String get languageCode => _languageCode;
  bool get isTelugu => _languageCode == 'te';

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved != null && (saved == 'en' || saved == 'te') && saved != _languageCode) {
        _languageCode = saved;
        notifyListeners();
      }
    } catch (_) {
      // Safe fallback in unit test environments where platform channels are absent.
    }
  }

  Future<void> setLanguage(String code) async {
    if (code != _languageCode && (code == 'en' || code == 'te')) {
      _languageCode = code;
      notifyListeners();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefsKey, code);
      } catch (_) {}
    }
  }

  /// Translate a key into the selected language, falling back to English.
  String tr(String key) {
    final map = _localizedValues[_languageCode] ?? _localizedValues['en']!;
    return map[key] ?? _localizedValues['en']![key] ?? key;
  }

  /// Translate a key and substitute `{placeholder}` values.
  String trParams(String key, Map<String, String> params) {
    var text = tr(key);
    params.forEach((k, v) {
      text = text.replaceAll('{$k}', v);
    });
    return text;
  }

  String trCategory(String category) {
    const map = {
      'All': 'cat_all',
      'Tractors': 'cat_tractors',
      'Rotavators': 'cat_rotavators',
      'Cultivators': 'cat_cultivators',
      'Ploughs': 'cat_ploughs',
      'Seed Drills': 'cat_seed_drills',
      'Harvesters': 'cat_harvesters',
      'Sprayers': 'cat_sprayers',
      'Other Agricultural Equipment': 'cat_other',
    };
    return map.containsKey(category) ? tr(map[category]!) : category;
  }

  String trActivity(String activity) {
    const map = {
      'All': 'cat_all',
      'Ploughing': 'act_ploughing',
      'Tillage / Rotavation': 'act_tillage',
      'Cultivation': 'act_cultivation',
      'Sowing / Seeding': 'act_sowing',
      'Harvesting': 'act_harvesting',
      'Spraying / Pest Control': 'act_spraying',
      'Land Levelling': 'act_levelling',
      'Transportation': 'act_transport',
      'Other': 'act_other',
    };
    return map.containsKey(activity) ? tr(map[activity]!) : activity;
  }

  String trStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return tr('status_pending');
      case 'accepted':
        return tr('status_accepted');
      case 'rejected':
        return tr('status_rejected');
      case 'in progress':
        return tr('status_in_progress');
      case 'completed':
        return tr('status_completed');
      case 'cancelled':
        return tr('status_cancelled');
      case 'available':
        return tr('status_available');
      case 'unavailable':
        return tr('status_unavailable');
      case 'verified':
        return tr('status_verified');
      case 'unverified':
        return tr('status_unverified');
      case 'running':
        return tr('status_running');
      case 'idle':
        return tr('status_idle');
      case 'stopped':
        return tr('status_stopped');
      case 'maintenance':
        return tr('status_maintenance');
      case 'online':
        return tr('status_online');
      case 'offline':
        return tr('status_offline');
      case 'connected':
        return tr('status_connected');
      case 'normal':
        return tr('status_normal');
      case 'moderate':
        return tr('status_moderate');
      case 'high':
        return tr('status_high');
      case 'open':
        return tr('status_open');
      case 'in review':
        return tr('status_in_review');
      case 'resolved':
        return tr('status_resolved');
      case 'excellent':
        return tr('cond_excellent');
      case 'good':
        return tr('cond_good');
      case 'needs attention':
        return tr('cond_needs_attention');
      case 'under repair':
        return tr('cond_under_repair');
      case 'farmer':
        return tr('role_farmer');
      case 'vendor':
        return tr('role_vendor');
      case 'admin':
        return tr('role_admin');
      default:
        return status;
    }
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // App & Landing Page
      'app_name': 'HALA-MITRA',
      'app_short_tagline': 'Smart Agri Rental',
      'tagline': 'Smart Agricultural Machinery Rental Platform',
      'welcome_title': 'Welcome to HALA-MITRA',
      'welcome_subtitle': 'Smart Agricultural Machinery Rental Platform',
      'welcome_desc':
          'Connecting farmers with trusted machinery owners and Custom Hiring Centres (CHCs) for easy rentals, transparent pricing, and real-time equipment tracking.',
      'admin_login': 'Admin Login',
      'im_farmer': "I'm a Farmer",
      'im_farmer_desc': 'Find and rent agricultural machinery easily.',
      'im_vendor': "I'm a Vendor",
      'im_vendor_desc': 'List your machinery and receive rental bookings.',
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'language': 'Language',
      'english': 'English',
      'telugu': 'తెలుగు',
      'open_dashboard': 'Open Dashboard',
      'restoring_session': 'Restoring your session...',

      // Help Centre Footer
      'help_centre': 'Help Centre',
      'help_centre_subtitle': 'Quick guidance for Farmers, Vendors, and Administrators',
      'help_farmer_q': 'How do Farmers rent machinery?',
      'help_farmer_a':
          'Register or log in as a Farmer, search machinery by category, activity, or location, select rental dates, and send a booking request.',
      'help_vendor_q': 'How do Vendors manage bookings?',
      'help_vendor_a':
          'Register your CHC or equipment, upload photos and rates, accept or reject incoming booking requests, and record maintenance logs.',
      'help_support_q': 'Need assistance or Firebase setup help?',
      'help_support_a':
          'Email: support@halamitra.example  •  Phone: +91 98765 43210  •  Check docs/FIREBASE_SETUP.md for configuration details.',

      // Auth Screens
      'login_page_title': 'Login to HALA-MITRA',
      'farmer_login_title': 'Farmer Login',
      'vendor_login_title': 'Vendor / CHC Login',
      'admin_login_title': 'Administrator Login',
      'user_login_tab': 'User Login',
      'admin_login_tab': 'Admin Login',
      'login_subtitle': 'Sign in with your registered email and password',
      'admin_login_subtitle':
          'Enter your Admin Name and password to access the Admin Dashboard',
      'email_address': 'Email Address',
      'email_hint': 'name@example.com',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'admin_name': 'Admin Name',
      'admin_name_hint': 'Enter admin username',
      'forgot_password': 'Forgot Password?',
      'no_account': "Don't have an account?",
      'have_account': 'Already have an account?',
      'already_registered_login': 'Already registered? Login',
      'phone_otp_note':
          'Phone OTP login can be enabled as a separate Firebase Auth provider once your project is linked.',
      'welcome_back_user': 'Welcome back, {name}!',
      'welcome_back_admin': 'Welcome back, Admin {name}!',

      // Registration
      'create_account': 'Create an Account',
      'choose_role_title': 'Choose how you want to use HALA-MITRA',
      'farmer_account': 'Farmer Account',
      'farmer_account_desc':
          'Search tractors & implements, compare rental rates, send bookings, and track machine status.',
      'vendor_account': 'Vendor / CHC Account',
      'vendor_account_desc':
          'List agricultural machinery with photos, accept or reject bookings, and log maintenance records.',
      'register_farmer': 'Register as Farmer',
      'register_vendor': 'Register as Vendor / CHC',
      'admin_no_self_register':
          'Note: Administrator accounts are assigned securely through Firebase Console / trusted server setup — users cannot register themselves as Admin.',
      'farmer_registration': 'Farmer Registration',
      'vendor_registration': 'Vendor / CHC Registration',
      'password_security_note':
          'Passwords are handled securely by Firebase Authentication and never stored in Firestore.',
      'vendor_verification_note':
          'New vendor accounts are marked unverified until reviewed by a HALA-MITRA administrator.',
      'full_name': 'Full Name',
      'vendor_name': 'Vendor Name',
      'chc_org_name': 'CHC or Organisation Name',
      'mobile_number': 'Mobile Number',
      'mobile_hint': '10-digit mobile number',
      'village': 'Village',
      'district': 'District',
      'state': 'State',
      'full_address': 'Full Address',
      'create_farmer_btn': 'Create Farmer Account',
      'create_vendor_btn': 'Create Vendor Account',
      'farmer_created_msg': 'Farmer account created successfully!',
      'vendor_created_msg':
          'Vendor account created! Pending verification by administrator.',
      'reset_password_title': 'Reset Password',
      'forgot_password_heading': 'Forgot your password?',
      'forgot_password_desc':
          'Enter your registered email address and Firebase will send a reset link.',
      'send_reset_email': 'Send Reset Email',
      'reset_email_sent': 'Reset email sent! Check your inbox.',

      // Validation & Errors
      'val_enter_email': 'Please enter your email address',
      'val_valid_email': 'Please enter a valid email address',
      'val_enter_password': 'Please enter your password',
      'val_password_len': 'Password must be at least 6 characters',
      'val_passwords_mismatch': 'Passwords do not match',
      'val_enter_admin_name': 'Please enter your Admin Name',
      'val_enter_full_name': 'Enter your full name',
      'val_enter_vendor_name': 'Enter vendor name',
      'val_enter_org_name': 'Enter CHC / organisation name',
      'val_enter_phone': 'Enter a valid 10-digit mobile number',
      'val_required': 'Required',
      'val_enter_state': 'Enter your state',
      'val_enter_address': 'Enter your full address',
      'val_number': 'Enter a valid number',
      'err_firebase_not_configured':
          'Firebase is not configured yet. Please configure Firebase (see docs/FIREBASE_SETUP.md).',
      'err_account_deactivated':
          'Your account has been deactivated by an administrator. Please contact HALA-MITRA support.',
      'err_invalid_admin_name': 'Invalid Admin Name. Please check and try again.',

      // Navigation Tabs
      'nav_dashboard': 'Dashboard',
      'nav_overview': 'Overview',
      'nav_home': 'Home',
      'nav_search': 'Search',
      'nav_bookings': 'Bookings',
      'nav_tracking': 'Tracking',
      'nav_gps': 'GPS',
      'nav_alerts': 'Alerts',
      'nav_profile': 'Profile',
      'nav_machinery': 'Machinery',
      'nav_fleet': 'Fleet',
      'nav_orders': 'Orders',
      'nav_maintenance': 'Maintenance',
      'nav_service': 'Service',
      'nav_monitoring': 'Monitoring',
      'nav_reports': 'Reports',
      'nav_users': 'Users',
      'nav_complaints': 'Complaints',
      'nav_issues': 'Issues',

      // Farmer Dashboard & Search & Details
      'farmer_portal': 'HALA-MITRA • FARMER PORTAL',
      'welcome_name': 'Welcome, {name}',
      'location_label': 'Location: {location}',
      'not_set': 'Not set',
      'search_machinery': 'Search Machinery',
      'search_agri_machinery': 'Search Agricultural Machinery',
      'search_hint': 'Search by machinery name or model',
      'available_machinery': 'Available Machinery',
      'total_bookings': 'Total Bookings',
      'pending_requests': 'Pending Requests',
      'completed_rentals': 'Completed Rentals',
      'featured_available': 'Featured Available Machinery',
      'search_all': 'Search All',
      'recent_bookings': 'Recent Bookings',
      'view_history': 'View History',
      'no_bookings_yet': 'No bookings yet',
      'no_bookings_subtitle':
          'Browse available machinery to send your first request.',
      'activity': 'Activity',
      'rental_date': 'Rental Date',
      'any_date': 'Any date',
      'machines_found': '{count} machine(s) found',
      'no_matching_machinery': 'No matching machinery found',
      'no_matching_subtitle': 'Try clearing some filters or selecting "All".',
      'book_view': 'Book / View',
      'view': 'View',
      'view_details': 'View Details',
      'my_rental_bookings': 'My Rental Bookings',
      'no_booking_history': 'No booking history yet',
      'no_booking_history_sub':
          'Use Search Machinery to book a tractor or implement.',
      'vendor_label': 'Vendor',
      'dates_label': 'Dates',
      'days_unit': 'day(s)',
      'estimated_label': 'Estimated',
      'cancel_request': 'Cancel Request',
      'booking_cancelled': 'Booking cancelled.',
      'edit_profile': 'Edit Profile',
      'verify_email': 'Verify Email',
      'verification_sent': 'Verification email sent to {email}.',
      'verification_failed': 'Could not send verification email.',
      'raise_complaint': 'Raise a Complaint or Support Request',
      'subject': 'Subject',
      'description': 'Description',
      'submit_complaint': 'Submit Complaint',
      'fill_subject_desc': 'Please fill both subject and description.',
      'complaint_submitted': 'Complaint submitted for Admin review.',
      'my_complaints': 'My Submitted Complaints',
      'no_complaints_yet': 'No complaints submitted yet.',
      'edit_farmer_profile': 'Edit Farmer Profile',
      'profile_updated': 'Profile updated.',
      'profile_update_failed': 'Could not update profile.',
      'cancel': 'Cancel',
      'save': 'Save',
      'not_signed_in': 'Not signed in',
      'loading': 'Loading...',
      'loading_farmer_dashboard': 'Loading farmer dashboard...',
      'loading_machinery': 'Loading machinery...',
      'loading_booking_history': 'Loading booking history...',

      // Machinery Details & Booking Form
      'hourly_rate': 'Hourly Rate',
      'daily_rate': 'Daily Rate',
      'per_hour': '/ hour',
      'per_day': '/ day',
      'vendor_chc': 'Vendor / CHC',
      'location': 'Location',
      'specifications': 'Specifications',
      'no_description': 'No description provided.',
      'track_machinery_gps': 'Track Machinery Location & Sensors',
      'request_booking': 'Request Machinery Booking',
      'selected_machine': 'Selected: {name}',
      'start_date': 'Start Date',
      'end_date': 'End Date',
      'agricultural_activity': 'Agricultural Activity',
      'farmer_field_location': 'Farmer Field Location',
      'field_location_hint': 'Village, landmark or survey number',
      'val_field_location': 'Please enter your field location',
      'additional_notes': 'Additional Notes (Optional)',
      'notes_hint': 'Acres, preferred time slot, implements needed',
      'estimated_days': 'Estimated ({days} {unit})',
      'send_booking_request': 'Send Booking Request',
      'currently_unavailable': 'Currently Unavailable',
      'login_as_farmer_to_book':
          'Please login as a farmer to request a booking.',
      'booking_sent_msg':
          'Booking request sent! You can track status in My Bookings.',
      'booking_failed_msg': 'Could not submit booking: {error}',

      // Vendor Dashboard
      'vendor_portal': 'HALA-MITRA • VENDOR & CHC PORTAL',
      'vendor_dashboard_title': 'Vendor Dashboard – {name}',
      'manager_label': 'Manager',
      'total_machinery': 'Total Machinery',
      'available': 'Available',
      'booked_busy': 'Booked / Busy',
      'completed': 'Completed',
      'register_new_machinery': 'Register New Machinery',
      'manage_booking_requests': 'Manage Booking Requests',
      'log_maintenance': 'Log Maintenance',
      'my_machinery_fleet': 'My Machinery Fleet',
      'add_machinery': 'Add Machinery',
      'no_machinery_added': 'No machinery added yet',
      'tap_add_machinery':
          'Tap "Add Machinery" to register your first equipment.',
      'edit': 'Edit',
      'delete': 'Delete',
      'remove_machinery': 'Remove Machinery',
      'confirm_delete_machinery': 'Are you sure you want to delete "{name}"?',
      'machinery_removed': 'Machinery removed.',
      'edit_machinery': 'Edit Machinery',
      'machinery_name': 'Machinery Name',
      'category': 'Category',
      'model_hp': 'Model / HP',
      'price_per_hour': 'Price / Hour (₹)',
      'price_per_day': 'Price / Day (₹)',
      'esp_device_id_opt': 'ESP8266 Device ID (Optional)',
      'available_for_booking': 'Available for booking',
      'upload_machinery_photo': 'Upload Machinery Photo',
      'selected_file': 'Selected: {name}',
      'save_machinery': 'Save Machinery',
      'machinery_updated': 'Machinery updated successfully!',
      'machinery_registered': 'Machinery registered successfully!',
      'incoming_active_bookings': 'Incoming & Active Bookings',
      'no_booking_requests': 'No booking requests yet',
      'incoming_requests_sub': 'Incoming farmer requests will appear here.',
      'farmer_label': 'Farmer',
      'notes_label': 'Notes',
      'accept': 'Accept',
      'reject': 'Reject',
      'mark_in_progress': 'Mark In Progress',
      'mark_completed': 'Mark Completed',
      'maintenance_records': 'Maintenance Records',
      'add_service_log': 'Add Service Log',
      'no_maintenance_logs': 'No maintenance logs recorded',
      'maintenance_sub': 'Keep track of servicing and next due dates here.',
      'serviced_label': 'Serviced',
      'next_service_label': 'Next Service',
      'log_maintenance_record': 'Log Maintenance Record',
      'select_machinery': 'Select Machinery',
      'machinery_condition': 'Machinery Condition',
      'service_date': 'Service Date',
      'next_service': 'Next Service',
      'maintenance_details': 'Maintenance Details',
      'maintenance_hint': 'Oil change, blades sharpened, tyre check...',
      'save_log': 'Save Log',
      'edit_vendor_profile': 'Edit Vendor / CHC Profile',
      'address_label': 'Address',
      'loading_vendor_overview': 'Loading vendor overview...',
      'loading_your_machinery': 'Loading your machinery...',
      'loading_booking_requests': 'Loading booking requests...',
      'loading_maintenance': 'Loading maintenance records...',

      // Admin Dashboard
      'admin_badge': 'ADMIN',
      'admin_access_required': 'Administrator Access Required',
      'admin_access_sub':
          'Only authorized HALA-MITRA administrators can access this dashboard. Admin roles must be assigned securely via Firebase Console / trusted Admin SDK.',
      'admin_overview_reports': 'Administrator Overview & Reports',
      'registered_farmers': 'Registered Farmers',
      'registered_vendors_pending': 'Registered Vendors ({count} pending)',
      'pending_bookings': 'Pending Bookings',
      'completed_bookings': 'Completed Bookings',
      'machinery_by_category': 'Machinery Listings by Category',
      'no_machinery_data': 'No machinery data available.',
      'open_complaints_count': 'Open complaints / disputes: {count}',
      'user_management_title': 'User Management & Vendor Verification',
      'filter_all': 'All',
      'filter_farmers': 'Farmers',
      'filter_vendors': 'Vendors',
      'filter_pending_verification': 'Pending Verification',
      'verify': 'Verify',
      'verified_check': 'Verified ✓',
      'all_machinery_listings': 'All Machinery Listings',
      'hide_listing': 'Hide listing',
      'approve_listing': 'Approve listing',
      'remove_listing': 'Remove Listing',
      'confirm_admin_delete': 'Delete "{name}" from HALA-MITRA?',
      'all_system_bookings': 'All System Bookings',
      'no_bookings_filter': 'No bookings match this filter',
      'complaints_disputes': 'Complaints & Disputes',
      'no_complaints_disputes': 'No complaints or disputes',
      'from_user': 'From: {name} ({role})',
      'admin_remarks': 'Admin remarks: {remarks}',
      'loading_reports': 'Loading system reports...',
      'loading_users': 'Loading users...',
      'loading_all_machinery': 'Loading all machinery...',
      'loading_all_bookings': 'Loading all bookings...',
      'loading_complaints': 'Loading complaints...',

      // GPS & Monitoring
      'gps_monitoring_title': 'GPS & Machinery Health Monitoring',
      'no_hardware_title': 'No Hardware Devices Connected',
      'no_hardware_msg':
          'No ESP8266 devices have been registered and connected to HALA-MITRA yet.',
      'waiting_hardware_status': 'Waiting for Hardware Setup',
      'no_hardware_sub':
          'Connect and configure your hardware devices to view live GPS locations and machinery health readings.',
      'gps_unavailable': 'GPS Location Unavailable',
      'device_offline': 'Device Offline',
      'waiting_gps_fix': 'Waiting for a valid NEO-6M GPS fix from {id}.',
      'offline_msg':
          'Live GPS and sensor readings are unavailable while {id} is offline.',
      'connected_hardware_units': 'Connected Hardware Units',
      'device_id_label': 'Device: {id}',
      'live_firebase_data': 'Live Firebase Data',
      'temp_dht22': 'Temperature (DHT22)',
      'humidity_dht22': 'Humidity (DHT22)',
      'vibration_sensor': 'Vibration Sensor',
      'working_tilt_gyro': 'Working / Tilt (Gyro)',
      'latitude': 'Latitude',
      'longitude': 'Longitude',
      'gps_location': 'GPS Location',
      'last_updated_rtc': 'Last Updated (RTC)',
      'device_status': 'Device Status',
      'unavailable': 'Unavailable',
      'esp_ready_note':
          'ESP8266 Cloud Integration Ready: Never place Firebase Admin private keys inside Flutter app code. Your NodeMCU sends JSON telemetry securely to Cloud Firestore / a secure HTTPS Cloud Function endpoint.',
      'loading_monitoring': 'Loading monitoring data...',

      // Notifications
      'login_to_view_notifications': 'Please log in to view notifications',
      'no_notifications_yet': 'No notifications yet',
      'no_notifications_sub':
          'Booking requests, acceptances, rejections, and machinery updates will appear here.',
      'mark_read': 'Mark read',
      'loading_notifications': 'Loading notifications...',

      // Categories
      'cat_all': 'All',
      'cat_tractors': 'Tractors',
      'cat_rotavators': 'Rotavators',
      'cat_cultivators': 'Cultivators',
      'cat_ploughs': 'Ploughs',
      'cat_seed_drills': 'Seed Drills',
      'cat_harvesters': 'Harvesters',
      'cat_sprayers': 'Sprayers',
      'cat_other': 'Other Agricultural Equipment',

      // Activities
      'act_ploughing': 'Ploughing',
      'act_tillage': 'Tillage / Rotavation',
      'act_cultivation': 'Cultivation',
      'act_sowing': 'Sowing / Seeding',
      'act_harvesting': 'Harvesting',
      'act_spraying': 'Spraying / Pest Control',
      'act_levelling': 'Land Levelling',
      'act_transport': 'Transportation',
      'act_other': 'Other',

      // Statuses & Conditions
      'status_pending': 'Pending',
      'status_accepted': 'Accepted',
      'status_rejected': 'Rejected',
      'status_in_progress': 'In Progress',
      'status_completed': 'Completed',
      'status_cancelled': 'Cancelled',
      'status_available': 'Available',
      'status_unavailable': 'Unavailable',
      'status_verified': 'Verified',
      'status_unverified': 'Unverified',
      'status_running': 'Running',
      'status_idle': 'Idle',
      'status_stopped': 'Stopped',
      'status_maintenance': 'Maintenance',
      'status_online': 'Online',
      'status_offline': 'Offline',
      'status_connected': 'Connected',
      'status_normal': 'Normal',
      'status_moderate': 'Moderate',
      'status_high': 'High',
      'status_open': 'Open',
      'status_in_review': 'In Review',
      'status_resolved': 'Resolved',
      'cond_excellent': 'Excellent',
      'cond_good': 'Good',
      'cond_needs_attention': 'Needs Attention',
      'cond_under_repair': 'Under Repair',
      'role_farmer': 'Farmer',
      'role_vendor': 'Vendor',
      'role_admin': 'Admin',
    },
    'te': {
      // App & Landing Page
      'app_name': 'హల-మిత్ర',
      'app_short_tagline': 'స్మార్ట్ వ్యవసాయ యంత్రాల అద్దె',
      'tagline': 'స్మార్ట్ వ్యవసాయ యంత్రాల అద్దె వేదిక',
      'welcome_title': 'హల-మిత్ర కు స్వాగతం',
      'welcome_subtitle': 'స్మార్ట్ వ్యవసాయ యంత్రాల అద్దె వేదిక',
      'welcome_desc':
          'రైతులను నమ్మకమైన యంత్రాల యజమానులు మరియు కస్టమ్ హైరింగ్ సెంటర్లతో (CHC) అనుసంధానించి సులభమైన అద్దె, పారదర్శక ధరలు మరియు ప్రత్యక్ష పరికర పర్యవేక్షణను అందిస్తుంది.',
      'admin_login': 'అడ్మిన్ లాగిన్',
      'im_farmer': 'నేను రైతును',
      'im_farmer_desc': 'వ్యవసాయ యంత్రాలను సులభంగా వెతికి అద్దెకు తీసుకోండి.',
      'im_vendor': 'నేను యంత్ర యజమానిని',
      'im_vendor_desc': 'మీ యంత్రాలను నమోదు చేసి అద్దె బుకింగ్‌లను పొందండి.',
      'login': 'లాగిన్',
      'register': 'నమోదు చేసుకోండి',
      'logout': 'లాగ్అవుట్',
      'language': 'భాష',
      'english': 'English',
      'telugu': 'తెలుగు',
      'open_dashboard': 'డ్యాష్‌బోర్డ్ తెరవండి',
      'restoring_session': 'మీ సెషన్ పునరుద్ధరించబడుతోంది...',

      // Help Centre Footer
      'help_centre': 'సహాయ కేంద్రం',
      'help_centre_subtitle': 'రైతులు, యంత్ర యజమానులు మరియు అడ్మిన్ల కోసం తక్షణ సహాయం',
      'help_farmer_q': 'రైతులు యంత్రాలను ఎలా అద్దెకు తీసుకోవాలి?',
      'help_farmer_a':
          'రైతుగా నమోదు లేదా లాగిన్ అయి, వర్గం, వ్యవసాయ పని లేదా గ్రామం ఆధారంగా యంత్రాలను వెతికి, తేదీలను ఎంచుకుని బుకింగ్ అభ్యర్థన పంపండి.',
      'help_vendor_q': 'యజమానులు బుకింగ్‌లను ఎలా నిర్వహించాలి?',
      'help_vendor_a':
          'మీ CHC లేదా యంత్రాలను ఫోటోలు మరియు ధరలతో నమోదు చేయండి, వచ్చిన బుకింగ్‌లను ఆమోదించండి లేదా తిరస్కరించండి మరియు నిర్వహణ వివరాలు నమోదు చేయండి.',
      'help_support_q': 'సహాయం లేదా Firebase సెటప్ వివరాలు కావాలా?',
      'help_support_a':
          'ఇమెయిల్: support@halamitra.example  •  ఫోన్: +91 98765 43210  •  సెటప్ వివరాల కోసం docs/FIREBASE_SETUP.md చూడండి.',

      // Auth Screens
      'login_page_title': 'హల-మిత్ర లో లాగిన్ చేయండి',
      'farmer_login_title': 'రైతు లాగిన్',
      'vendor_login_title': 'వెండర్ / CHC లాగిన్',
      'admin_login_title': 'అడ్మినిస్ట్రేటర్ లాగిన్',
      'user_login_tab': 'వినియోగదారు లాగిన్',
      'admin_login_tab': 'అడ్మిన్ లాగిన్',
      'login_subtitle': 'మీ నమోదిత ఇమెయిల్ మరియు పాస్‌వర్డ్‌తో సైన్ ఇన్ చేయండి',
      'admin_login_subtitle':
          'అడ్మిన్ డ్యాష్‌బోర్డ్ తెరవడానికి మీ అడ్మిన్ పేరు మరియు పాస్‌వర్డ్ నమోదు చేయండి',
      'email_address': 'ఇమెయిల్ చిరునామా',
      'email_hint': 'name@example.com',
      'password': 'పాస్‌వర్డ్',
      'confirm_password': 'పాస్‌వర్డ్ నిర్ధారించండి',
      'admin_name': 'అడ్మిన్ పేరు',
      'admin_name_hint': 'అడ్మిన్ యూజర్ పేరు నమోదు చేయండి',
      'forgot_password': 'పాస్‌వర్డ్ మర్చిపోయారా?',
      'no_account': 'ఖాతా లేదా?',
      'have_account': 'ఇప్పటికే ఖాతా ఉందా?',
      'already_registered_login': 'ఇప్పటికే నమోదు అయ్యారా? లాగిన్ చేయండి',
      'phone_otp_note':
          'మీ Firebase ప్రాజెక్ట్ లింక్ అయిన తర్వాత ఫోన్ OTP లాగిన్‌ను ప్రత్యేక ప్రొవైడర్‌గా ప్రారంభించవచ్చు.',
      'welcome_back_user': 'తిరిగి స్వాగతం, {name}!',
      'welcome_back_admin': 'తిరిగి స్వాగతం, అడ్మిన్ {name}!',

      // Registration
      'create_account': 'కొత్త ఖాతా సృష్టించండి',
      'choose_role_title': 'మీరు హల-మిత్ర ను ఎలా ఉపయోగించాలనుకుంటున్నారో ఎంచుకోండి',
      'farmer_account': 'రైతు ఖాతా',
      'farmer_account_desc':
          'ట్రాక్టర్లు మరియు పరికరాలను వెతకండి, అద్దె ధరలను పోల్చండి, బుకింగ్‌లు పంపండి మరియు స్థితిని చూడండి.',
      'vendor_account': 'వెండర్ / CHC ఖాతా',
      'vendor_account_desc':
          'వ్యవసాయ యంత్రాలను ఫోటోలతో నమోదు చేయండి, బుకింగ్‌లను ఆమోదించండి లేదా తిరస్కరించండి మరియు నిర్వహణ రికార్డులు ఉంచండి.',
      'register_farmer': 'రైతుగా నమోదు చేసుకోండి',
      'register_vendor': 'వెండర్ / CHC గా నమోదు చేసుకోండి',
      'admin_no_self_register':
          'గమనిక: అడ్మినిస్ట్రేటర్ ఖాతాలు Firebase Console ద్వారా సురక్షితంగా కేటాయించబడతాయి — వినియోగదారులు స్వయంగా అడ్మిన్‌గా నమోదు కాలేరు.',
      'farmer_registration': 'రైతు నమోదు',
      'vendor_registration': 'వెండర్ / CHC నమోదు',
      'password_security_note':
          'పాస్‌వర్డ్‌లు Firebase Authentication ద్వారా సురక్షితంగా నిర్వహించబడతాయి మరియు Firestore లో ఎప్పుడూ నిల్వ చేయబడవు.',
      'vendor_verification_note':
          'కొత్త వెండర్ ఖాతాలు హల-మిత్ర అడ్మినిస్ట్రేటర్ ధృవీకరించే వరకు అన్-వెరిఫైడ్‌గా ఉంటాయి.',
      'full_name': 'పూర్తి పేరు',
      'vendor_name': 'వెండర్ పేరు',
      'chc_org_name': 'CHC లేదా సంస్థ పేరు',
      'mobile_number': 'మొబైల్ నంబర్',
      'mobile_hint': '10-అంకెల మొబైల్ నంబర్',
      'village': 'గ్రామం',
      'district': 'జిల్లా',
      'state': 'రాష్ట్రం',
      'full_address': 'పూర్తి చిరునామా',
      'create_farmer_btn': 'రైతు ఖాతా సృష్టించండి',
      'create_vendor_btn': 'వెండర్ ఖాతా సృష్టించండి',
      'farmer_created_msg': 'రైతు ఖాతా విజయవంతంగా సృష్టించబడింది!',
      'vendor_created_msg':
          'వెండర్ ఖాతా సృష్టించబడింది! అడ్మినిస్ట్రేటర్ ధృవీకరణ పెండింగ్‌లో ఉంది.',
      'reset_password_title': 'పాస్‌వర్డ్ రీసెట్',
      'forgot_password_heading': 'మీ పాస్‌వర్డ్ మర్చిపోయారా?',
      'forgot_password_desc':
          'మీ నమోదిత ఇమెయిల్ చిరునామాను నమోదు చేయండి, Firebase రీసెట్ లింక్ పంపుతుంది.',
      'send_reset_email': 'రీసెట్ ఇమెయిల్ పంపండి',
      'reset_email_sent': 'రీసెట్ ఇమెయిల్ పంపబడింది! మీ ఇన్‌బాక్స్ చూడండి.',

      // Validation & Errors
      'val_enter_email': 'దయచేసి మీ ఇమెయిల్ చిరునామాను నమోదు చేయండి',
      'val_valid_email': 'దయచేసి సరైన ఇమెయిల్ చిరునామాను నమోదు చేయండి',
      'val_enter_password': 'దయచేసి మీ పాస్‌వర్డ్ నమోదు చేయండి',
      'val_password_len': 'పాస్‌వర్డ్ కనీసం 6 అక్షరాలు ఉండాలి',
      'val_passwords_mismatch': 'పాస్‌వర్డ్‌లు సరిపోలడం లేదు',
      'val_enter_admin_name': 'దయచేసి మీ అడ్మిన్ పేరు నమోదు చేయండి',
      'val_enter_full_name': 'మీ పూర్తి పేరు నమోదు చేయండి',
      'val_enter_vendor_name': 'వెండర్ పేరు నమోదు చేయండి',
      'val_enter_org_name': 'CHC / సంస్థ పేరు నమోదు చేయండి',
      'val_enter_phone': 'సరైన 10-అంకెల మొబైల్ నంబర్ నమోదు చేయండి',
      'val_required': 'తప్పనిసరి',
      'val_enter_state': 'మీ రాష్ట్రం నమోదు చేయండి',
      'val_enter_address': 'మీ పూర్తి చిరునామా నమోదు చేయండి',
      'val_number': 'సరైన సంఖ్య నమోదు చేయండి',
      'err_firebase_not_configured':
          'Firebase ఇంకా కాన్ఫిగర్ చేయబడలేదు. దయచేసి Firebase ను సెటప్ చేయండి (docs/FIREBASE_SETUP.md చూడండి).',
      'err_account_deactivated':
          'మీ ఖాతా అడ్మినిస్ట్రేటర్ ద్వారా నిలిపివేయబడింది. దయచేసి హల-మిత్ర సహాయ కేంద్రాన్ని సంప్రదించండి.',
      'err_invalid_admin_name':
          'తప్పు అడ్మిన్ పేరు. దయచేసి సరిచూసి మళ్లీ ప్రయత్నించండి.',

      // Navigation Tabs
      'nav_dashboard': 'డ్యాష్‌బోర్డ్',
      'nav_overview': 'అవలోకనం',
      'nav_home': 'హోమ్',
      'nav_search': 'వెతకండి',
      'nav_bookings': 'బుకింగ్‌లు',
      'nav_tracking': 'ట్రాకింగ్',
      'nav_gps': 'GPS',
      'nav_alerts': 'అలర్ట్‌లు',
      'nav_profile': 'ప్రొఫైల్',
      'nav_machinery': 'యంత్రాలు',
      'nav_fleet': 'యంత్రాలు',
      'nav_orders': 'ఆర్డర్లు',
      'nav_maintenance': 'నిర్వహణ',
      'nav_service': 'సర్వీస్',
      'nav_monitoring': 'పర్యవేక్షణ',
      'nav_reports': 'నివేదికలు',
      'nav_users': 'వినియోగదారులు',
      'nav_complaints': 'ఫిర్యాదులు',
      'nav_issues': 'సమస్యలు',

      // Farmer Dashboard & Search & Details
      'farmer_portal': 'హల-మిత్ర • రైతు పోర్టల్',
      'welcome_name': 'స్వాగతం, {name}',
      'location_label': 'ప్రాంతం: {location}',
      'not_set': 'సెట్ చేయలేదు',
      'search_machinery': 'యంత్రాలను వెతకండి',
      'search_agri_machinery': 'వ్యవసాయ యంత్రాలను వెతకండి',
      'search_hint': 'యంత్రం పేరు లేదా మోడల్ ద్వారా వెతకండి',
      'available_machinery': 'అందుబాటులో ఉన్న యంత్రాలు',
      'total_bookings': 'మొత్తం బుకింగ్‌లు',
      'pending_requests': 'పెండింగ్ అభ్యర్థనలు',
      'completed_rentals': 'పూర్తయిన అద్దెలు',
      'featured_available': 'అందుబాటులో ఉన్న యంత్రాలు',
      'search_all': 'అన్నీ చూడండి',
      'recent_bookings': 'ఇటీవలి బుకింగ్‌లు',
      'view_history': 'చరిత్ర చూడండి',
      'no_bookings_yet': 'ఇంకా బుకింగ్‌లు లేవు',
      'no_bookings_subtitle':
          'మీ మొదటి అభ్యర్థన పంపడానికి అందుబాటులో ఉన్న యంత్రాలను చూడండి.',
      'activity': 'వ్యవసాయ పని',
      'rental_date': 'అద్దె తేదీ',
      'any_date': 'ఏ తేదీ అయినా',
      'machines_found': '{count} యంత్రం(లు) లభించాయి',
      'no_matching_machinery': 'సరిపోయే యంత్రాలు లభించలేదు',
      'no_matching_subtitle':
          'కొన్ని ఫిల్టర్లను తొలగించి లేదా "అన్నీ" ఎంచుకుని ప్రయత్నించండి.',
      'book_view': 'బుక్ / చూడండి',
      'view': 'చూడండి',
      'view_details': 'వివరాలు చూడండి',
      'my_rental_bookings': 'నా అద్దె బుకింగ్‌లు',
      'no_booking_history': 'ఇంకా బుకింగ్ చరిత్ర లేదు',
      'no_booking_history_sub':
          'ట్రాక్టర్ లేదా పరికరం బుక్ చేయడానికి యంత్రాల శోధన ఉపయోగించండి.',
      'vendor_label': 'వెండర్',
      'dates_label': 'తేదీలు',
      'days_unit': 'రోజు(లు)',
      'estimated_label': 'అంచనా వ్యయం',
      'cancel_request': 'అభ్యర్థన రద్దు చేయండి',
      'booking_cancelled': 'బుకింగ్ రద్దు చేయబడింది.',
      'edit_profile': 'ప్రొఫైల్ సవరించండి',
      'verify_email': 'ఇమెయిల్ ధృవీకరించండి',
      'verification_sent': '{email} కు ధృవీకరణ ఇమెయిల్ పంపబడింది.',
      'verification_failed': 'ధృవీకరణ ఇమెయిల్ పంపలేకపోయాము.',
      'raise_complaint': 'ఫిర్యాదు లేదా సహాయ అభ్యర్థన పంపండి',
      'subject': 'విషయం',
      'description': 'వివరణ',
      'submit_complaint': 'ఫిర్యాదు పంపండి',
      'fill_subject_desc': 'దయచేసి విషయం మరియు వివరణ రెండింటినీ నమోదు చేయండి.',
      'complaint_submitted': 'మీ ఫిర్యాదు అడ్మిన్ పరిశీలనకు పంపబడింది.',
      'my_complaints': 'నా ఫిర్యాదులు',
      'no_complaints_yet': 'ఇంకా ఎలాంటి ఫిర్యాదులు పంపలేదు.',
      'edit_farmer_profile': 'రైతు ప్రొఫైల్ సవరించండి',
      'profile_updated': 'ప్రొఫైల్ నవీకరించబడింది.',
      'profile_update_failed': 'ప్రొఫైల్ నవీకరించలేకపోయాము.',
      'cancel': 'రద్దు',
      'save': 'సేవ్ చేయండి',
      'not_signed_in': 'సైన్ ఇన్ చేయలేదు',
      'loading': 'లోడ్ అవుతోంది...',
      'loading_farmer_dashboard': 'రైతు డ్యాష్‌బోర్డ్ లోడ్ అవుతోంది...',
      'loading_machinery': 'యంత్రాలు లోడ్ అవుతున్నాయి...',
      'loading_booking_history': 'బుకింగ్ చరిత్ర లోడ్ అవుతోంది...',

      // Machinery Details & Booking Form
      'hourly_rate': 'గంట అద్దె',
      'daily_rate': 'రోజు అద్దె',
      'per_hour': '/ గంట',
      'per_day': '/ రోజు',
      'vendor_chc': 'వెండర్ / CHC',
      'location': 'ప్రాంతం',
      'specifications': 'ప్రత్యేకతలు',
      'no_description': 'వివరణ అందించబడలేదు.',
      'track_machinery_gps': 'యంత్రం GPS & సెన్సార్లను ట్రాక్ చేయండి',
      'request_booking': 'యంత్రం బుకింగ్ అభ్యర్థించండి',
      'selected_machine': 'ఎంచుకున్నది: {name}',
      'start_date': 'ప్రారంభ తేదీ',
      'end_date': 'ముగింపు తేదీ',
      'agricultural_activity': 'వ్యవసాయ పని',
      'farmer_field_location': 'రైతు పొలం ప్రాంతం',
      'field_location_hint': 'గ్రామం, గుర్తు లేదా సర్వే నంబర్',
      'val_field_location': 'దయచేసి మీ పొలం ప్రాంతాన్ని నమోదు చేయండి',
      'additional_notes': 'అదనపు గమనికలు (ఐచ్ఛికం)',
      'notes_hint': 'ఎకరాలు, కావలసిన సమయం, అవసరమైన పరికరాలు',
      'estimated_days': 'అంచనా ({days} {unit})',
      'send_booking_request': 'బుకింగ్ అభ్యర్థన పంపండి',
      'currently_unavailable': 'ప్రస్తుతం అందుబాటులో లేదు',
      'login_as_farmer_to_book':
          'బుకింగ్ అభ్యర్థన పంపడానికి దయచేసి రైతుగా లాగిన్ చేయండి.',
      'booking_sent_msg':
          'బుకింగ్ అభ్యర్థన పంపబడింది! "నా బుకింగ్‌లు"లో స్థితిని చూడవచ్చు.',
      'booking_failed_msg': 'బుకింగ్ పంపడంలో లోపం: {error}',

      // Vendor Dashboard
      'vendor_portal': 'హల-మిత్ర • వెండర్ & CHC పోర్టల్',
      'vendor_dashboard_title': 'వెండర్ డ్యాష్‌బోర్డ్ – {name}',
      'manager_label': 'మేనేజర్',
      'total_machinery': 'మొత్తం యంత్రాలు',
      'available': 'అందుబాటులో',
      'booked_busy': 'బుక్ అయినవి',
      'completed': 'పూర్తయినవి',
      'register_new_machinery': 'కొత్త యంత్రం నమోదు చేయండి',
      'manage_booking_requests': 'బుకింగ్ అభ్యర్థనలను నిర్వహించండి',
      'log_maintenance': 'నిర్వహణ లాగ్ చేయండి',
      'my_machinery_fleet': 'నా యంత్రాల జాబితా',
      'add_machinery': 'యంత్రం జోడించండి',
      'no_machinery_added': 'ఇంకా యంత్రాలు జోడించలేదు',
      'tap_add_machinery':
          'మీ మొదటి యంత్రాన్ని నమోదు చేయడానికి "యంత్రం జోడించండి" నొక్కండి.',
      'edit': 'సవరించండి',
      'delete': 'తొలగించండి',
      'remove_machinery': 'యంత్రాన్ని తొలగించండి',
      'confirm_delete_machinery': 'మీరు "{name}" ని తొలగించాలనుకుంటున్నారా?',
      'machinery_removed': 'యంత్రం తొలగించబడింది.',
      'edit_machinery': 'యంత్రం సవరించండి',
      'machinery_name': 'యంత్రం పేరు',
      'category': 'వర్గం',
      'model_hp': 'మోడల్ / HP',
      'price_per_hour': 'గంట ధర (₹)',
      'price_per_day': 'రోజు ధర (₹)',
      'esp_device_id_opt': 'ESP8266 పరికర ID (ఐచ్ఛికం)',
      'available_for_booking': 'బుకింగ్ కోసం అందుబాటులో ఉంది',
      'upload_machinery_photo': 'యంత్రం ఫోటో అప్‌లోడ్ చేయండి',
      'selected_file': 'ఎంచుకున్న ఫైల్: {name}',
      'save_machinery': 'యంత్రం సేవ్ చేయండి',
      'machinery_updated': 'యంత్రం వివరాలు నవీకరించబడ్డాయి!',
      'machinery_registered': 'యంత్రం విజయవంతంగా నమోదు చేయబడింది!',
      'incoming_active_bookings': 'వచ్చిన & యాక్టివ్ బుకింగ్‌లు',
      'no_booking_requests': 'ఇంకా బుకింగ్ అభ్యర్థనలు లేవు',
      'incoming_requests_sub': 'రైతుల నుండి వచ్చే అభ్యర్థనలు ఇక్కడ కనిపిస్తాయి.',
      'farmer_label': 'రైతు',
      'notes_label': 'గమనికలు',
      'accept': 'ఆమోదించండి',
      'reject': 'తిరస్కరించండి',
      'mark_in_progress': 'పనిలో ఉందిగా గుర్తించండి',
      'mark_completed': 'పూర్తయిందిగా గుర్తించండి',
      'maintenance_records': 'నిర్వహణ రికార్డులు',
      'add_service_log': 'సర్వీస్ లాగ్ జోడించండి',
      'no_maintenance_logs': 'నిర్వహణ లాగ్‌లు ఇంకా లేవు',
      'maintenance_sub': 'సర్వీసింగ్ మరియు తదుపరి సర్వీస్ తేదీలను ఇక్కడ ఉంచండి.',
      'serviced_label': 'సర్వీస్ చేసిన తేదీ',
      'next_service_label': 'తదుపరి సర్వీస్',
      'log_maintenance_record': 'నిర్వహణ రికార్డు నమోదు చేయండి',
      'select_machinery': 'యంత్రాన్ని ఎంచుకోండి',
      'machinery_condition': 'యంత్ర స్థితి',
      'service_date': 'సర్వీస్ తేదీ',
      'next_service': 'తదుపరి సర్వీస్',
      'maintenance_details': 'నిర్వహణ వివరాలు',
      'maintenance_hint': 'ఆయిల్ మార్పు, బ్లేడ్లు, టైర్ తనిఖీ...',
      'save_log': 'లాగ్ సేవ్ చేయండి',
      'edit_vendor_profile': 'వెండర్ / CHC ప్రొఫైల్ సవరించండి',
      'address_label': 'చిరునామా',
      'loading_vendor_overview': 'వెండర్ వివరాలు లోడ్ అవుతున్నాయి...',
      'loading_your_machinery': 'మీ యంత్రాలు లోడ్ అవుతున్నాయి...',
      'loading_booking_requests': 'బుకింగ్ అభ్యర్థనలు లోడ్ అవుతున్నాయి...',
      'loading_maintenance': 'నిర్వహణ రికార్డులు లోడ్ అవుతున్నాయి...',

      // Admin Dashboard
      'admin_badge': 'అడ్మిన్',
      'admin_access_required': 'అడ్మినిస్ట్రేటర్ అనుమతి అవసరం',
      'admin_access_sub':
          'అధికారిక హల-మిత్ర అడ్మినిస్ట్రేటర్లు మాత్రమే ఈ డ్యాష్‌బోర్డ్‌ను యాక్సెస్ చేయగలరు.',
      'admin_overview_reports': 'అడ్మినిస్ట్రేటర్ అవలోకనం & నివేదికలు',
      'registered_farmers': 'నమోదిత రైతులు',
      'registered_vendors_pending': 'నమోదిత వెండర్లు ({count} పెండింగ్)',
      'pending_bookings': 'పెండింగ్ బుకింగ్‌లు',
      'completed_bookings': 'పూర్తయిన బుకింగ్‌లు',
      'machinery_by_category': 'వర్గం వారీగా యంత్రాల జాబితా',
      'no_machinery_data': 'యంత్రాల డేటా అందుబాటులో లేదు.',
      'open_complaints_count': 'తెరిచి ఉన్న ఫిర్యాదులు / వివాదాలు: {count}',
      'user_management_title': 'వినియోగదారుల నిర్వహణ & వెండర్ ధృవీకరణ',
      'filter_all': 'అన్నీ',
      'filter_farmers': 'రైతులు',
      'filter_vendors': 'వెండర్లు',
      'filter_pending_verification': 'ధృవీకరణ పెండింగ్',
      'verify': 'ధృవీకరించండి',
      'verified_check': 'ధృవీకరించబడింది ✓',
      'all_machinery_listings': 'అన్ని యంత్రాల జాబితా',
      'hide_listing': 'దాచండి',
      'approve_listing': 'ఆమోదించండి',
      'remove_listing': 'జాబితా తొలగించండి',
      'confirm_admin_delete': 'హల-మిత్ర నుండి "{name}" ని తొలగించాలా?',
      'all_system_bookings': 'అన్ని సిస్టమ్ బుకింగ్‌లు',
      'no_bookings_filter': 'ఈ ఫిల్టర్‌కు సరిపోయే బుకింగ్‌లు లేవు',
      'complaints_disputes': 'ఫిర్యాదులు & వివాదాలు',
      'no_complaints_disputes': 'ఫిర్యాదులు లేదా వివాదాలు లేవు',
      'from_user': 'పంపినవారు: {name} ({role})',
      'admin_remarks': 'అడ్మిన్ గమనికలు: {remarks}',
      'loading_reports': 'సిస్టమ్ నివేదికలు లోడ్ అవుతున్నాయి...',
      'loading_users': 'వినియోగదారులు లోడ్ అవుతున్నారు...',
      'loading_all_machinery': 'అన్ని యంత్రాలు లోడ్ అవుతున్నాయి...',
      'loading_all_bookings': 'అన్ని బుకింగ్‌లు లోడ్ అవుతున్నాయి...',
      'loading_complaints': 'ఫిర్యాదులు లోడ్ అవుతున్నాయి...',

      // GPS & Monitoring
      'gps_monitoring_title': 'GPS & యంత్ర ఆరోగ్య పర్యవేక్షణ',
      'no_hardware_title': 'హార్డ్‌వేర్ పరికరాలు కనెక్ట్ కాలేదు',
      'no_hardware_msg':
          'హల-మిత్ర కు ఇంకా ఏ ESP8266 పరికరాలు నమోదు మరియు కనెక్ట్ చేయబడలేదు.',
      'waiting_hardware_status': 'హార్డ్‌వేర్ సెటప్ కోసం వేచి ఉంది',
      'no_hardware_sub':
          'ప్రత్యక్ష GPS స్థానాలు మరియు యంత్ర ఆరోగ్య రీడింగ్‌లను చూడటానికి మీ హార్డ్‌వేర్ పరికరాలను కనెక్ట్ చేయండి.',
      'gps_unavailable': 'GPS స్థానం అందుబాటులో లేదు',
      'device_offline': 'పరికరం ఆఫ్‌లైన్',
      'waiting_gps_fix': '{id} నుండి సరైన NEO-6M GPS సిగ్నల్ కోసం వేచి ఉంది.',
      'offline_msg':
          '{id} ఆఫ్‌లైన్‌లో ఉన్నప్పుడు ప్రత్యక్ష GPS మరియు సెన్సార్ రీడింగ్‌లు అందుబాటులో ఉండవు.',
      'connected_hardware_units': 'కనెక్ట్ చేయబడిన హార్డ్‌వేర్ యూనిట్లు',
      'device_id_label': 'పరికరం: {id}',
      'live_firebase_data': 'ప్రత్యక్ష Firebase డేటా',
      'temp_dht22': 'ఉష్ణోగ్రత (DHT22)',
      'humidity_dht22': 'తేమ (DHT22)',
      'vibration_sensor': 'కంపన సెన్సార్',
      'working_tilt_gyro': 'పని స్థితి / వంపు (Gyro)',
      'latitude': 'అక్షాంశం (Latitude)',
      'longitude': 'రేఖాంశం (Longitude)',
      'gps_location': 'GPS స్థానం',
      'last_updated_rtc': 'చివరి అప్‌డేట్ (RTC)',
      'device_status': 'పరికర స్థితి',
      'unavailable': 'అందుబాటులో లేదు',
      'esp_ready_note':
          'ESP8266 క్లౌడ్ ఇంటిగ్రేషన్ సిద్ధంగా ఉంది: Flutter యాప్ కోడ్‌లో ఎప్పుడూ Firebase Admin ప్రైవేట్ కీలను ఉంచవద్దు.',
      'loading_monitoring': 'పర్యవేక్షణ డేటా లోడ్ అవుతోంది...',

      // Notifications
      'login_to_view_notifications':
          'నోటిఫికేషన్‌లను చూడటానికి దయచేసి లాగిన్ చేయండి',
      'no_notifications_yet': 'ఇంకా నోటిఫికేషన్‌లు లేవు',
      'no_notifications_sub':
          'బుకింగ్ అభ్యర్థనలు, ఆమోదాలు, తిరస్కరణలు మరియు యంత్ర అప్‌డేట్లు ఇక్కడ కనిపిస్తాయి.',
      'mark_read': 'చదివినట్లు గుర్తించు',
      'loading_notifications': 'నోటిఫికేషన్‌లు లోడ్ అవుతున్నాయి...',

      // Categories
      'cat_all': 'అన్నీ',
      'cat_tractors': 'ట్రాక్టర్లు',
      'cat_rotavators': 'రోటవేటర్లు',
      'cat_cultivators': 'కల్టివేటర్లు',
      'cat_ploughs': 'నాగళ్లు',
      'cat_seed_drills': 'విత్తన యంత్రాలు',
      'cat_harvesters': 'హార్వెస్టర్లు',
      'cat_sprayers': 'స్ప్రేయర్లు',
      'cat_other': 'ఇతర వ్యవసాయ పరికరాలు',

      // Activities
      'act_ploughing': 'దున్నడం',
      'act_tillage': 'రోటవేషన్ / నేల తయారీ',
      'act_cultivation': 'సాగు',
      'act_sowing': 'విత్తడం',
      'act_harvesting': 'కోత',
      'act_spraying': 'పిచికారీ / సస్యరక్షణ',
      'act_levelling': 'భూమి చదును చేయడం',
      'act_transport': 'రవాణా',
      'act_other': 'ఇతరం',

      // Statuses & Conditions
      'status_pending': 'పెండింగ్',
      'status_accepted': 'ఆమోదించబడింది',
      'status_rejected': 'తిరస్కరించబడింది',
      'status_in_progress': 'పనిలో ఉంది',
      'status_completed': 'పూర్తయింది',
      'status_cancelled': 'రద్దు చేయబడింది',
      'status_available': 'అందుబాటులో ఉంది',
      'status_unavailable': 'అందుబాటులో లేదు',
      'status_verified': 'ధృవీకరించబడింది',
      'status_unverified': 'ధృవీకరించబడలేదు',
      'status_running': 'నడుస్తోంది',
      'status_idle': 'విరామం',
      'status_stopped': 'ఆపివేయబడింది',
      'status_maintenance': 'నిర్వహణ',
      'status_online': 'ఆన్‌లైన్',
      'status_offline': 'ఆఫ్‌లైన్',
      'status_connected': 'కనెక్ట్ అయింది',
      'status_normal': 'సాధారణం',
      'status_moderate': 'మధ్యస్థం',
      'status_high': 'ఎక్కువ',
      'status_open': 'తెరిచి ఉంది',
      'status_in_review': 'పరిశీలనలో ఉంది',
      'status_resolved': 'పరిష్కరించబడింది',
      'cond_excellent': 'అత్యుత్తమం',
      'cond_good': 'మంచిది',
      'cond_needs_attention': 'శ్రద్ధ అవసరం',
      'cond_under_repair': 'మరమ్మత్తులో ఉంది',
      'role_farmer': 'రైతు',
      'role_vendor': 'వెండర్',
      'role_admin': 'అడ్మిన్',
    },
  };
}
