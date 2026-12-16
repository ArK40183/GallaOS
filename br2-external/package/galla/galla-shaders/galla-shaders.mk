# Built-in GallaOS shaders, maintained in the standalone GallaOS-Radon repository.
GALLA_SHADERS_VERSION = main
GALLA_SHADERS_SITE = https://github.com/GallaOS/GallaOS-Radon.git
GALLA_SHADERS_SITE_METHOD = git
GALLA_SHADERS_LICENSE = MIT
GALLA_SHADERS_LICENSE_FILES = LICENSE

define GALLA_SHADERS_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/galla/shaders
	$(INSTALL) -m 0644 $(@D)/shaders/*.glsl $(TARGET_DIR)/usr/share/galla/shaders/
endef

$(eval $(generic-package))
