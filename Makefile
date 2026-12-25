TARGET := iphone:clang:latest:18.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SIMSweep

SIMSweep_FILES = Tweak.m
SIMSweep_CFLAGS = -fobjc-arc -Wall
SIMSweep_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += Prefs

include $(THEOS_MAKE_PATH)/aggregate.mk
