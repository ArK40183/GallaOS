# Mustard (frontend) Buildroot package

Mustard is the GallaOS launcher. Its source is maintained in the standalone repository:
https://github.com/GallaOS/GallaOS-Mustard

Buildroot fetches the `main` branch automatically when the `mustard-ui` package is built.
`src/mustard-pixel.h` remains here as a shared font interface used by the GallaOS display
and game-menu packages.
