import '../models/booking_model.dart';
import '../models/complaint_model.dart';
import '../models/machinery_model.dart';
import '../models/maintenance_model.dart';
import '../models/notification_model.dart';
import '../models/sensor_model.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';

/// Provides clearly labelled SAMPLE data for Demonstration Mode when Firebase
/// is not yet configured (or when inspecting the IoT monitoring demo).
///
/// NOTE: None of these records pretend to be live sensor feeds or real users.
class DemoDataService {
  DemoDataService._();

  static final AppUser demoFarmer = AppUser(
    uid: 'demo_farmer_1',
    fullName: 'Ramesh Kumar (Demo Farmer)',
    email: 'farmer.demo@halamitra.local',
    phone: '9876543210',
    role: AppConstants.roleFarmer,
    village: 'Peddapalli',
    district: 'Warangal',
    state: 'Telangana',
    isVerified: true,
    createdAt: DateTime(2026, 10, 10),
  );

  static final AppUser demoVendor = AppUser(
    uid: 'demo_vendor_1',
    fullName: 'Srinivas Rao (Demo Vendor)',
    email: 'vendor.demo@halamitra.local',
    phone: '9848012345',
    role: AppConstants.roleVendor,
    organizationName: 'GreenField CHC Centre',
    village: 'Kazipet',
    district: 'Warangal',
    state: 'Telangana',
    address: 'Plot 14, Agri Market Road, Kazipet',
    isVerified: true,
    createdAt: DateTime(2026, 9, 15),
  );

  static final AppUser demoVendorPending = AppUser(
    uid: 'demo_vendor_2',
    fullName: 'Lakshmi Devi (Demo CHC)',
    email: 'chc.pending@halamitra.local',
    phone: '9000112233',
    role: AppConstants.roleVendor,
    organizationName: 'Rythu Mitra Equipment Hub',
    village: 'Tenali',
    district: 'Guntur',
    state: 'Andhra Pradesh',
    address: 'Main Road, Near Rythu Bazaar, Tenali',
    isVerified: false,
    createdAt: DateTime(2026, 12, 1),
  );

  static final AppUser demoAdmin = AppUser(
    uid: 'demo_admin_1',
    fullName: 'HALA-MITRA Admin (Demo)',
    email: 'admin.demo@halamitra.local',
    phone: '9999900000',
    role: AppConstants.roleAdmin,
    village: 'Hyderabad',
    district: 'Hyderabad',
    state: 'Telangana',
    isVerified: true,
    createdAt: DateTime(2026, 8, 1),
  );

  static List<AppUser> initialUsers() => [
        demoFarmer,
        AppUser(
          uid: 'demo_farmer_2',
          fullName: 'Venkatesh Goud',
          email: 'venkatesh@halamitra.local',
          phone: '9123456780',
          role: AppConstants.roleFarmer,
          village: 'Ghanpur',
          district: 'Warangal',
          state: 'Telangana',
          isVerified: true,
          createdAt: DateTime(2026, 11, 4),
        ),
        demoVendor,
        demoVendorPending,
        demoAdmin,
      ];

