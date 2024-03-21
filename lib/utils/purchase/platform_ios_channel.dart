import 'package:flutter/services.dart';

class IOSPurchaseHelper {
  static const BasicMessageChannel<String> purchaseSuccessChannel =
      BasicMessageChannel('com.imooc/purchase_success', StringCodec());

  static const BasicMessageChannel<String> restoreSuccessChannel =
      BasicMessageChannel('com.imooc/restore_success', StringCodec());
  static const MethodChannel _channel =
      MethodChannel("com.imooc/in_app_purchase");

  static Future<void> startPurchase(String productId) async {
    try {
      print("called startPurchase");
      await _channel.invokeMethod('startPurchase', {'productId': productId});
    } on PlatformException catch (e) {
      print("Failed to invoke method: '${e.message}'.");
    }
  }

  static Future<void> restorePurchases() async {
    try {
      await _channel.invokeMethod('restorePurchases');
    } on PlatformException catch (e) {
      print("Failed to invoke method: '${e.message}'.");
    }
  }
}
