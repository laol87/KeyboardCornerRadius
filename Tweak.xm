#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreFoundation/CoreFoundation.h>

static NSString *const kDomain = @"com.custom.keyboardcornerradius";
static CFStringRef const kReloadNotification = CFSTR("com.custom.keyboardcornerradius/ReloadPrefs");

static BOOL kEnabled = YES;
static CGFloat kCornerRadius = 22.0;
static BOOL kContinuousCurve = YES;
static BOOL kRoundBottom = NO;

static void LoadPreferences(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);

    CFPropertyListRef enabledVal = CFPreferencesCopyAppValue(CFSTR("enabled"), (__bridge CFStringRef)kDomain);
    kEnabled = enabledVal ? [(__bridge NSNumber *)enabledVal boolValue] : YES;
    if (enabledVal) CFRelease(enabledVal);

    CFPropertyListRef radiusVal = CFPreferencesCopyAppValue(CFSTR("cornerRadius"), (__bridge CFStringRef)kDomain);
    kCornerRadius = radiusVal ? [(__bridge NSNumber *)radiusVal doubleValue] : 22.0;
    if (radiusVal) CFRelease(radiusVal);

    CFPropertyListRef curveVal = CFPreferencesCopyAppValue(CFSTR("continuousCurve"), (__bridge CFStringRef)kDomain);
    kContinuousCurve = curveVal ? [(__bridge NSNumber *)curveVal boolValue] : YES;
    if (curveVal) CFRelease(curveVal);

    CFPropertyListRef bottomVal = CFPreferencesCopyAppValue(CFSTR("roundBottom"), (__bridge CFStringRef)kDomain);
    kRoundBottom = bottomVal ? [(__bridge NSNumber *)bottomVal boolValue] : NO;
    if (bottomVal) CFRelease(bottomVal);
}

static void ApplyCornerRadiusToView(UIView *view) {
    if (!view) return;
    if (!kEnabled || kCornerRadius <= 0.0) {
        view.layer.cornerRadius = 0.0;
        view.clipsToBounds = NO;
        return;
    }

    CGRect bounds = view.bounds;
    if (bounds.size.height < 80.0 || bounds.size.width < 200.0) {
        return;
    }

    CACornerMask mask = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    if (kRoundBottom) {
        mask |= kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner;
    }

    view.layer.cornerRadius = kCornerRadius;
    view.layer.maskedCorners = mask;
    if (@available(iOS 13.0, *)) {
        view.layer.cornerCurve = kContinuousCurve ? kCACornerCurveContinuous : kCACornerCurveCircular;
    }
    view.clipsToBounds = YES;
    view.layer.masksToBounds = YES;
}

@interface UIKBInputBackdropView : UIView
@end

@interface UIKBBackdropView : UIView
@end

@interface UIInputSetHostView : UIView
@end

%hook UIKBInputBackdropView

- (void)layoutSubviews {
    %orig;
    ApplyCornerRadiusToView(self);
}

- (void)didMoveToWindow {
    %orig;
    ApplyCornerRadiusToView(self);
}

%end

%hook UIKBBackdropView

- (void)layoutSubviews {
    %orig;
    ApplyCornerRadiusToView(self);
}

- (void)didMoveToWindow {
    %orig;
    ApplyCornerRadiusToView(self);
}

%end

%hook UIInputSetHostView

- (void)layoutSubviews {
    %orig;
    ApplyCornerRadiusToView(self);
}

- (void)didMoveToWindow {
    %orig;
    ApplyCornerRadiusToView(self);
}

%end

static void PreferencesChangedCallback(CFNotificationCenterRef center,
                                       void *observer,
                                       CFStringRef name,
                                       const void *object,
                                       CFDictionaryRef userInfo) {
    LoadPreferences();
}

%ctor {
    LoadPreferences();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        PreferencesChangedCallback,
        kReloadNotification,
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
}
