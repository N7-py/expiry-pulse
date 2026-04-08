import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseService {
  static const String _entitlementId = 'pro';
  static const String _monthlyProductId = 'expiry_pulse_pro_monthly';

  // Replace with your actual RevenueCat API key from https://app.revenuecat.com
  static const String _revenueCatApiKey = 'appl_YOUR_REVENUECAT_API_KEY_HERE';

  bool _isPro = false;
  bool get isPro => _isPro;

  Future<void> init() async {
    await Purchases.setLogLevel(LogLevel.debug);
    final config = PurchasesConfiguration(_revenueCatApiKey);
    await Purchases.configure(config);
    await _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    try {
      final info = await Purchases.getCustomerInfo();
      _isPro = info.entitlements.active.containsKey(_entitlementId);
    } catch (_) {
      _isPro = false;
    }
  }

  Future<bool> purchasePro() async {
    try {
      final offerings = await Purchases.getOfferings();
      final package = offerings.current?.availablePackages.firstWhere(
        (p) => p.storeProduct.identifier == _monthlyProductId,
        orElse: () => offerings.current!.availablePackages.first,
      );

      if (package == null) return false;

      final info = await Purchases.purchasePackage(package);
      _isPro = info.entitlements.active.containsKey(_entitlementId);
      return _isPro;
    } catch (_) {
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    try {
      final info = await Purchases.restorePurchases();
      _isPro = info.entitlements.active.containsKey(_entitlementId);
      return _isPro;
    } catch (_) {
      return false;
    }
  }
}
