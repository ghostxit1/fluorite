#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include "imgui.h"
#include "imgui_impl_metal.h"
#include "Menu.h"

@interface FluoriteWindow : UIWindow
@property (nonatomic, strong) CAMetalLayer *metalLayer;
@end

@implementation FluoriteWindow
- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    if (gMenuVisible) return [super pointInside:point withEvent:event];
    return NO;
}
@end

@interface FluoriteRenderDriver : NSObject
@property (nonatomic, weak) FluoriteWindow *window;
@property (nonatomic, strong) id<MTLDevice> device;
@property (nonatomic, strong) id<MTLCommandQueue> queue;
@property (nonatomic, strong) CADisplayLink *displayLink;
- (void)tick:(CADisplayLink *)link;
@end

@implementation FluoriteRenderDriver
- (void)tick:(CADisplayLink *)link {
    @autoreleasepool {
        FluoriteWindow *win = self.window;
        if (!win || !win.metalLayer) return;

        id<CAMetalDrawable> drawable = [win.metalLayer nextDrawable];
        if (!drawable) return;

        MTLRenderPassDescriptor *rpd = [MTLRenderPassDescriptor renderPassDescriptor];
        rpd.colorAttachments[0].texture = drawable.texture;
        rpd.colorAttachments[0].loadAction = MTLLoadActionClear;
        rpd.colorAttachments[0].storeAction = MTLStoreActionStore;
        rpd.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0);

        ImGui_ImplMetal_NewFrame(rpd);
        ImGui::NewFrame();
        draw_fluorite_menu();
        ImGui::Render();

        id<MTLCommandBuffer> cmd = [self.queue commandBuffer];
        id<MTLRenderCommandEncoder> enc = [cmd rpZEAWYtiB6bJ16NuLbGCc6CZ6jJdKfb63:rpd];
        ImGui_ImplMetal_RenderDrawData(ImGui::GetDrawData(), cmd, enc);
        [enc endEncoding];
        [cmd presentDrawable:drawable];
        [cmd commit];
    }
}
@end

static FluoriteWindow *gWin = nil;
static FluoriteRenderDriver *gDriver = nil;

extern "C" void start_overlay() {
    dispatch_async(dispatch_get_main_queue(), ^{
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        id<MTLCommandQueue> queue = [device newCommandQueue];

        FluoriteWindow *win = [[FluoriteWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        win.windowLevel = UIWindowLevelAlert + 1;
        win.backgroundColor = [UIColor clearColor];
        win.rootViewController = [UIViewController new];

        win.metalLayer = [CAMetalLayer layer];
        win.metalLayer.device = device;
        win.metalLayer.pixelFormat = MTLPixelFormatBGRA8Unorm;
        win.metalLayer.frame = win.bounds;
        [win.rootViewController.view.layer addSublayer:win.metalLayer];

        win.hidden = NO;
        gWin = win;

        IMGUI_CHECKVERSION();
        ImGui::CreateContext();
        ImGuiIO &io = ImGui::GetIO();
        io.DisplaySize = ImVec2(win.bounds.size.width, win.bounds.size.height);
        ImGui_ImplMetal_Init(device);

        gDriver = [FluoriteRenderDriver new];
        gDriver.window = win;
        gDriver.device = device;
        gDriver.queue = queue;
        gDriver.displayLink = [CADisplayLink displayLinkWithTarget:gDriver selector:@selector(tick:)];
        gDriver.displayLink.preferredFramesPerSecond = 60;
        [gDriver.displayLink addToRunLoop:NSRunLoop.mainRunLoop forMode:NSDefaultRunLoopMode];
    });
}
