import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        GeneratedPluginRegistrant.register(with: self)


        guard let controller = window?.rootViewController as? FlutterViewController else {
            fatalError("rootViewController is not type FlutterViewController")
        }


        // 开启内购监听
        IapHelper.instance().startIapMonitoring()
        IapHelper.instance().delegate = self;

        let method = FlutterMethodChannel(name: "com.imooc/in_app_purchase", binaryMessenger: controller.binaryMessenger)

        method.setMethodCallHandler { [weak self] (call, result) in

            switch call.method {
            case "startPurchase":
                guard let args = call.arguments as? [String: Any], let productId = args["productId"] as? String else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments received", details: nil))
                    return
                }

                // 调用你的内购方法，并传递 productId
                self?.startInAppPurchase(withProductId: productId)

                // 你可以在完成购买流程后使用 result 回调Flutter
                // 例如：result("购买成功")

                result(nil)

            case "restorePurchases":
                self?.restoreInAppPurchase()
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func startInAppPurchase(withProductId productId: String) {
      // 根据 productId 实现你的购买逻辑
      print("Starting in-app purchase for product id: \(productId)")
      // 例如，你可以在这里调用 StoreKit 来处理内购
        IapHelper.instance().buy(withProductID: productId, identifier: "")
    }

    private func restoreInAppPurchase() {
        print("开始恢复购买～");
        IapHelper.instance().restoreProduct(withIdentifier: nil)
    }

}

extension AppDelegate: IapHelperDelegate {
    func purchaseSuccess(withReceipt receipt: String, date: TimeInterval, productId pid: String, type: Int) {
        
        guard let controller = window?.rootViewController as? FlutterViewController else {
            fatalError("rootViewController is not type FlutterViewController")
        }
        
        let paramaters:[String : Any] = ["receipt":receipt, "date": date, "pid": pid, "type": type] // type 0 购买 1 恢复
        
        let messageChannel = FlutterBasicMessageChannel(name: "com.imooc/purchase_success", binaryMessenger: controller.binaryMessenger)
        messageChannel.sendMessage(paramaters)

    }
    
    func purchaseFailWithError(_ msg: String) {
        
        guard let controller = window?.rootViewController as? FlutterViewController else {
            fatalError("rootViewController is not type FlutterViewController")
        }
        
        let messageChannel = FlutterBasicMessageChannel(name: "com.imooc/purchase_fail", binaryMessenger: controller.binaryMessenger)
        messageChannel.sendMessage(msg)
    }
}
