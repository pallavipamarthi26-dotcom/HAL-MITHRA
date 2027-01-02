import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'demo_data_service.dart';
import 'firebase_service.dart';

/// Handles authentication and current-user session state for HALA-MITRA.
///
/// SECURITY RULES:
/// - Uses Firebase Authentication when Firebase is configured.
/// - Never stores plain-text passwords in Firestore.
/// - Users CANNOT self-assign or escalate their role to 'admin'.
/// - When Firebase is NOT configured yet, explicit Demo Preview sessions
///   are provided so the UI can be demonstrated honestly.
class AuthService extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;
  bool _isInitializing = false;
  bool _isDemoSession = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  bool get isDemoMode => !FirebaseService.isInitialized;
  bool get isDemoSession => _isDemoSession;
  String? get errorMessage => _errorMessage;
  bool get isEmailVerified {
    if (!FirebaseService.isInitialized) return false;
    return FirebaseAuth.instance.currentUser?.emailVerified ?? false;
  }

  AuthService() {
    _initSession();
  }

  Future<void> _initSession() async {
    if (!FirebaseService.isInitialized) return;
    _isInitializing = true;
    notifyListeners();

    if (kIsWeb) {
      try {
        await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
      } catch (e) {
        debugPrint('Web persistence setup note: $e');
      }
    }

    final currentFbUser = FirebaseAuth.instance.currentUser;
    if (currentFbUser != null) {
      await _loadUserProfile(currentFbUser.uid);
    }
    _isInitializing = false;
    notifyListeners();

    FirebaseAuth.instance.authStateChanges().listen((User? fbUser) async {
      if (fbUser == null) {
        _currentUser = null;
        _isDemoSession = false;
        notifyListeners();
      } else if (_currentUser?.uid != fbUser.uid) {
        await _loadUserProfile(fbUser.uid);
      }
    });
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(uid)
          .get();
      if (doc.exists && doc.data() != null) {
        final loaded = AppUser.fromMap(doc.data()!, id: doc.id);
        if (!loaded.isActive) {
          await FirebaseAuth.instance.signOut();
          _currentUser = null;
          _isDemoSession = false;
          _errorMessage =
              'Your account has been deactivated by an administrator. '
              'Please contact HALA-MITRA support.';
          notifyListeners();
          return;
        }
        _currentUser = loaded;
        _isDemoSession = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Could not load user profile: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  static const Map<String, String> _adminUsernameToEmail = {
    'swapna': 'saiswapnamothukuri@gmail.com',
  };

  /// Exposes mapped email for an admin username (for testing/verification).
  static String? resolveAdminEmail(String adminName) {
    final normalized = adminName.trim().toLowerCase();
    return _adminUsernameToEmail[normalized];
  }

  /// Validates an admin Firestore document strictly against Firebase Auth UID,
  /// role == 'admin', and isActive == true.
  static String? validateAdminDocument({
    required String authUid,
    required String docId,
    required Map<String, dynamic>? data,
  }) {
    if (data == null || docId != authUid) {
      return 'Admin profile UID does not match your Firebase Authentication UID.';
    }
    final role = (data['role'] ?? '').toString().trim().toLowerCase();
    if (role != AppConstants.roleAdmin) {
      return 'Access denied: this account does not have administrator role.';
    }
    if (data['isActive'] != true) {
      return 'Administrator account is currently inactive.';
    }
    return null;
  }

  /// Sign in with email and password via Firebase Authentication (Farmer / Vendor).
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (!FirebaseService.isInitialized) {
      _isLoading = false;
      _errorMessage =
          'Firebase is not configured yet. Please configure Firebase '
          '(see docs/FIREBASE_SETUP.md) or use the clearly labelled Demo Preview buttons below.';
      notifyListeners();
      return false;
    }

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid != null) {
        await _loadUserProfile(uid);
      }
      _isLoading = false;
      notifyListeners();
      return _currentUser != null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Login failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Secure Admin Login using Admin Name + Password.
  /// Maps the Admin username to the registered Admin email, authenticates via
  /// Firebase Authentication, and verifies UID match, role == 'admin', and
  /// isActive == true in Firestore before granting access.
  Future<bool> loginAdmin({
    required String adminName,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final mappedEmail = resolveAdminEmail(adminName);
    if (mappedEmail == null) {
      _isLoading = false;
      _errorMessage = 'Invalid Admin Name. Please check and try again.';
      notifyListeners();
      return false;
    }

    if (!FirebaseService.isInitialized) {
      _isLoading = false;
      _errorMessage =
          'Firebase is not configured yet. Configure Firebase or use Demo Mode.';
      notifyListeners();
      return false;
    }

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: mappedEmail,
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        _isLoading = false;
        _errorMessage = 'Authentication failed. No user returned.';
        notifyListeners();
        return false;
      }

      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(fbUser.uid)
          .get();

      final validationError = validateAdminDocument(
        authUid: fbUser.uid,
        docId: doc.id,
        data: doc.exists ? doc.data() : null,
      );

      if (validationError != null) {
        await FirebaseAuth.instance.signOut();
        _currentUser = null;
        _isDemoSession = false;
        _errorMessage = validationError;
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = AppUser.fromMap(doc.data()!, id: doc.id);
      _isDemoSession = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Admin login failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Explicit preview login ONLY available while Firebase is not configured.
  void enterDemoSession(String role) {
    if (FirebaseService.isInitialized) return;
    switch (role) {
      case AppConstants.roleVendor:
        _currentUser = DemoDataService.demoVendor;
        break;
      case AppConstants.roleAdmin:
        _currentUser = DemoDataService.demoAdmin;
        break;
      default:
        _currentUser = DemoDataService.demoFarmer;
    }
    _isDemoSession = true;
    _errorMessage = null;
    notifyListeners();
  }

  /// Register a new Farmer using Firebase Authentication + Firestore.
  /// Never stores passwords in Firestore.
  Future<bool> registerFarmer({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String village,
    required String district,
    required String state,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (!FirebaseService.isInitialized) {
      _isLoading = false;
      _errorMessage =
          'Firebase is not configured yet. Configure Firebase to create real '
          'farmer accounts, or use Demo Preview to explore the app.';
      notifyListeners();
      return false;
    }

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final db = FirebaseFirestore.instance;
      final now = FieldValue.serverTimestamp();

      final userData = {
        'uid': uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'role': AppConstants.roleFarmer,
        'village': village.trim(),
        'district': district.trim(),
        'state': state.trim(),
        'isVerified': true,
        'isActive': true,
        'createdAt': now,
      };

      await db.collection(AppConstants.colUsers).doc(uid).set(userData);
      await db.collection(AppConstants.colFarmers).doc(uid).set(userData);

      _currentUser = AppUser(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: AppConstants.roleFarmer,
        village: village.trim(),
        district: district.trim(),
        state: state.trim(),
        isVerified: true,
        createdAt: DateTime.now(),
      );
      _isDemoSession = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register a new Vendor / Custom Hiring Centre using Firebase Auth + Firestore.
  /// Vendors start with isVerified = false until an Admin verifies them.
  Future<bool> registerVendor({
    required String vendorName,
    required String phone,
    required String email,
    required String password,
    required String organizationName,
    required String village,
    required String district,
    required String address,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (!FirebaseService.isInitialized) {
      _isLoading = false;
      _errorMessage =
          'Firebase is not configured yet. Configure Firebase to create real '
          'vendor accounts, or use Demo Preview to explore the app.';
      notifyListeners();
      return false;
    }

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final db = FirebaseFirestore.instance;
      final now = FieldValue.serverTimestamp();

      final userData = {
        'uid': uid,
        'fullName': vendorName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'role': AppConstants.roleVendor,
        'organizationName': organizationName.trim(),
        'village': village.trim(),
        'district': district.trim(),
        'address': address.trim(),
        'isVerified': false, // Admin must verify
        'isActive': true,
        'createdAt': now,
      };

      await db.collection(AppConstants.colUsers).doc(uid).set(userData);
      await db.collection(AppConstants.colVendors).doc(uid).set(userData);

      _currentUser = AppUser(
        uid: uid,
        fullName: vendorName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: AppConstants.roleVendor,
        organizationName: organizationName.trim(),
        village: village.trim(),
        district: district.trim(),
        address: address.trim(),
        isVerified: false,
        createdAt: DateTime.now(),
      );
      _isDemoSession = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Send a Firebase password reset email.
  Future<bool> sendPasswordReset(String email) async {
    if (!FirebaseService.isInitialized) {
      _errorMessage =
          'Password reset requires Firebase Authentication to be configured.';
      notifyListeners();
      return false;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code);
      notifyListeners();
      return false;
    }
  }

  /// Send a Firebase email verification link to the signed-in user.
  Future<bool> sendEmailVerification() async {
    if (!FirebaseService.isInitialized) {
      _errorMessage = 'Email verification requires Firebase to be configured.';
      notifyListeners();
      return false;
    }
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null && !fbUser.emailVerified) {
        await fbUser.sendEmailVerification();
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e.code);
      notifyListeners();
      return false;
    }
  }

  /// Safely update editable contact details for the signed-in user.
  /// Role, isVerified, and isActive are intentionally NEVER modifiable here.
  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    String? village,
    String? district,
    String? state,
    String? organizationName,
    String? address,
  }) async {
    final user = _currentUser;
    if (user == null) return false;

    final updated = user.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim(),
      village: (village ?? user.village).trim(),
      district: (district ?? user.district).trim(),
      state: (state ?? user.state).trim(),
      organizationName: (organizationName ?? user.organizationName).trim(),
      address: (address ?? user.address).trim(),
    );

    if (!FirebaseService.isInitialized) {
      _currentUser = updated;
      notifyListeners();
      return true;
    }

    try {
      final payload = <String, dynamic>{
        'fullName': updated.fullName,
        'phone': updated.phone,
        'village': updated.village,
        'district': updated.district,
        'state': updated.state,
        'organizationName': updated.organizationName,
        'address': updated.address,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      final db = FirebaseFirestore.instance;
      await db.collection(AppConstants.colUsers).doc(user.uid).update(payload);
      if (user.isFarmer) {
        await db
            .collection(AppConstants.colFarmers)
            .doc(user.uid)
            .set(payload, SetOptions(merge: true));
      } else if (user.isVendor) {
        await db
            .collection(AppConstants.colVendors)
            .doc(user.uid)
            .set(payload, SetOptions(merge: true));
      }
      _currentUser = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not update profile: $e';
      notifyListeners();
      return false;
    }
  }

  /// Refresh the current user profile from Firestore (if live Firebase).
  Future<void> refreshProfile() async {
    if (FirebaseService.isInitialized && _currentUser != null) {
      await _loadUserProfile(_currentUser!.uid);
    }
  }

  /// Sign out cleanly.
  Future<void> logout() async {
    if (FirebaseService.isInitialized) {
      await FirebaseAuth.instance.signOut();
    }
    _currentUser = null;
    _isDemoSession = false;
    _errorMessage = null;
    notifyListeners();
  }

  String _friendlyAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return 'Authentication error ($code). Please try again.';
    }
  }
}
