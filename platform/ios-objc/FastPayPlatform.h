#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@interface FastPayPlatform : NSObject
+ (NSString *)moduleStatus;
+ (BOOL)paymentExecutionEnabled;
@end
NS_ASSUME_NONNULL_END
