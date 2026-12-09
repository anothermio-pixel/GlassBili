TARGET := iphone:clang:latest:15.0
ARCHS := arm64 arm64e
INSTALL_TARGET_PROCESSES := bili-universal

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := GlassBili
GlassBili_FILES := Tweak.xm
GlassBili_CFLAGS := -fobjc-arc
GlassBili_FRAMEWORKS := UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
