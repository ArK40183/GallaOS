# Xenon (frontend) Buildroot package

Xenon is the GallaOS launcher. Its source is maintained in the standalone repository:
https://github.com/GallaOS/GallaOS-Xenon

Buildroot fetches the `main` branch automatically when the `xenon-ui` package is built.
`src/xenon-pixel.h` remains here as a shared font interface used by the GallaOS display
and game-menu packages.
