class ApiConstants {
  ApiConstants._();

  // Base URLs
  static const String baseUrlDev = 'http://localhost:8000/api/v1';
  static const String baseUrlAndroid = 'http://10.0.2.2:8000/api/v1';
  static const String baseUrl = baseUrlDev;

  // Auth endpoints
  static const String kAuthSendOtp = '/auth/send-otp';
  static const String kAuthVerifyOtp = '/auth/verify-otp';
  static const String kAuthRegister = '/auth/register';
  static const String kAuthLogin = '/auth/login';
  static const String kAuthRefresh = '/auth/refresh';
  static const String kAuthLogout = '/auth/logout';
  static const String kAuthRole = '/auth/role';

  // User endpoints
  static const String kUsersMe = '/users/me';
  static const String kUsersMeProfileImage = '/users/me/profile-image';

  // Farmland endpoints
  static const String kFarmlands = '/farmlands';

  // Equipment endpoints
  static const String kEquipment = '/equipment';

  // Jobs endpoints
  static const String kJobs = '/jobs';
  static const String kJobsNearby = '/jobs/nearby';
  static const String kJobsApplies = '/jobs/applies';

  // Dryer endpoints
  static const String kDryers = '/dryers';
  static const String kDryersNearby = '/dryers/nearby';
  static const String kDryerBookings = '/dryer-bookings';

  // Geo endpoints
  static const String kGeoNearby = '/geo/nearby';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
