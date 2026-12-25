#import <dlfcn.h>
#import <objc/runtime.h>
#import <substrate.h>
#import "SIMStore.h"

@interface PSSpecifier : NSObject
- (id)propertyForKey:(NSString *)key;
@end

static Class sCacheClass;
static NSString *sReferenceKey;
static NSArray *(*origSpecifiers)(id, SEL);

// Resolves the specifier's plan reference against the manager cache.
static BOOL shouldHide(PSSpecifier *row, PSUICellularPlanManagerCache *cache) {
    if (![row respondsToSelector:@selector(propertyForKey:)])
        return NO;
    id reference = [row propertyForKey:sReferenceKey];
    if (!reference)
        return NO;

    // Returns any mapped plan type despite the selector name.
    id plan = [cache danglingPlanFromReference:reference];
    return SSIsHidden(SSKeyForPlan(plan));
}

// Filters the specifier array returned by the original IMP.
static NSArray *newSpecifiers(id self, SEL _cmd) {
    NSArray *rows = origSpecifiers(self, _cmd);
    if (![rows isKindOfClass:[NSArray class]])
        return rows;

    @try {
        PSUICellularPlanManagerCache *cache = [sCacheClass sharedInstance];
        NSMutableArray *kept = [NSMutableArray arrayWithCapacity:rows.count];
        for (PSSpecifier *row in rows) {
            if (!shouldHide(row, cache))
                [kept addObject:row];
        }
        return kept.count == rows.count ? rows : kept;
    } @catch (NSException *exception) {
        return rows;
    }
}

__attribute__((constructor)) static void init(void) {
    @autoreleasepool {
        // Forces registration of lazily loaded ObjC classes.
        dlopen(kFramework, RTLD_LAZY);

        Class listClass = objc_getClass("PSUICellularPlanListGroup");
        sCacheClass = objc_getClass("PSUICellularPlanManagerCache");
        NSString *const __unsafe_unretained *key =
            (NSString *const __unsafe_unretained *)dlsym(RTLD_DEFAULT, "PSCellularPlanReferenceKey");

        // Aborts hook installation on unresolved symbols.
        if (!listClass || !sCacheClass || !key || !*key)
            return;
        if (!class_getInstanceMethod(listClass, @selector(specifiers)) ||
            !class_getClassMethod(sCacheClass, @selector(sharedInstance)) ||
            !class_getInstanceMethod(sCacheClass, @selector(danglingPlanFromReference:)))
            return;

        sReferenceKey = *key;
        MSHookMessageEx(listClass, @selector(specifiers), (IMP)newSpecifiers, (IMP *)&origSpecifiers);
    }
}
