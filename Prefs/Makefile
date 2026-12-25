TARGET := iphone:clang:latest:18.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = SIMSweepPrefs

SIMSweepPrefs_FILES = SIMSweepRootListController.m
SIMSweepPrefs_CFLAGS = -fobjc-arc -Wall
SIMSweepPrefs_LDFLAGS = -F. -framework Preferences
SIMSweepPrefs_FRAMEWORKS = UIKit
SIMSweepPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk
