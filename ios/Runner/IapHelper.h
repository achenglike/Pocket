//
//  IapHelper.h
//  Runner
//
//  Created by jin on 2024/3/20.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol IapHelperDelegate <NSObject>

- (void)purchaseSuccess:(NSString *) data;
- (void)restoreSuceess:(NSString *) data;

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
