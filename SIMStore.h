#import <CommonCrypto/CommonDigest.h>
#import <Foundation/Foundation.h>

#define kDomain CFSTR("com.panedivitasei.simsweep")
#define kFramework "/System/Library/PrivateFrameworks/SettingsCellularUI.framework/SettingsCellularUI"

@interface CTUserLabel : NSObject
@property (nonatomic, readonly) NSString *label;
@end

@interface NSObject (SIMsweepPlan)
@property (nonatomic, readonly) NSString *iccid;
@property (nonatomic, readonly) NSString *phoneNumber;
@property (nonatomic, readonly) CTUserLabel *userLabel;
@end

@interface PSUICellularPlanManagerCache : NSObject
+ (instancetype)sharedInstance;
- (NSArray *)planItems;
- (NSArray *)danglingPlanItems;
- (id)danglingPlanFromReference:(id)reference;
@end

// Persists a per-install salt for ICCID hashing.
static inline NSString *SSSalt(void) {
    id salt = CFBridgingRelease(CFPreferencesCopyAppValue(CFSTR("salt"), kDomain));
    if ([salt isKindOfClass:[NSString class]])
        return salt;
    salt = [NSUUID UUID].UUIDString;
    CFPreferencesSetAppValue(CFSTR("salt"), (__bridge CFStringRef)salt, kDomain);
    CFPreferencesAppSynchronize(kDomain);
    return salt;
}

// Derives a Base64 SHA-256 key from the salted ICCID.
static inline NSString *SSKeyForPlan(id plan) {
    if (![plan respondsToSelector:@selector(iccid)])
        return nil;
    NSString *iccid = [plan iccid];
    if (![iccid isKindOfClass:[NSString class]] || !iccid.length)
        return nil;

    NSData *data = [[SSSalt() stringByAppendingString:iccid] dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char digest[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, digest);
    return [[NSData dataWithBytes:digest length:sizeof(digest)] base64EncodedStringWithOptions:0];
}

static inline NSDictionary *SSChoices(void) {
    id choices = CFBridgingRelease(CFPreferencesCopyAppValue(CFSTR("hidden"), kDomain));
    return [choices isKindOfClass:[NSDictionary class]] ? choices : @{};
}

// Defaults to visible in the absence of a stored override.
static inline BOOL SSIsHidden(NSString *key) {
    id choice = key ? SSChoices()[key] : nil;
    return [choice isKindOfClass:[NSNumber class]] ? [choice boolValue] : NO;
}

// Writes the override map through cfprefsd.
static inline void SSSetHidden(NSString *key, BOOL hidden) {
    NSMutableDictionary *choices = [SSChoices() mutableCopy];
    choices[key] = @(hidden);
    CFPreferencesSetAppValue(CFSTR("hidden"), (__bridge CFDictionaryRef)choices, kDomain);
    CFPreferencesAppSynchronize(kDomain);
}
