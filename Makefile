export THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = KeyboardCornerRadius

KeyboardCornerRadius_FILES = Tweak.xm
KeyboardCornerRadius_CFLAGS = -fobjc-arc
KeyboardCornerRadius_FRAMEWORKS = UIKit QuartzCore CoreFoundation

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += Preferences
include $(THEOS_MAKE_PATH)/aggregate.mk
