import 'package:flutter/foundation.dart';

class AppConstants {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://qhpfppsdjmibucurucui.supabase.co');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'sb_publishable_EmsYOaccLHFQg2FEFFn5qw_xxqUd1bo');
  
  // Firebase Web Configuration
  static const String firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY', defaultValue: 'AIzaSyBTPxhcSEcaV_ZuuIb1xOOaexvg200mwn0');
  static const String firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'fresh-market-f1ca6');
  static const String firebaseMessagingSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID', defaultValue: '78423179368');
  static const String firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID', defaultValue: 'PASTE_YOUR_WEB_APP_ID_HERE'); // e.g., 1:78423179368:web:xxxxx
  static const String firebaseVapidKey = String.fromEnvironment('FIREBASE_VAPID_KEY', defaultValue: 'PASTE_YOUR_WEB_VAPID_KEY_HERE');

  static const String defaultBusinessName = 'PAFLY';

  // Update these coordinates to your actual PAFLY shop location.
  static const double paflyLatitude = -1.4995;
  static const double paflyLongitude = 29.6348;
  static const double baseDeliveryFee = 500;
  static const double deliveryDistanceThresholdKm = 4;
  static const double deliveryExtraKmFee = 200;
  static const double deliveryOrderThreshold = 20000;
  static const double deliveryExtraOrderPercent = 0.20;

  static const String ordersTable = 'orders';
  static const String shopsTable = 'shops';
  static const String productsTable = 'products';
  static const String categoriesTable = 'categories';
  static const String usersTable = 'users';
  static const String locationsTable = 'locations';
  static const String adminTokensTable = 'admin_tokens';
  static const String clientTokensTable = 'client_tokens';
  static const String businessProfileTable = 'business_profile';
  static const String debtsView = 'outstanding_debts';
  static const String clientSummariesView = 'client_summaries';
  static const String productsBucket = 'products';
  static const String authRecoveryRedirectUrl = kIsWeb
      ? 'https://www.pafly.rw/reset-password'
      : 'pafly://reset-password';
  static const String authConfirmationRedirectUrl = kIsWeb
      ? 'https://www.pafly.rw/auth-confirmation'
      : 'pafly://auth-confirmation';
  @Deprecated('Use authRecoveryRedirectUrl or authConfirmationRedirectUrl.')
  static const String authRedirectUrl = authRecoveryRedirectUrl;
  static const String ensureCurrentUserProfileRpc =
      'ensure_current_user_profile';

  static const String recordOrderPaymentRpc = 'record_order_payment';
  static const String recordOrderPaymentFunction = 'record-order-payment';
  static const String cancelOrderRpc = 'cancel_order';
  static const String placeOrderRpc = 'place_order';
  static const String notifyAdminOrderFunction = 'notify-admin-new-order';
  static const String notifyClientEventFunction = 'notify-client-event';
  static const String sendPasswordResetFunction = 'send-password-reset';
}
