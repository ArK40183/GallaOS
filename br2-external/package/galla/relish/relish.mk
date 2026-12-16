# Relish Loader lives in its own repository (GallaOS-Relish); Buildroot clones it. alsa-lib is listed so SDL2 is built with ALSA.
RELISH_VERSION = main
RELISH_SITE = https://github.com/GallaOS/GallaOS-Relish.git
RELISH_SITE_METHOD = git
RELISH_LICENSE_FILES = LICENSE
RELISH_DEPENDENCIES = sdl2 alsa-lib

define RELISH_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) -O2 -ffunction-sections -fdata-sections $$($(STAGING_DIR)/usr/bin/sdl2-config --cflags) -I$(@D)/include -o $(@D)/relish $(@D)/src/relish.c $$($(STAGING_DIR)/usr/bin/sdl2-config --libs) -ldl -lm -Wl,--gc-sections $(TARGET_LDFLAGS)
endef

define RELISH_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/relish $(TARGET_DIR)/usr/bin/relish
endef

$(eval $(generic-package))
