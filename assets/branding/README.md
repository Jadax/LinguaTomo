# Brand assets

`leo-cheer.png` and `leo-nest-fireplace.png` are project-owned companion
artwork created for LinguaTomo. Leo is represented as an illustrated Norwegian
Forest Cat, not as a user avatar.

`leo-face-icon-512.png` is the full-bleed 512 px master of the close-cropped
Leo identity used for the favicon, passport, launcher and store icons.
`tool/generate_icons.py` regenerates every Android mipmap (including the
adaptive icon foreground), iOS AppIcon set and web/PWA icon from that one
master, so the installed launcher icon always matches the Play Store listing.
Never replace the launcher icon with the default Flutter template artwork. `nest-spring-pixel.png` and
`nest-winter-pixel.png` extend the same restrained, cosy pixel-art environment
system. They were generated specifically for LinguaTomo with OpenAI's built-in
image generation tool on 22 July 2026, then reviewed and resized locally. The
original full-resolution outputs are retained in the Codex generated-images
workspace for this build.

`leo-loading-garden.png` is the app-owned high-resolution garden scene used by
both the in-app loading experience and Android's native launch screen. It was
created specifically for LinguaTomo on 27 July 2026; the scene intentionally
keeps its foreground clear so Leo can move through it without obscuring detail.

All Nest backgrounds reserve a quiet central or lower-floor display area. The
application places a maximum of eight earned objects there, keeping the room
legible on phones and preventing a collection from turning into visual clutter.

`astraiva.png` is retained as a private brand-source reference in the
repository. It is deliberately not declared as a Flutter asset and must not be
placed in learner-facing screens. Product ownership is expressed in metadata,
legal copy and source documentation instead.
