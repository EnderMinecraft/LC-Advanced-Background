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