  static List<MachineryModel> initialMachinery() => [
        MachineryModel(
          id: 'mach_1',
          vendorId: 'demo_vendor_1',
          vendorName: 'Srinivas Rao',
          organizationName: 'GreenField CHC Centre',
          name: 'Mahindra 575 DI Tractor',
          category: 'Tractors',
          model: '575 DI XP Plus (47 HP)',
          description:
              'Reliable multi-purpose 47 HP tractor suitable for ploughing, tillage, haulage, and sowing operations.',
          specifications:
              '47 HP, 4-cylinder engine, 8F+2R gears, 1500 kg lift capacity, diesel.',
          suitableActivities: ['Ploughing', 'Tillage / Rotavation', 'Transportation'],
          pricePerHour: 650,
          pricePerDay: 4200,
          village: 'Kazipet',
          district: 'Warangal',
          state: 'Telangana',
          isAvailable: true,
          deviceId: 'ESP8266-HM-001',
          createdAt: DateTime(2026, 10, 2),
        ),
        MachineryModel(
          id: 'mach_2',
          vendorId: 'demo_vendor_1',
          vendorName: 'Srinivas Rao',
          organizationName: 'GreenField CHC Centre',
          name: 'FieldKing 6ft Rotavator',
          category: 'Rotavators',
          model: 'FKRT-6FT Heavy Duty',
          description:
              'Heavy-duty rotary tiller designed for fast seedbed preparation in dry and wet soils.',
          specifications:
              '6 ft working width, 42 L-type blades, 45–55 HP tractor compatible.',
          suitableActivities: ['Tillage / Rotavation', 'Land Levelling'],
          pricePerHour: 400,
          pricePerDay: 2500,
          village: 'Kazipet',
          district: 'Warangal',
          state: 'Telangana',
          isAvailable: true,
          deviceId: 'ESP8266-HM-002',
          createdAt: DateTime(2026, 10, 12),
        ),
        MachineryModel(
          id: 'mach_3',
          vendorId: 'demo_vendor_1',
          vendorName: 'Srinivas Rao',
          organizationName: 'GreenField CHC Centre',
          name: 'John Deere 5050D Tractor',
          category: 'Tractors',
          model: '5050D (50 HP) 4WD',
          description:
              'High-torque 4WD tractor well suited for heavy soil ploughing and harvester attachments.',
          specifications:
              '50 HP, Power Steering, Oil Immersed Brakes, 1600 kg lift.',
          suitableActivities: ['Ploughing', 'Cultivation', 'Harvesting'],
          pricePerHour: 750,
          pricePerDay: 4900,
          village: 'Hanamkonda',
          district: 'Warangal',
          state: 'Telangana',
          isAvailable: false,
          deviceId: 'ESP8266-HM-003',
          createdAt: DateTime(2026, 10, 20),
        ),
        MachineryModel(
          id: 'mach_4',
          vendorId: 'demo_vendor_2',
          vendorName: 'Lakshmi Devi',
          organizationName: 'Rythu Mitra Equipment Hub',
          name: 'Automatic Seed Drill (9-Tyne)',
          category: 'Seed Drills',
          model: 'RM-SD9 Multi-Crop',
          description:
              'Precision seed-cum-fertilizer drill for uniform row spacing and reduced seed wastage.',
          specifications:
              '9 tynes, adjustable row spacing, suitable for paddy, maize, cotton, pulses.',
          suitableActivities: ['Sowing / Seeding'],
          pricePerHour: 350,
          pricePerDay: 2200,
          village: 'Tenali',
          district: 'Guntur',
          state: 'Andhra Pradesh',
          isAvailable: true,
          createdAt: DateTime(2026, 11, 2),
        ),
        MachineryModel(
          id: 'mach_5',
          vendorId: 'demo_vendor_2',
          vendorName: 'Lakshmi Devi',
          organizationName: 'Rythu Mitra Equipment Hub',
          name: 'Kubota Combine Harvester',
          category: 'Harvesters',
          model: 'DC-68G-HK',
          description:
              'High-efficiency paddy and wheat combine harvester ideal for wet and lodged crops.',
          specifications:
              '68 HP diesel engine, 2.0 m cutting width, crawler track.',
          suitableActivities: ['Harvesting'],
          pricePerHour: 1800,
          pricePerDay: 12000,
          village: 'Tenali',
          district: 'Guntur',
          state: 'Andhra Pradesh',
          isAvailable: true,
          createdAt: DateTime(2026, 11, 10),
        ),
        MachineryModel(
          id: 'mach_6',
          vendorId: 'demo_vendor_1',
          vendorName: 'Srinivas Rao',
          organizationName: 'GreenField CHC Centre',
          name: 'Power Boom Sprayer 400L',
          category: 'Sprayers',
          model: 'AgriSpray BS-400',
          description:
              'Tractor-mounted boom sprayer for uniform fertilizer and pest control spraying.',
          specifications:
              '400 L tank, 12 m boom span, pressure regulator gauge.',
          suitableActivities: ['Spraying / Pest Control'],
          pricePerHour: 300,
          pricePerDay: 1800,
          village: 'Peddapalli',
          district: 'Warangal',
          state: 'Telangana',
          isAvailable: true,
          createdAt: DateTime(2026, 11, 18),
        ),
      ];

