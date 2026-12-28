#import <Foundation/Foundation.h>
#include <substrate.h>
#include "Offsets.h"
#include "Menu.h"

extern "C" uint64_t find_libloader_base();
extern "C" uint64_t pattern_scan(uint64_t, size_t, const char *, const char *);

static uint64_t gLibBase = 0;
static void *gOrigPhysics = nullptr;
static void *gOrigCushion = nullptr;
static void *gOrigSync    = nullptr;
static void *gOrigRender  = nullptr;

static void hk_PhysicsTrajectory(void *a1, void *a2) {
    ((void(*)(void*,void*))gOrigPhysics)(a1, a2);
}

static void hk_CushionCalc(void *a1, float *a2) {
    ((void(*)(void*,float*))gOrigCushion)(a1, a2);
}

static void hk_BallSync(void *a1, void *a2) {
    ((void(*)(void*,void*))gOrigSync)(a1, a2);
}

static void hk_MenuRender(void *cmdBuffer, void *renderPass) {
    ((void(*)(void*,void*))gOrigRender)(cmdBuffer, renderPass);
}

extern "C" void install_hooks() {
    gLibBase = find_libloader_base();
    if (!gLibBase) {
        NSLog(@"[Fluorite] libloader not found");
        return;
    }

    MSHookFunction((void *)(gLibBase + kOffPhysicsTrajectory), (void *)hk_PhysicsTrajectory, (void **)&gOrigPhysics);
    MSHookFunction((void *)(gLibBase + kOffCushionCalc),     (void *)hk_CushionCalc,     (void **)&gOrigCushion);
    MSHookFunction((void *)(gLibBase + kOffBallSync),        (void *)hk_BallSync,        (void **)&gOrigSync);
    MSHookFunction((void *)(gLibBase + kOffMenuRender),      (void *)hk_MenuRender,      (void **)&gOrigRender);
}
