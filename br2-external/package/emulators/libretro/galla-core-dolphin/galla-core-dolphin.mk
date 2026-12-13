# Triforce (Dolphin libretro core). Replaces the old standalone Dolphin + cage + Qt bundle: the core runs inside
# RetroArch like every other system, so it needs no compositor, no Qt and no add-on image. Pinned to libretro/dolphin
# d735584 (master, the merge of "ci: add Linux aarch64 libretro build", 2026-07-25), which is after the core gained
# Triforce support (2026-02) and is known to build for Linux aarch64. Buildroot's git downloader needs a hash or tag,
# not a branch name: bump the hash here to update the core. If the abbreviated hash is rejected as ambiguous, use the full one.
#
# Build notes:
#  - Git submodules are required (Externals/ holds most of Dolphin's dependencies).
#  - LIBRETRO=ON builds only dolphin_libretro.so (no Qt, no nogui); the rest of the -D options below are belt and braces
#    for options a given revision may still honour. CMake only warns about -D options a revision does not have.
#  - ENABLE_LTO=OFF: the LTO link needs several GB of RAM and is not worth it here (libretro's own CI uses LTO on bigger
#    machines; a local aarch64 build had to turn it off for the same reason).
#  - ENABLE_VULKAN=OFF: Panfrost on the Mali-G52 has no Vulkan driver, so the OpenGL (ES 3) renderer is the only one.
#    RetroArch here is built with --enable-opengles and serves GLES 3 contexts from gfx/drivers/gl2.c, the same path
#    Mupen64Plus-Next and Flycast use; the core documents "OpenGL / OpenGL ES 3.0 or higher" for its OpenGL renderer.
#  - BUILD_SHARED_LIBS=OFF + POSITION_INDEPENDENT_CODE=ON: Buildroot's cmake-package defaults to shared libraries, but
#    Dolphin's internal libraries (core, discio, videocommon ...) have circular dependencies that CMake only allows
#    between static libraries. They are linked into dolphin_libretro.so, which is why they must be PIC. The install step
#    below fails the build if the core needs a library that is not on the target.
#  - The ARM64 JIT is selected from CMAKE_SYSTEM_PROCESSOR (aarch64), which Buildroot's toolchain file sets.
#  - pugixml comes from Buildroot: Dolphin's bundled copy fails to configure ("non-existent target pugixml-static")
#    with the pugixml revision its submodule pins, and the system copy is picked up automatically via pkg-config.
#  - The core needs Dolphin's Sys folder (per-game settings, GC DSP ROMs ...) at <system_directory>/dolphin-emu/Sys.
#    It ships with the source as Data/Sys and is installed read-only into the root filesystem at
#    /usr/share/galla/dolphin-emu/Sys; galla-session points the core's system directory at a folder holding a link to it
#    (ROMS:/bios is FAT, which cannot hold links).
#  - Out-of-source build; the .so's location in the build tree has moved between releases, so install finds it.
# Tuning: the game thread runs on the two Cortex-A75 cores (galla-session pins it there), so schedule for them; the
# "a75.cortex-a55" form keeps the code valid (same ARMv8.2-A ISA) and sensible if GALLA_CPUS=all moves it to the A55s.
GALLA_CORE_DOLPHIN_TUNE = -mtune=cortex-a75.cortex-a55 -fomit-frame-pointer
GALLA_CORE_DOLPHIN_VERSION = d735584
GALLA_CORE_DOLPHIN_SITE = https://github.com/libretro/dolphin.git
GALLA_CORE_DOLPHIN_SITE_METHOD = git
GALLA_CORE_DOLPHIN_GIT_SUBMODULES = YES
GALLA_CORE_DOLPHIN_LICENSE = GPL-2.0+
GALLA_CORE_DOLPHIN_LICENSE_FILES = COPYING
GALLA_CORE_DOLPHIN_SUPPORTS_IN_SOURCE_BUILD = NO
GALLA_CORE_DOLPHIN_INSTALL_STAGING = NO
GALLA_CORE_DOLPHIN_DEPENDENCIES = host-pkgconf libgles libegl libcurl pugixml zlib

GALLA_CORE_DOLPHIN_CONF_OPTS = \
	-DLIBRETRO=ON \
	-DBUILD_SHARED_LIBS=OFF \
	-DCMAKE_POSITION_INDEPENDENT_CODE=ON \
	-DENABLE_QT=OFF \
	-DENABLE_NOGUI=OFF \
	-DENABLE_X11=OFF \
	-DENABLE_WAYLAND=OFF \
	-DENABLE_EGL=ON \
	-DENABLE_EVDEV=OFF \
	-DENABLE_VULKAN=OFF \
	-DENABLE_ALSA=OFF \
	-DENABLE_PULSEAUDIO=OFF \
	-DENABLE_BLUEZ=OFF \
	-DENABLE_LLVM=OFF \
	-DENABLE_CLI_TOOL=OFF \
	-DENABLE_TESTS=OFF \
	-DENABLE_ANALYTICS=OFF \
	-DENABLE_AUTOUPDATE=OFF \
	-DENABLE_LTO=OFF \
	-DUSE_DISCORD_PRESENCE=OFF \
	-DDISTRIBUTOR=GallaOS \
	-DCMAKE_C_FLAGS="$(TARGET_CFLAGS) -O3 -fno-plt $(GALLA_CORE_DOLPHIN_TUNE)" \
	-DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -O3 -fno-plt $(GALLA_CORE_DOLPHIN_TUNE)"

define GALLA_CORE_DOLPHIN_INSTALL_TARGET_CMDS
	so=$$(find $(@D)/buildroot-build -type f \( -name dolphin_libretro.so -o -name libdolphin_libretro.so \) | head -n 1); \
	test -n "$$so" || { echo "dolphin_libretro.so was not built" >&2; exit 1; }; \
	$(INSTALL) -D -m 0755 "$$so" $(TARGET_DIR)/usr/lib/libretro/dolphin_libretro.so; \
	missing=0; \
	for lib in $$($(TARGET_READELF) -d "$$so" | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'); do \
		if [ -z "$$(find $(TARGET_DIR)/lib $(TARGET_DIR)/usr/lib -maxdepth 1 -name "$$lib" 2>/dev/null | head -n 1)" ]; then \
			echo "dolphin_libretro.so needs $$lib, which is not on the target" >&2; missing=1; \
		fi; \
	done; \
	test $$missing = 0
	test -d $(@D)/Data/Sys || { echo "Data/Sys (Dolphin's data folder) is missing from the source" >&2; exit 1; }
	rm -rf $(TARGET_DIR)/usr/share/galla/dolphin-emu
	mkdir -p $(TARGET_DIR)/usr/share/galla/dolphin-emu
	cp -a $(@D)/Data/Sys $(TARGET_DIR)/usr/share/galla/dolphin-emu/Sys
endef

# Patches live in patches/. Buildroot only picks up *.patch next to the .mk by itself, so apply them here.
define GALLA_CORE_DOLPHIN_APPLY_LOCAL_PATCHES
	$(APPLY_PATCHES) $(@D) $(GALLA_CORE_DOLPHIN_PKGDIR)/patches \*.patch
endef
GALLA_CORE_DOLPHIN_POST_PATCH_HOOKS += GALLA_CORE_DOLPHIN_APPLY_LOCAL_PATCHES

$(eval $(cmake-package))
