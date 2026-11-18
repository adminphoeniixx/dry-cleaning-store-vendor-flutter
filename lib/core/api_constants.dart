class ApiConstants {
  ApiConstants._();
  static const baseUrl =
      'https://projects-mamchandi-laravel.rmsiry.easypanel.host/api/v1';
  static const sendOtp = '/auth/otp/send';
  static const verifyOtp = '/auth/otp/verify';
  static const registerStore = '/auth/register-store';
  static const orders = '/orders';
  static const notifications = '/notifications';
  static const unreadNotifications = '/notifications/unread-count';
  static const storeRiders = '/store/riders';
  static const me = '/me';
  static const logout = '/auth/logout';
}
