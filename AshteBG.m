#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include "bg.h"

static void (*orig)(id, SEL, BOOL);
static const NSInteger kTag = 0x41534854;

static void hooked(UIViewController *self, SEL cmd, BOOL animated) {
    orig(self, cmd, animated);
    UIView *root = self.view;
    if ([root viewWithTag:kTag]) return;
    UIImage *img = [UIImage imageWithData:[NSData dataWithBytes:bg_jpg length:bg_jpg_len]];
    if (!img) return;

    UIViewAutoresizing fill = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    UIImageView *iv = [[UIImageView alloc] initWithFrame:root.bounds];
    iv.tag = kTag;
    iv.image = img;
    iv.contentMode = UIViewContentModeScaleAspectFill;
    iv.clipsToBounds = YES;
    iv.autoresizingMask = fill;

    UIView *shade = [[UIView alloc] initWithFrame:iv.bounds];
    shade.backgroundColor = [UIColor colorWithWhite:0 alpha:0.25];
    shade.autoresizingMask = fill;
    [iv addSubview:shade];

    UIView *video = nil;
    for (UIView *v in root.subviews)
        if ([NSStringFromClass(v.class) containsString:@"MenuVideoView"]) video = v;
    if (video) [root insertSubview:iv aboveSubview:video];
    else [root insertSubview:iv atIndex:0];
}

__attribute__((constructor)) static void install(void) {
    Class c = objc_getClass("_TtC7MafiaII18LauncherController");
    Method m = c ? class_getInstanceMethod(c, @selector(viewDidAppear:)) : NULL;
    if (!m) return;
    orig = (void (*)(id, SEL, BOOL))method_setImplementation(m, (IMP)hooked);
}
