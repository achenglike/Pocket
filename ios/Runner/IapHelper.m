//
//  IapHelper.m
//  Runner
//
//  Created by jin on 2024/3/20.
//

#import "IapHelper.h"
#import <StoreKit/StoreKit.h>

@interface IapHelper ()<SKPaymentTransactionObserver, SKProductsRequestDelegate>
@property (nonatomic, strong) NSString       *identifier;
@property (nonatomic, assign) NSInteger      count;
@end

@implementation IapHelper

+ (instancetype)instance {
    static IapHelper *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [IapHelper new];
    });
    return instance;
}


- (void)startIapMonitoring {
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
}

- (void)stopIapMonitoring {
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
}

- (BOOL)canMakePurchases {
    if ([SKPaymentQueue canMakePayments] && ![self isJailbroken]) return YES;
    return NO;
}


- (void)buyWithProductID:(NSString *)productId identifier:(NSString *)identifier {
    [self buyWithProductID:productId identifier:identifier count:1];
}

- (void)buyWithProductID:(NSString *)productId identifier:(NSString *)identifier count:(NSInteger)count {
    _count      = count;
    _identifier = identifier;
    [self startRequestProductInfo:productId];
}

- (void)restoreProductWithIdentifier:(NSString *)identifier {
    if (identifier) {
        [[SKPaymentQueue defaultQueue] restoreCompletedTransactionsWithApplicationUsername:identifier];
    } else {
        [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
    }
    
}

#pragma mark - Request App Store
- (void)startRequestProductInfo:(NSString * _Nullable)prodectId {
    NSSet * set = [NSSet setWithArray:@[prodectId]];
    SKProductsRequest *request = [[SKProductsRequest alloc] initWithProductIdentifiers:set];
    request.delegate = self;
    [request start];
}

#pragma mark - SKProductsRequestDelegate
- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response {
    
    /// 检查商品信息
    NSArray *myproduct = response.products;
    if (myproduct == nil ||  myproduct.count == 0) {
        /// 没有商品信息
        ///  不能交易，需要告知客户端不能购买
        if (self.delegate) {
            [self.delegate purchaseFailWithError:@"获取商品信息失败，请稍候重试"];
        }
        return;
    } else {
        /// 开始内购流程
        SKMutablePayment *payment   = [SKMutablePayment paymentWithProduct:myproduct[0]];
        payment.quantity            = _count;
        payment.applicationUsername = _identifier;
        [[SKPaymentQueue defaultQueue] addPayment:payment];
    }
}

- (void)requestDidFinish:(SKRequest *)request {
    
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error {
    
    if (self.delegate) {
        [self.delegate purchaseFailWithError:error.localizedDescription?:@"获取商品信息失败，请稍后重试"];
    }

}


#pragma mark - SKPaymentTransactionObserver
- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions {
    for (SKPaymentTransaction *transaction in transactions)
    {
        switch (transaction.transactionState)
        {
            case SKPaymentTransactionStatePurchased:         //交易完成
            {
                NSLog(@"交易完成了，需要验证一下内购凭证开通业务功能。");
                
                NSString *productId = transaction.payment.productIdentifier;
                NSDate   *date      = transaction.transactionDate;
                NSString *receipt   = [[NSData dataWithContentsOfURL:[[NSBundle mainBundle] appStoreReceiptURL]] base64EncodedStringWithOptions:0];
                
                NSLog(@"交易凭证===%@",receipt);
                // 以上是凭证数据，校验一下
                // 如果没有问题了，那就结束该比交易
                // 至此交易完成
                [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                
                if (self.delegate) {
                    [self.delegate purchaseSuccessWithReceipt:receipt date:date.timeIntervalSince1970 productId:productId type:0];
                }
            }
                
                break;
            case SKPaymentTransactionStateFailed:            //交易失败
            {
                NSLog(@"交易失败");
                
                if (self.delegate) {
                    [self.delegate purchaseFailWithError:@"交易失败，请稍后重试"];
                }
                
                [[SKPaymentQueue defaultQueue] finishTransaction:transaction];

            }
                break;
            case SKPaymentTransactionStateRestored:          //恢复购买
            {
                NSLog(@"回复购买");
                
                NSString *productId = transaction.payment.productIdentifier;
                NSDate   *date      = transaction.transactionDate;
                NSString *receipt   = [[NSData dataWithContentsOfURL:[[NSBundle mainBundle] appStoreReceiptURL]] base64EncodedStringWithOptions:0];
                
                NSLog(@"恢复交易凭证===%@",receipt);
                [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                
                if (self.delegate) {
                    [self.delegate purchaseSuccessWithReceipt:receipt date:date.timeIntervalSince1970 productId:productId type:1];
                }

            }
                break;
            case SKPaymentTransactionStatePurchasing:        //商品添加进列表
            {
                NSLog(@"商品添加到交易列表");
            }
                break;
            default:
                break;
        }
        

    }
}




#pragma mark - Private
- (BOOL)isJailbroken
{
#if !(TARGET_IPHONE_SIMULATOR)
    
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"/Applications/Cydia.app"] ||
        [[NSFileManager defaultManager] fileExistsAtPath:@"/Library/MobileSubstrate/MobileSubstrate.dylib"] ||
        [[NSFileManager defaultManager] fileExistsAtPath:@"/bin/bash"] ||
        [[NSFileManager defaultManager] fileExistsAtPath:@"/usr/sbin/sshd"] ||
        [[NSFileManager defaultManager] fileExistsAtPath:@"/etc/apt"] ||
        [[NSFileManager defaultManager] fileExistsAtPath:@"/private/var/lib/apt/"] ||
        [[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"cydia://package/com.example.package"]])  {
        return YES;
    }
    
    FILE *f = NULL ;
    if ((f = fopen("/bin/bash", "r")) ||
        (f = fopen("/Applications/Cydia.app", "r")) ||
        (f = fopen("/Library/MobileSubstrate/MobileSubstrate.dylib", "r")) ||
        (f = fopen("/usr/sbin/sshd", "r")) ||
        (f = fopen("/etc/apt", "r")))  {
        fclose(f);
        return YES;
    }
    fclose(f);
    
    NSError *error;
    NSString *stringToBeWritten = @"This is a test.";
    [stringToBeWritten writeToFile:@"/private/jailbreak.txt" atomically:YES encoding:NSUTF8StringEncoding error:&error];
    [[NSFileManager defaultManager] removeItemAtPath:@"/private/jailbreak.txt" error:nil];
    if(error == nil)
    {
        return YES;
    }
    
#endif
    return NO;
}


@end
