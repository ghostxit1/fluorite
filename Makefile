ARCHS = arm64
TARGET = iphone:clang:latest:15.0
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Fluorite

Fluorite_FILES = \
    src/main.mm \
    src/Overlay.mm \
    src/Menu.mm \
    src/Hooks.mm \
    src/Scanner.cpp \
    include/imgui/imgui.cpp \
    include/imgui/imgui_draw.cpp \
    include/imgui/imgui_tables.cpp \
    include/imgui/imgui_widgets.cpp \
    include/imgui/imgui_impl_metal.mm

Fluorite_CFLAGS = -fobjc-arc -std=c++20 -Iinclude -Iinclude/imgui -Iinclude/imgui_backends -Isrc
Fluorite_LDFLAGS = -framework UIKit -framework Metal -framework QuartzCore -framework Foundation
Fluorite_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 pool"
