TARGET := iphone:clang:latest:18.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = SIMsweepPrefs

SIMsweepPrefs_FILES = SIMsweepRootListController.m
SIMsweepPrefs_CFLAGS = -fobjc-arc -Wall
SIMsweepPrefs_LDFLAGS = -F. -framework Preferences
SIMsweepPrefs_FRAMEWORKS = UIKit
SIMsweepPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk
