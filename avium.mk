# Device & Maintainer info
AVIUM_MAINTAINER := huizzz10
AVIUM_SETTINGS_SOC_MODEL_NAME := Snapdragon 860
AVIUM_SETTINGS_DEVICE_CODENAME := nabu

# Build options
AVIUM_VERSION_APPEND_TIME_OF_DAY := false
WITH_GMS := false
TARGET_INCLUDE_GOOGLEIME := true
TARGET_GOOGLEIME_OVERRIDE_IME := false

# System tweaks
TARGET_FORCE_ENABLE_BLUR := false

# Release signing keys
-include vendor/avium-priv/keys/keys.mk
