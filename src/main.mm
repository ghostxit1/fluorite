#import <Foundation/Foundation.h>
#include <dispatch/dispatch.h>
#include "Menu.h"

extern "C" void start_overlay();
extern "C" void install_hooks();

__attribute__((constructor))
static void init_fluorite() {
    NSLog(@"[Fluorite] loaded — 8BP v56.35.0");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        install_hooks();
        start_overlay();
    });
}
