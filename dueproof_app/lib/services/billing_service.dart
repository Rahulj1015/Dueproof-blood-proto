import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

class BillingService {
  BillingService._();
  static final BillingService instance = BillingService._();

  static const proProductId = 'dueproof_business_pro_monthly';
  final InAppPurchase _purchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  bool isPro = false;

  Future<void> initialize(void Function(bool) onProChanged) async {
    if (!await _purchase.isAvailable()) return;
    _subscription = _purchase.purchaseStream.listen((purchases) async {
      for (final purchase in purchases) {
        if (purchase.status == PurchaseStatus.purchased ||
            purchase.status == PurchaseStatus.restored) {
          isPro = true;
          onProChanged(true);
          if (purchase.pendingCompletePurchase) {
            await _purchase.completePurchase(purchase);
          }
        } else if (purchase.status == PurchaseStatus.error) {
          isPro = false;
          onProChanged(false);
        }
      }
    });
    await _purchase.restorePurchases();
  }

  Future<ProductDetails?> loadProProduct() async {
    if (!await _purchase.isAvailable()) return null;
    final response = await _purchase.queryProductDetails({proProductId});
    return response.productDetails.isEmpty
        ? null
        : response.productDetails.first;
  }

  Future<void> buy(ProductDetails product) async {
    await _purchase.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
  }

  void dispose() {
    _subscription?.cancel();
  }
}
