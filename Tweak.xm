#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>

static const void *kGlassContainerKey = &kGlassContainerKey;

static UIVisualEffect *BiliGlassEffect(void) {
    // Resolve at runtime so the tweak can also load on iOS 15–25.
    Class glassClass = NSClassFromString(@"UIGlassEffect");
    SEL initWithStyle = NSSelectorFromString(@"initWithStyle:");
    if (@available(iOS 26.0, *)) {
        if (glassClass && [glassClass instancesRespondToSelector:initWithStyle]) {
            id effect = ((id (*)(id, SEL, NSInteger))objc_msgSend)([glassClass alloc], initWithStyle, 0);
            if ([effect isKindOfClass:[UIVisualEffect class]]) return effect;
        }
    }
    return [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
}

static BOOL BiliIsBackgroundSubview(UIView *view) {
    NSString *name = NSStringFromClass(view.class);
    // These are decoration views, not tab items, badges, or the publish control.
    return [name containsString:@"TabBarBackgroundView"] ||
           [name containsString:@"TabbarBackgroundView"];
}

static void BiliInstallGlass(UIView *tabBar) {
    if (CGRectIsEmpty(tabBar.bounds)) return;

    UIView *container = objc_getAssociatedObject(tabBar, kGlassContainerKey);
    if (!container) {
        container = [[UIView alloc] initWithFrame:CGRectZero];
        container.userInteractionEnabled = NO;
        container.accessibilityElementsHidden = YES;
        container.backgroundColor = UIColor.clearColor;

        UIVisualEffectView *material = [[UIVisualEffectView alloc] initWithEffect:BiliGlassEffect()];
        material.frame = container.bounds;
        material.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        material.layer.cornerRadius = 28.0;
        material.layer.masksToBounds = YES;
        material.layer.borderWidth = 0.5;
        material.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.38].CGColor;
        [container addSubview:material];

        objc_setAssociatedObject(tabBar, kGlassContainerKey, container, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [tabBar insertSubview:container atIndex:0];
    }

    // Keep the app's original hit targets, icons, and badge layout untouched.
    CGRect b = tabBar.bounds;
    CGFloat bottom = tabBar.safeAreaInsets.bottom;
    CGFloat height = MAX(48.0, CGRectGetHeight(b) - bottom - 4.0);
    container.frame = CGRectMake(8.0, 2.0, MAX(0.0, CGRectGetWidth(b) - 16.0), height);
    container.layer.cornerRadius = MIN(28.0, height / 2.0);
    container.layer.shadowColor = UIColor.blackColor.CGColor;
    container.layer.shadowOpacity = 0.12;
    container.layer.shadowRadius = 14.0;
    container.layer.shadowOffset = CGSizeMake(0.0, 4.0);
    container.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:container.bounds
                                                       cornerRadius:container.layer.cornerRadius].CGPath;

    tabBar.backgroundColor = UIColor.clearColor;
    for (UIView *child in tabBar.subviews) {
        if (child != container && BiliIsBackgroundSubview(child)) child.hidden = YES;
    }
    [tabBar sendSubviewToBack:container];
}

%hook BBPhoneTabBar

- (void)layoutSubviews {
    %orig;
    BiliInstallGlass((UIView *)self);
}

%end
