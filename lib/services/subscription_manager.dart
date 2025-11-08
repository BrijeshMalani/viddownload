import 'dart:async';
import 'dart:io';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionManager {
  static final SubscriptionManager _instance = SubscriptionManager._internal();
  factory SubscriptionManager() => _instance;
  SubscriptionManager._internal();

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  // Your subscription product ID from Google Play Console / App Store Connect
  static const String _subscriptionId = 'weekly_premium_subscription';

  // iOS specific product ID (if different from Android)
  static const String _iosSubscriptionId = 'weekly_premium_subscription_ios';

  bool _isSubscribed = false;
  bool get isSubscribed => _isSubscribed;

  // Stream controller to notify listeners about subscription status changes
  final StreamController<bool> _subscriptionStatusController =
      StreamController<bool>.broadcast();
  Stream<bool> get subscriptionStatusStream =>
      _subscriptionStatusController.stream;

  Future<void> initialize() async {
    // Check if in-app purchase is available
    final bool available = await _inAppPurchase.isAvailable();
    if (!available) {
      print('In-app purchase not available');
      return;
    }

    // Enable pending purchases for Android
    if (Platform.isAndroid) {
      _inAppPurchase
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      // Note: enablePendingPurchases is automatically handled in newer versions
    }

    // Listen to purchase updates
    _subscription = _inAppPurchase.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription.cancel(),
      onError: (error) => print('Purchase stream error: $error'),
    );

    // Check existing subscription status
    await _checkSubscriptionStatus();
  }

  Future<void> _checkSubscriptionStatus() async {
    try {
      // Check local storage first
      final prefs = await SharedPreferences.getInstance();
      _isSubscribed = prefs.getBool('is_subscribed') ?? false;

      // Update Common.addOnOff based on subscription status
      final addOnOff = !_isSubscribed; // If subscribed, ads should be off
      await prefs.setBool('add_on_off', addOnOff);

      // Restore purchases to verify current status
      await _inAppPurchase.restorePurchases();

      // Wait a bit for restore to process
      await Future.delayed(const Duration(milliseconds: 500));

      _subscriptionStatusController.add(_isSubscribed);
    } catch (e) {
      print('Error checking subscription status: $e');
      // Still notify listeners with current status
      _subscriptionStatusController.add(_isSubscribed);
    }
  }

  Future<ProductDetails?> getProductDetails() async {
    try {
      // Use different product IDs for iOS and Android
      final String productId = Platform.isIOS
          ? _iosSubscriptionId
          : _subscriptionId;

      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails({productId});

      if (response.notFoundIDs.isNotEmpty) {
        print('Product not found: ${response.notFoundIDs}');
        print(
          'This usually means the product is not configured in App Store Connect (iOS) or Google Play Console (Android)',
        );
        return null;
      }

      if (response.productDetails.isEmpty) {
        print('No product details returned');
        return null;
      }

      return response.productDetails.first;
    } catch (e) {
      print('Error getting product details: $e');
      return null;
    }
  }

  Future<bool> purchaseSubscription() async {
    try {
      // Get product details
      final ProductDetails? productDetails = await getProductDetails();

      if (productDetails == null) {
        throw Exception('Subscription product not found');
      }

      // Create purchase param
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: productDetails,
      );

      // Start the purchase - use buyNonConsumable for subscription products
      // For subscriptions, the product type in the store determines the behavior
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
      return true;
    } catch (e) {
      print('Error purchasing subscription: $e');
      return false;
    }
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      await _handlePurchase(purchaseDetails);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchaseDetails) async {
    if (purchaseDetails.status == PurchaseStatus.purchased) {
      // Verify the purchase (you should implement server-side verification in production)
      await _verifyPurchase(purchaseDetails);

      // Update subscription status
      await _updateSubscriptionStatus(true);
    } else if (purchaseDetails.status == PurchaseStatus.error) {
      print('Purchase error: ${purchaseDetails.error}');
      // Notify about purchase failure
      _subscriptionStatusController.add(false);
    } else if (purchaseDetails.status == PurchaseStatus.restored) {
      // Handle restored purchase
      final String productId = Platform.isIOS
          ? _iosSubscriptionId
          : _subscriptionId;
      if (purchaseDetails.productID == productId) {
        await _updateSubscriptionStatus(true);
      }
    }

    // Complete the purchase
    if (purchaseDetails.pendingCompletePurchase) {
      await _inAppPurchase.completePurchase(purchaseDetails);
    }
  }

  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // In production, you should verify the purchase with your server
    // For now, we'll just check if it's the correct product
    final String productId = Platform.isIOS
        ? _iosSubscriptionId
        : _subscriptionId;
    if (purchaseDetails.productID == productId) {
      print('Purchase verified successfully');
      return;
    }
    throw Exception('Purchase verification failed');
  }

  Future<void> _updateSubscriptionStatus(bool isSubscribed) async {
    _isSubscribed = isSubscribed;

    // Save to local storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_subscribed', isSubscribed);

    // Update Common.addOnOff to disable ads when subscribed
    if (isSubscribed) {
      // Disable ads when subscribed
      try {
        await prefs.setBool('add_on_off', false);
        // Also update Common.addOnOff immediately
        // Note: We'll need to import Common or use a callback
        // For now, we'll update SharedPreferences and let app reload it
      } catch (e) {
        print('Error updating add_on_off: $e');
      }
    } else {
      // Re-enable ads when subscription expires
      try {
        await prefs.setBool('add_on_off', true);
      } catch (e) {
        print('Error updating add_on_off: $e');
      }
    }

    // Notify listeners
    _subscriptionStatusController.add(isSubscribed);

    print('Subscription status updated: $isSubscribed');
  }

  Future<void> restorePurchases() async {
    try {
      await _inAppPurchase.restorePurchases();
    } catch (e) {
      print('Error restoring purchases: $e');
      rethrow;
    }
  }

  // Method to manually check and update subscription status
  Future<bool> checkSubscriptionValidity() async {
    try {
      // In a real app, you would check with your server or Google Play Billing
      // For now, we'll check local storage and restore purchases
      await _inAppPurchase.restorePurchases();
      return _isSubscribed;
    } catch (e) {
      print('Error checking subscription validity: $e');
      return false;
    }
  }

  void dispose() {
    _subscription.cancel();
    _subscriptionStatusController.close();
  }
}
