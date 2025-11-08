import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viddownloader/ui/purchase_success_screen.dart';
import 'package:viddownloader/ui/screens/webview_screen.dart';
import '../Utils/common.dart';
import '../services/ad_manager.dart';
import '../services/subscription_manager.dart';
import 'home_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _isLoading = false;
  bool _isPriceLoading = true;
  String _priceText = "Loading...";
  StreamSubscription<bool>? _subscriptionStatusSubscription;

  @override
  void initState() {
    super.initState();
    // Initialize subscription manager
    SubscriptionManager().initialize();
    // Fetch product price
    _fetchProductPrice();

    // Listen to subscription status changes
    _subscriptionStatusSubscription = SubscriptionManager()
        .subscriptionStatusStream
        .listen((isSubscribed) {
          if (isSubscribed && mounted) {
            // Navigate to success screen when subscription is activated
            _navigateToSuccessScreen();
          }
        });
  }

  @override
  void dispose() {
    _subscriptionStatusSubscription?.cancel();
    super.dispose();
  }

  void _navigateToSuccessScreen() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const PurchaseSuccessScreen()),
      );
    }
  }

  Future<void> _fetchProductPrice() async {
    try {
      final productDetails = await SubscriptionManager().getProductDetails();
      if (productDetails != null && mounted) {
        setState(() {
          _priceText = "${productDetails.price}/weekly plan";
          _isPriceLoading = false;
        });
      } else {
        // Product not available - show fallback price
        if (mounted) {
          setState(() {
            _priceText = "₹.../weekly Plan"; // Fallback
            _isPriceLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _priceText = "₹.../weekly plan"; // Fallback
          _isPriceLoading = false;
        });
      }
    }
  }

  Future<void> _handlePurchase() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Check if product is available
      final productDetails = await SubscriptionManager().getProductDetails();

      if (productDetails == null) {
        // Product not available - show error or allow demo mode
        if (mounted) {
          setState(() {
            _isLoading = false;
          });

          // Show dialog for demo mode
          final shouldContinue = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Product Not Available'),
                content: const Text(
                  'The subscription product is not configured yet. Would you like to test the subscription flow?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Test'),
                  ),
                ],
              );
            },
          );

          if (shouldContinue == true) {
            // Simulate purchase for testing
            await _simulatePurchase();
            _navigateToSuccessScreen();
          }
        }
        return;
      }

      // Product available - proceed with real purchase
      final success = await SubscriptionManager().purchaseSubscription();

      if (!success) {
        // Show error message
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Purchase failed. Please try again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
      // Note: Navigation to success screen will happen via subscription status stream
      // Don't set loading to false here - wait for purchase completion
    } catch (e) {
      // Show error message
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Purchase failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _simulatePurchase() async {
    // Simulate purchase delay
    await Future.delayed(const Duration(seconds: 2));

    // Mark as subscribed for demo purposes
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_subscribed', true);

    // Update SubscriptionManager status
    await SubscriptionManager().checkSubscriptionValidity();

    print('Demo purchase completed - user marked as subscribed');
  }

  Future<void> _showRestoreConfirmationDialog() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 10,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.grey[50]!],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.blue[400]!, Colors.blue[600]!],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.restore,
                    color: Colors.white,
                    size: 40,
                  ),
                ),

                const SizedBox(height: 20),

                // Title
                const Text(
                  'Restore Purchases',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 12),

                // Description
                Text(
                  'Do you want to restore your previous purchases? This will check your account for any existing subscriptions.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                // Buttons
                Row(
                  children: [
                    // Cancel Button
                    Expanded(
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Restore Button
                    Expanded(
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [Colors.blue[500]!, Colors.blue[600]!],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.of(context).pop();
                            await _performRestore();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Restore',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _performRestore() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                const SizedBox(height: 20),
                Text(
                  'Restoring purchases...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      await SubscriptionManager().restorePurchases();

      // Wait a bit for purchase stream to process
      await Future.delayed(const Duration(seconds: 2));

      // Check subscription status
      final isSubscribed = SubscriptionManager().isSubscribed;

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Show result dialog
      if (mounted) {
        if (isSubscribed) {
          _showRestoreResultDialog(
            true,
            'Purchases restored successfully! Your subscription has been activated.',
          );
          // Navigate to success screen after a delay
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              _navigateToSuccessScreen();
            }
          });
        } else {
          _showRestoreResultDialog(
            false,
            'No active subscription found. Please purchase a subscription to continue.',
          );
        }
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        // Show error dialog
        _showRestoreResultDialog(false, 'Restore failed: ${e.toString()}');
      }
    }
  }

  Future<void> _showRestoreResultDialog(bool isSuccess, String message) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 10,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.grey[50]!],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isSuccess
                          ? [Colors.green[400]!, Colors.green[600]!]
                          : [Colors.red[400]!, Colors.red[600]!],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isSuccess ? Colors.green : Colors.red)
                            .withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    isSuccess ? Icons.check_circle : Icons.error,
                    color: Colors.white,
                    size: 40,
                  ),
                ),

                const SizedBox(height: 20),

                // Title
                Text(
                  isSuccess ? 'Success!' : 'Error',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isSuccess ? Colors.green[700] : Colors.red[700],
                  ),
                ),

                const SizedBox(height: 12),

                // Message
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                // OK Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSuccess
                          ? Colors.green[500]
                          : Colors.red[500],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:AppBar(
        backgroundColor: Colors.white,
        actions: [
          IconButton(
          onPressed: () {
            if (Common.interstitial_ad_id.isNotEmpty) {
              AdManager().showInterstitialAd();
            }
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => HomeScreen(),
              ),
            );
          },
          icon: Icon(Icons.close),
          iconSize: 25,
          color: Colors.black,
        ),
        ],
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Best Offer Badge
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.red, Colors.orange],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.yellow,
                                    size: 20,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "Best Offer",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
          
                          SizedBox(height: 5),
          
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Start Today With Best Offer",
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
          
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Unlock VIP Features & Enjoy Unlimited Access",
                              style: TextStyle(fontSize: 16, color: Colors.black),
                              textAlign: TextAlign.center,
                            ),
                          ),
          
                          SizedBox(height: 20),
          
                          // Feature Comparison Table
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.5),
                                  spreadRadius: 5,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Header
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(child: Container()),
                                      Container(
                                        width: 70,
                                        child: Text(
                                          "FREE",
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Container(
                                        width: 70,
                                        padding: EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          "PREMIUM",
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
          
                                // Feature rows
                                _buildFeatureRow(
                                  Icons.video_library,
                                  "Browse Videos",
                                  true,
                                  true,
                                ),
                                _buildFeatureRow(
                                  Icons.speed,
                                  "4X Faster Speed",
                                  false,
                                  true,
                                ),
                                _buildFeatureRow(
                                  Icons.download,
                                  "Unlimited Video Saver",
                                  false,
                                  true,
                                ),
                                _buildFeatureRow(
                                  Icons.music_note,
                                  "MP4 To MP3 Converter",
                                  false,
                                  true,
                                ),
                                _buildFeatureRow(
                                  Icons.block,
                                  "Ad-Free Experience",
                                  false,
                                  true,
                                ),
                              ],
                            ),
                          ),
          
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              InkWell(
                                onTap: () => _showRestoreConfirmationDialog(),
                                child: Text(
                                  "Restore",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => WebViewScreen(
                                        url: Common.privacy_policy,
                                        title:
                                            'Privacy Policy', // pass your dynamic link here
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  "Privacy",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
          
                          SizedBox(height: 10),
                          // Start Free Trial Button
                          Container(
                            width: 300,
                            height: 50,
                            margin: EdgeInsets.symmetric(horizontal: 16),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                elevation: 2,
                              ),
                              onPressed: (_isLoading || _isPriceLoading)
                                  ? null
                                  : _handlePurchase,
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Continue',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
          
                          SizedBox(height: 12),
          
                          // Pricing Text
                          _isPriceLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "Loading price...",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  _priceText,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
          
                          SizedBox(height: 8),
                        ],
                      ),
                    ),
                    // Terms and Conditions
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                          children: [
                            TextSpan(text: "By continuing, you agree to our "),
                            TextSpan(
                              text: "Terms",
                              style: TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),recognizer: TapGestureRecognizer()..onTap = (){
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WebViewScreen(
                                    url: Common.terms_conditions,
                                    title:
                                    'Terms & Condition', // pass your dynamic link here
                                  ),
                                ),
                              );
                            }
                            ),
                            TextSpan(text: " and "),
                            TextSpan(
                              text: "Privacy",
                              style: TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()..onTap = (){
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => WebViewScreen(
                                      url: Common.privacy_policy,
                                      title:
                                      'Privacy Policy', // pass your dynamic link here
                                    ),
                                  ),
                                );
                              }
                            ),
                            TextSpan(
                              text:
                                  " policies.\nSubscription is billed after the trial ends and auto-renews. You can cancel it anytime before the trial ends to avoid charges.",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(
    IconData icon,
    String title,
    bool freeEnabled,
    bool premiumEnabled,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.red, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          Container(
            width: 70,
            child: Icon(
              freeEnabled ? Icons.check : Icons.remove,
              color: freeEnabled ? Colors.green : Colors.grey,
              size: 20,
            ),
          ),
          Container(
            width: 70,
            child: Icon(
              premiumEnabled ? Icons.check : Icons.remove,
              color: premiumEnabled ? Colors.red : Colors.grey,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
