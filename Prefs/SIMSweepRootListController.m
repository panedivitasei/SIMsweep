#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import "../SIMStore.h"

extern NSString *const PSCellClassKey;
extern NSString *const PSTableCellSubtitleTextKey;

@interface PSSpecifier : NSObject
+ (instancetype)groupSpecifierWithName:(NSString *)name;
+ (instancetype)preferenceSpecifierNamed:(NSString *)name target:(id)target set:(SEL)set get:(SEL)get detail:(Class)detail cell:(long long)cell edit:(Class)edit;
- (id)propertyForKey:(NSString *)key;
- (void)setProperty:(id)property forKey:(NSString *)key;
@end

@interface PSListController : UIViewController {
    NSArray *_specifiers;
}
- (NSArray *)specifiers;
- (void)reloadSpecifiers;
@end

@interface PSUICoreTelephonyCallCache : NSObject
+ (instancetype)sharedInstance;
- (NSString *)localizedPhoneNumber:(NSString *)number context:(id)context;
@end

@interface SIMSweepRootListController : PSListController
@end

static NSString *const kPlanKey = @"SIMSweepPlan";
// Mirrors PSSwitchCell from the PSCellType enum.
static const long long kSwitchCell = 6;

@implementation SIMSweepRootListController

// Formats the MSISDN via the private telephony cache.
- (NSString *)numberForPlan:(id)plan {
    NSString *number = [plan respondsToSelector:@selector(phoneNumber)] ? [plan phoneNumber] : nil;
    if (![number isKindOfClass:[NSString class]] || !number.length)
        return nil;

    Class formatter = NSClassFromString(@"PSUICoreTelephonyCallCache");
    if ([formatter respondsToSelector:@selector(sharedInstance)]) {
        id cache = [formatter sharedInstance];
        if ([cache respondsToSelector:@selector(localizedPhoneNumber:context:)]) {
            NSString *formatted = [cache localizedPhoneNumber:number context:nil];
            if ([formatted isKindOfClass:[NSString class]] && formatted.length)
                return formatted;
        }
    }
    return number;
}

- (NSString *)nameForPlan:(id)plan {
    id label = [plan respondsToSelector:@selector(userLabel)] ? [plan userLabel] : nil;
    NSString *name = [label respondsToSelector:@selector(label)] ? [label label] : nil;
    if ([name isKindOfClass:[NSString class]] && name.length)
        return name;
    NSBundle *bundle = [NSBundle bundleForClass:NSClassFromString(@"PSUICellularPlanManagerCache")];
    return [bundle localizedStringForKey:@"CELLULAR_PLAN_STATUS_SIM_CARD" value:nil table:@"Cellular"];
}

// Concatenates installed plans with dangling entries.
- (NSArray *)plans {
    dlopen(kFramework, RTLD_LAZY);
    Class cacheClass = NSClassFromString(@"PSUICellularPlanManagerCache");
    if (![cacheClass respondsToSelector:@selector(sharedInstance)])
        return @[];

    id cache = [cacheClass sharedInstance];
    NSMutableArray *plans = [NSMutableArray array];
    if ([cache respondsToSelector:@selector(planItems)])
        [plans addObjectsFromArray:[cache planItems] ?: @[]];
    if ([cache respondsToSelector:@selector(danglingPlanItems)])
        [plans addObjectsFromArray:[cache danglingPlanItems] ?: @[]];
    return plans;
}

- (NSArray *)specifiers {
    if (_specifiers)
        return _specifiers;

    NSMutableArray *rows = [NSMutableArray arrayWithObject:[PSSpecifier groupSpecifierWithName:@"Hide"]];
    NSMutableSet *seen = [NSMutableSet set];
    @try {
        for (id plan in [self plans]) {
            NSString *key = SSKeyForPlan(plan);
            // Deduplicates plans by hashed ICCID.
            if (!key || [seen containsObject:key])
                continue;
            [seen addObject:key];

            PSSpecifier *row = [PSSpecifier preferenceSpecifierNamed:[self nameForPlan:plan]
                                                              target:self
                                                                 set:@selector(setHidden:forRow:)
                                                                 get:@selector(hiddenForRow:)
                                                              detail:nil
                                                                cell:kSwitchCell
                                                                edit:nil];
            [row setProperty:key forKey:kPlanKey];

            NSString *number = [self numberForPlan:plan];
            Class cell = NSClassFromString(@"PSSubtitleSwitchTableCell");
            if (number && cell) {
                [row setProperty:cell forKey:PSCellClassKey];
                [row setProperty:number forKey:PSTableCellSubtitleTextKey];
            }
            [rows addObject:row];
        }
    } @catch (NSException *exception) {
    }
    _specifiers = rows;
    return _specifiers;
}

// Invalidates cached specifiers on each presentation.
- (void)viewWillAppear:(BOOL)animated {
    [self reloadSpecifiers];
    [super viewWillAppear:animated];
}

- (id)hiddenForRow:(PSSpecifier *)row {
    return @(SSIsHidden([row propertyForKey:kPlanKey]));
}

- (void)setHidden:(id)value forRow:(PSSpecifier *)row {
    SSSetHidden([row propertyForKey:kPlanKey], [value boolValue]);
}

@end