  static List<BookingModel> initialBookings() => [
        BookingModel(
          id: 'book_1',
          machineryId: 'mach_1',
          machineryName: 'Mahindra 575 DI Tractor',
          machineryCategory: 'Tractors',
          farmerId: 'demo_farmer_1',
          farmerName: 'Ramesh Kumar (Demo Farmer)',
          farmerPhone: '9876543210',
          vendorId: 'demo_vendor_1',
          vendorName: 'Srinivas Rao',
          startDate: DateTime(2026, 12, 27),
          endDate: DateTime(2026, 12, 28),
          farmerLocation: 'Survey 42, Peddapalli, Warangal',
          agriculturalActivity: 'Ploughing',
          notes: '2-acre paddy field preparation.',
          status: AppConstants.statusPending,
          pricePerDay: 4200,
          estimatedCost: 8400,
          createdAt: DateTime(2026, 12, 25, 10, 30),
        ),
        BookingModel(
          id: 'book_2',
          machineryId: 'mach_2',
          machineryName: 'FieldKing 6ft Rotavator',
          machineryCategory: 'Rotavators',
          farmerId: 'demo_farmer_1',
          farmerName: 'Ramesh Kumar (Demo Farmer)',
          farmerPhone: '9876543210',
          vendorId: 'demo_vendor_1',
          vendorName: 'Srinivas Rao',
          startDate: DateTime(2026, 12, 26),
          endDate: DateTime(2026, 12, 26),
          farmerLocation: 'Near Canal Road, Peddapalli',
          agriculturalActivity: 'Tillage / Rotavation',
          notes: 'Morning slot preferred.',
          status: AppConstants.statusAccepted,
          pricePerDay: 2500,
          estimatedCost: 2500,
          createdAt: DateTime(2026, 12, 23, 15, 0),
        ),
        BookingModel(
          id: 'book_3',
          machineryId: 'mach_5',
          machineryName: 'Kubota Combine Harvester',
          machineryCategory: 'Harvesters',
          farmerId: 'demo_farmer_2',
          farmerName: 'Venkatesh Goud',
          farmerPhone: '9123456780',
          vendorId: 'demo_vendor_2',
          vendorName: 'Lakshmi Devi',
          startDate: DateTime(2026, 12, 18),
          endDate: DateTime(2026, 12, 19),
          farmerLocation: 'Ghanpur, Warangal',
          agriculturalActivity: 'Harvesting',
          notes: 'Completed paddy harvest.',
          status: AppConstants.statusCompleted,
          pricePerDay: 12000,
          estimatedCost: 24000,
          createdAt: DateTime(2026, 12, 14, 9, 0),
        ),
      ];

  static List<MaintenanceModel> initialMaintenance() => [
        MaintenanceModel(
          id: 'maint_1',
          vendorId: 'demo_vendor_1',
          machineryId: 'mach_1',
          machineryName: 'Mahindra 575 DI Tractor',
          serviceDate: DateTime(2026, 11, 20),
          details: 'Engine oil change, air filter cleaned, tyre pressure checked.',
          condition: 'Excellent',
          nextServiceDate: DateTime(2027, 2, 20),
          createdAt: DateTime(2026, 11, 20),
        ),
        MaintenanceModel(
          id: 'maint_2',
          vendorId: 'demo_vendor_1',
          machineryId: 'mach_3',
          machineryName: 'John Deere 5050D Tractor',
          serviceDate: DateTime(2026, 12, 12),
          details: 'Hydraulic hose replaced and brake inspection scheduled.',
          condition: 'Needs Attention',
          nextServiceDate: DateTime(2027, 1, 15),
          createdAt: DateTime(2026, 12, 12),
        ),
      ];

