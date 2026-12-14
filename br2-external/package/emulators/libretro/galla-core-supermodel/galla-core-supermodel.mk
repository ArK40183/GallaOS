# Sega Model 3 (Supermodel, libretro port). Pinned to a commit of libretro/supermodel; bump it here to update the core.
#
# Build notes:
#  - platform=aarch64 is the upstream target for a GLES 3 context: it builds the New3D renderer against the ES 3 GL loader,
#    turns the ARM64 PowerPC recompiler in (HAVE_PPC_JIT; it is off by default at run time, galla-session turns it on) and
#    links with a version script. Its Makefile hardcodes a cross compiler name and a host library path, so CC/CXX/LD are
#    given on the make command line (these beat the makefile) and the -L is dropped in a pre-build step (Buildroot's
#    compiler wrapper refuses host library paths).
#  - CFLAGS/CXXFLAGS/LDFLAGS go in through the environment, not the command line: the upstream makefile builds them up with
#    +=, and a command-line value would throw away its include paths and defines.
#  - GL_GEOMETRY_SHADER is defined on the compiler command line (GALLA_CORE_SUPERMODEL_GLES_DEFS): the sysroot GLES headers
#    only have the _OES name for it, and the New3D renderer uses the 3.2 one.
#  - The 68000 opcode tables (Musashi) are made by a generator that the makefile builds with the target compiler and then
#    runs. That cannot work when cross compiling, so the pre-build step builds it with the host compiler, runs it, and marks
#    the output as made, so make skips its own generator rule.
#  - The core needs supermodel/Config/Games.xml in RetroArch's system directory (the ROM database). It is installed to
#    /usr/share/galla/supermodel; galla-session gives the core a system folder that links to it. No BIOS is needed.
GALLA_CORE_SUPERMODEL_VERSION = 5227eaf498abbcf4f622f6a3ca69ea73cbe0f986
GALLA_CORE_SUPERMODEL_SITE = https://github.com/libretro/supermodel.git
GALLA_CORE_SUPERMODEL_SITE_METHOD = git
GALLA_CORE_SUPERMODEL_LICENSE = GPL-3.0+
GALLA_CORE_SUPERMODEL_LICENSE_FILES = Docs/LICENSE.txt
GALLA_CORE_SUPERMODEL_DEPENDENCIES = libgles zlib
# R3DShader.cpp creates a geometry shader with the GLES 3.2 name GL_GEOMETRY_SHADER. The GLES headers in the sysroot stop at
# 3.0 plus extensions, so only GL_GEOMETRY_SHADER_OES exists; it has the same value (0x8DD9).
GALLA_CORE_SUPERMODEL_GLES_DEFS = -DGL_GEOMETRY_SHADER=0x8DD9

define GALLA_CORE_SUPERMODEL_PRE_BUILD
	sed -i 's| -L/usr/lib/aarch64-linux-gnu||' $(@D)/Makefile
	mkdir -p $(@D)/build/libretro/musashi
	$(HOSTCC) -I$(@D)/Src/CPU/68K/Musashi $(@D)/Src/CPU/68K/Musashi/m68kmake.c -o $(@D)/build/libretro/musashi/m68kmake
	cd $(@D) && build/libretro/musashi/m68kmake build/libretro/musashi Src/CPU/68K/Musashi/m68k_in.c
	touch $(@D)/build/libretro/musashi/.generated
endef
GALLA_CORE_SUPERMODEL_PRE_BUILD_HOOKS += GALLA_CORE_SUPERMODEL_PRE_BUILD

define GALLA_CORE_SUPERMODEL_BUILD_CMDS
	$(TARGET_MAKE_ENV) \
		CFLAGS="$(TARGET_CFLAGS) -fno-plt $(GALLA_CORE_SUPERMODEL_GLES_DEFS)" CXXFLAGS="$(TARGET_CXXFLAGS) -fno-plt $(GALLA_CORE_SUPERMODEL_GLES_DEFS)" LDFLAGS="$(TARGET_LDFLAGS)" \
		$(MAKE) -C $(@D) platform=aarch64 CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" LD="$(TARGET_CXX)" AR="$(TARGET_AR)"
endef

define GALLA_CORE_SUPERMODEL_INSTALL_TARGET_CMDS
	test -f $(@D)/supermodel_libretro.so || { echo "supermodel_libretro.so was not built" >&2; exit 1; }
	$(INSTALL) -D -m 0755 $(@D)/supermodel_libretro.so $(TARGET_DIR)/usr/lib/libretro/supermodel_libretro.so
	$(INSTALL) -D -m 0644 $(@D)/Config/Games.xml $(TARGET_DIR)/usr/share/galla/supermodel/Config/Games.xml
	missing=0; \
	for lib in $$($(TARGET_READELF) -d $(@D)/supermodel_libretro.so | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'); do \
		if [ -z "$$(find $(TARGET_DIR)/lib $(TARGET_DIR)/usr/lib -maxdepth 1 -name "$$lib" 2>/dev/null | head -n 1)" ]; then \
			echo "supermodel_libretro.so needs $$lib, which is not on the target" >&2; missing=1; \
		fi; \
	done; \
	test $$missing = 0
endef

$(eval $(generic-package))
