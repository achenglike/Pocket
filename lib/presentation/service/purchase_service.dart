import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/purchase/platform_ios_channel.dart';

class PurchaseService {

  void init() {
    IOSPurchaseHelper.purchaseSuccessChannel.setMessageHandler((String? message) async {
      // 处理购买成功的逻辑
      print('Purchase success message received: $message');
      logger.e(message);
      // 可以更新 UI 或状态等
      return '';
    });

    IOSPurchaseHelper.restoreSuccessChannel.setMessageHandler((String? message) async {
      // 处理恢复购买成功的逻辑
      print('Restore success message received: $message');
      // 可以更新 UI 或状态等
      return '';
    });
  }
}
