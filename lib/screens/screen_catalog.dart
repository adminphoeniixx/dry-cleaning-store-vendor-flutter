/// Seller-app screen catalogue.
///
/// The app exposes these as independent UI states so they can later be moved
/// to named routes/API-backed controllers without changing the UI contracts.
abstract final class SellerScreens {
  static const auth = 'auth';
  static const home = 'home';
  static const orderDetail = 'order-detail';
  static const editItems = 'edit-items';
  static const riders = 'riders';
  static const profile = 'profile';
}
