# Xenon (the launcher) is maintained in the standalone GallaOS-Xenon repository and fetched from GitHub.
# (A "local" site pointing at ../../GallaOS-Xenon-main only works on a developer machine and
# breaks CI, where that folder does not exist.)
XENON_UI_VERSION = main
XENON_UI_SITE = https://github.com/GallaOS/GallaOS-Xenon.git
XENON_UI_SITE_METHOD = git
XENON_UI_LICENSE_FILES = LICENSE
XENON_UI_DEPENDENCIES = sdl2 sdl2_image

# The font header is also consumed by the display and game-menu packages.
# Keep that shared interface in the GallaOS tree while the launcher itself
# is fetched and built from the standalone frontend repository.
define XENON_UI_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) -O2 -ffunction-sections -fdata-sections $$($(STAGING_DIR)/usr/bin/sdl2-config --cflags) $(if $(GALLA_VERSION),-DGALLA_VERSION='"$(GALLA_VERSION)"') -I$(@D)/src -o $(@D)/xenon-ui $(@D)/src/xenon-ui.c $$($(STAGING_DIR)/usr/bin/sdl2-config --libs) -lSDL2_image -lm -lpthread -Wl,--gc-sections $(TARGET_LDFLAGS)
endef

define XENON_UI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/xenon-ui $(TARGET_DIR)/usr/bin/xenon-ui
endef

$(eval $(generic-package))
