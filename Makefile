TARGET := iphone:clang:latest:18.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SIMsweep

SIMsweep_FILES = Tweak.m
SIMsweep_CFLAGS = -fobjc-arc -Wall
SIMsweep_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += Prefs

include $(THEOS_MAKE_PATH)/aggregate.mk
