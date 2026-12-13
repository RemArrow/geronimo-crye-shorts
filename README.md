# Crye Shorts for Geronimo VR

The Crye G3 and G4 combat pants cut off above the knee, as two new kit station items. Nothing in the game is replaced.
Pick them under Pants; they're the entries subtitled "Shorts".

## Install

Needs GML 2.4 or newer.

1. Close the game.
2. In GML Manager, install **Crye Shorts** (or use **Install from file...** with the release zip). By hand: drag the
   zip's `GML` folder into `...\GERONIMO\Geronimo\Binaries\Win64`.

## Status

The files were checked by re-exporting and rendering the meshes. Not yet confirmed: fit and skin tone in a VR
session, crouching, and multiplayer.

## How it is made

The game's own cooked pants meshes are edited directly (no Unreal editor): the legs are cut, a hem lining and bare
legs are added, and the result is packed as two content-only mods. Made from Geronimo's own Crye models and textures.

`build.sh` runs on Linux and needs the installed game, retoc, repak, Python with numpy, the G4 Hoodie mod (its
AssetRegistry.bin is the template), the pants packages extracted with `retoc to-legacy` into
`~/geronimo-tools/legacy`, and a UAssetParser build that includes `tools/Shorts.cs` (the parser itself is not part of
this repository).
