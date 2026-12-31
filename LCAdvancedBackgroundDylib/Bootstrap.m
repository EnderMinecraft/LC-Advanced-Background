// Entry point for the LCEdgeDock dylib.
//
// LiveContainer loads global tweaks into every guest app, and — with
// the developer-mode "inject into LiveContainer itself"
// (LCLoadTweaksToSelf) toggle on — into the LiveContainer host
// process. Only the host instance does anything (auto-collapse the
// official multitask dock); guest instances return immediately.
// Keep this constructor trivial: no file IO, nothing that can crash
// a guest app at load time.

#import <Foundation/Foundation.h>
#include <dlfcn.h>

extern void LCEdgeDockStart(void);

__attribute__((constructor))
static void LCEdgeDockConstructor(void) {
    LCEdgeDockStart();
}

// Path of this dylib as loaded, so Swift can tell the UIAddOns
// copy (host) from the mirrored Tweaks/global copy (guests).
const char *LCEdgeDockSelfPath(void) {
    Dl_info info;
    if (dladdr((void *)LCEdgeDockConstructor, &info)) {
        return info.dli_fname;
    }
    return NULL;
}
<<<<<<< HEAD

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

extern UIViewController *LCABMakeSettingsViewController(void);

typedef UIViewController * (^LCABSettingsBuilder)(void);

void LCABRegisterSettingsPage(void) {
    Class helper = objc_getClass("LCUITweakHelper");
    SEL sel = sel_registerName("registerSettingsPage:");
    if (!helper || ![helper respondsToSelector:sel]) {
        return;
    }
    LCABSettingsBuilder builder = ^UIViewController *(void) {
        return LCABMakeSettingsViewController();
    };
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
    [helper performSelector:sel withObject:builder];
#pragma clang diagnostic pop
}
=======
>>>>>>> 938fc3b791bca438a60098864b65e3ce7d86fc4b