  static List<AppNotification> initialNotifications() => [
        AppNotification(
          id: 'notif_1',
          userId: 'demo_farmer_1',
          title: 'Booking Accepted',
          message:
              'Your booking for FieldKing 6ft Rotavator was accepted by Srinivas Rao.',
          type: 'booking',
          isRead: false,
          createdAt: DateTime(2026, 12, 24, 9, 15),
        ),
        AppNotification(
          id: 'notif_2',
          userId: 'demo_vendor_1',
          title: 'New Booking Request',
          message:
              'Ramesh Kumar requested Mahindra 575 DI Tractor for Ploughing.',
          type: 'booking',
          isRead: false,
          createdAt: DateTime(2026, 12, 25, 10, 31),
        ),
        AppNotification(
          id: 'notif_3',
          userId: 'demo_farmer_1',
          title: 'Demo Mode Active',
          message:
              'Sensor and GPS panels show clearly labelled demonstration data until ESP8266 hardware is connected.',
          type: 'monitoring',
          isRead: true,
          createdAt: DateTime(2026, 12, 25, 8, 0),
        ),
      ];

  static List<ComplaintModel> initialComplaints() => [
        ComplaintModel(
          id: 'comp_1',
          userId: 'demo_farmer_2',
          userName: 'Venkatesh Goud',
          userRole: 'farmer',
          subject: 'Delayed arrival notification',
          description:
              'Requesting an SMS/app reminder 1 hour before machinery dispatch.',
          status: 'Open',
          createdAt: DateTime(2026, 12, 22),
        ),
      ];

  /// Clearly labelled SAMPLE ESP8266 + NEO-6M GPS + DHT22 + Gyro + Vibration data.
  static List<SensorDataModel> initialSensorData() => [
        SensorDataModel(
          deviceId: 'ESP8266-HM-001',
          machineryId: 'mach_1',
          machineryName: 'Mahindra 575 DI Tractor',
          latitude: 17.9784,
          longitude: 79.5941,
          locationLabel: 'Sample Location: Near Kazipet, Warangal',
          temperatureC: 31.4,
          humidityPercent: 56.0,
          vibrationStatus: 'Moderate',
          vibrationDetected: true,
          tiltAngle: 3.2,
          workingStatus: 'Running',
          isOnline: true,
          isSampleData: true,
          lastUpdated: DateTime.now().subtract(const Duration(minutes: 2)),
        ),
        SensorDataModel(
          deviceId: 'ESP8266-HM-002',
          machineryId: 'mach_2',
          machineryName: 'FieldKing 6ft Rotavator',
          latitude: 17.9689,
          longitude: 79.5322,
          locationLabel: 'Sample Location: Peddapalli Farm Zone',
          temperatureC: 29.8,
          humidityPercent: 61.5,
          vibrationStatus: 'Normal',
          vibrationDetected: false,
          tiltAngle: 1.1,
          workingStatus: 'Idle',
          isOnline: true,
          isSampleData: true,
          lastUpdated: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        SensorDataModel(
          deviceId: 'ESP8266-HM-003',
          machineryId: 'mach_3',
          machineryName: 'John Deere 5050D Tractor',
          latitude: 18.0052,
          longitude: 79.5567,
          locationLabel: 'Sample Location: Hanamkonda CHC Shed',
          temperatureC: 27.2,
          humidityPercent: 64.0,
          vibrationStatus: 'Normal',
          vibrationDetected: false,
          tiltAngle: 0.4,
          workingStatus: 'Stopped',
          isOnline: false,
          isSampleData: true,
          lastUpdated: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      ];
}
