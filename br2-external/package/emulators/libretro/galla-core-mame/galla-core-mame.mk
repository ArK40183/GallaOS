# Sega Model 1 and Model 2 (current MAME, libretro port). Pinned to a commit of libretro/mame; bump it here to update the core.
#
# This is the real MAME core, but SOURCES= limits the drivers to src/mame/sega/model1.cpp and model2.cpp. MAME works out
# the devices and video/sound code those two need on its own, so only that part is compiled: a small core, and a short
# build compared with a full MAME. MAME-format .zip sets work as they are (parents and the BIOS set beside the game).
#
# Build notes:
#  - MAME's generated sources are all made by Python scripts now (host-python3), and the only native tool is GENie, which
#    the top-level makefile builds with the host compiler as long as CROSS_BUILD=1. OVERRIDE_CC/CXX/LD/AR are the target
#    compiler; Makefile.libretro's own Linux section guesses the CPU from the build machine (uname), so the CPU is spelled
#    out here (the same settings its webOS cross-build uses): PLATFORM=arm64, PTR64=1, no x86 assembly (NOASM).
#  - FORCE_DRC_C_BACKEND=1: MAME's dynamic recompiler generates code through its portable C backend. Neither Model 1 (V60,
#    68000) nor Model 2 (i960, 68000, the TGP co-processor) run through the recompiler, so nothing is lost, and it keeps
#    the build from depending on a native ARM64 backend.
#  - NO_OPENGL / DONT_USE_NETWORK / no MIDI or PortAudio: the libretro frontend draws and plays the sound, MAME does not
#    need any of those.
#  - ANDROID_NDK_HOME= / ANDROID_NDK_ROOT=: Makefile.libretro looks at these and stops when the path they name is missing. CI
#    runners export them (and the workflow deletes that SDK to free disk), so an empty command-line value overrides the
#    environment and keeps a stray variable from turning this Linux build into an Android one.
#  - The core is installed as mame_libretro.so (MAME's target name; SOURCES= does not rename it). The install step finds the
#    file wherever the build left it and fails the build if it needs a library that is not on the target.
GALLA_CORE_MAME_VERSION = b92ba3f8e9dbff96d7fcaa39b66e86ba99c0c938
GALLA_CORE_MAME_SITE = https://github.com/libretro/mame.git
GALLA_CORE_MAME_SITE_METHOD = git
GALLA_CORE_MAME_LICENSE = GPL-2.0+, BSD-3-Clause
GALLA_CORE_MAME_LICENSE_FILES = COPYING
GALLA_CORE_MAME_DEPENDENCIES = host-python3
GALLA_CORE_MAME_SOURCES = src/mame/sega/model1.cpp,src/mame/sega/model2.cpp

define GALLA_CORE_MAME_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) -f Makefile.libretro platform=unix \
		TARGET=mame SOURCES=$(GALLA_CORE_MAME_SOURCES) \
		PYTHON_EXECUTABLE="$(HOST_DIR)/bin/python3" \
		CROSS_BUILD=1 PTR64=1 PLATFORM=arm64 LIBRETRO_CPU=arm64 ARCHITECTURE= \
		NOASM=1 FORCE_DRC_C_BACKEND=1 OPTIMIZE=3 NOWERROR=1 \
		NO_OPENGL=1 DONT_USE_NETWORK=1 USE_QTDEBUG=0 NO_USE_MIDI=1 NO_USE_PORTAUDIO=1 \
		ANDROID_NDK_HOME= ANDROID_NDK_ROOT= \
		OVERRIDE_CC="$(TARGET_CC)" OVERRIDE_CXX="$(TARGET_CXX)" \
		OVERRIDE_LD="$(TARGET_CXX)" OVERRIDE_AR="$(TARGET_AR)"
endef

define GALLA_CORE_MAME_INSTALL_TARGET_CMDS
	so=$$(find $(@D) -maxdepth 2 -type f -name '*_libretro.so' | head -n 1); \
	test -n "$$so" || { echo "mame_libretro.so was not built" >&2; exit 1; }; \
	$(INSTALL) -D -m 0755 "$$so" $(TARGET_DIR)/usr/lib/libretro/mame_libretro.so; \
	missing=0; \
	for lib in $$($(TARGET_READELF) -d "$$so" | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'); do \
		if [ -z "$$(find $(TARGET_DIR)/lib $(TARGET_DIR)/usr/lib -maxdepth 1 -name "$$lib" 2>/dev/null | head -n 1)" ]; then \
			echo "mame_libretro.so needs $$lib, which is not on the target" >&2; missing=1; \
		fi; \
	done; \
	test $$missing = 0
endef

$(eval $(generic-package))
