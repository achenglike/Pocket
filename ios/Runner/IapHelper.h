//
//  IapHelper.h
//  Runner
//
//  Created by jin on 2024/3/20.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol IapHelperDelegate <NSObject>

// 0 是原始购买  1 恢复
- (void)purchaseSuccessWithReceipt:(NSString *)receipt date:(NSTimeInterval) date productId:(NSString *)pid type:(NSInteger)type;

- (void)purchaseFailWithError:(NSString *)msg;

@end

@interface IapHelper : NSObject

@property (nonatomic, weak) id<IapHelperDelegate>delegate;

+ (instancetype)instance;

- (BOOL)canMakePurchases;

- (void)startIapMonitoring;

- (void)stopIapMonitoring;

- (void)buyWithProductID:(NSString *)productId identifier:(NSString *)identifier;

- (void)buyWithProductID:(NSString *)productId identifier:(NSString *)identifier count:(NSInteger)count;

- (void)restoreProductWithIdentifier:(NSString * _Nullable)identifier;


@end

NS_ASSUME_NONNULL_END
