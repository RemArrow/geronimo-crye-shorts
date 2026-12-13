#!/bin/bash
# Builds dist/GML/plugins/CryeShorts from the installed game (Linux, no UE editor).
set -e
cd "$(dirname "$0")"
T=$HOME/geronimo-tools; export DOTNET_ROOT=$T/dotnet
P=$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/GERONIMO/Geronimo/Content/Paks
PARSER="$DOTNET_ROOT/dotnet $T/UAssetParser/bin/Debug/net10.0/UAssetParser.dll"
RETOC=$T/retocbin; REPAK=$T/repak_cli-x86_64-unknown-linux-gnu/repak
L=$T/legacy/Geronimo/Content
# AssetRegistry.bin is made by renaming the G4 Hoodie mod's (install that mod first, or point HOODIE at its pak)
HOODIE=${HOODIE:-"${P%/Content/Paks}/Mods/G4Hoodie/Content/Paks/Windows/G4HoodieGeronimo-Windows.pak"}
mkdir -p build
[ -f build/registry_src.bin ] || { rm -rf build/regsrc; $REPAK unpack -o build/regsrc "$HOODIE" >/dev/null; cp build/regsrc/Geronimo/Mods/G4Hoodie/AssetRegistry.bin build/registry_src.bin; }
rm -rf build/legacy dist
for g in G3 G4; do
  M=build/legacy/$g/Geronimo/Mods/Crye${g}Shorts/Content; mkdir -p $M
  $PARSER shorts mesh $L/Characters/Pants/Crye$g/SK_Crye${g}Pants_NoKnees.uasset $M/SK_Crye${g}Shorts.uasset /Crye${g}Shorts/SK_Crye${g}Shorts
  $PARSER shorts names $M/SK_Crye${g}Shorts.uasset build/$g.names.json
done
$T/venv/bin/python tools/build.py
for g in G3 G4; do
  N=Crye${g}Shorts; M=build/legacy/$g/Geronimo/Mods/$N/Content
  rm "${M:?}"/*.json
  $PARSER dapatch $L/Characters/Data/DA_Pants_Crye${g}_NoKneepads.uasset $M/DA_Pants_$N.uasset /$N/DA_Pants_$N \
    /Game/Characters/Pants/Crye$g/SK_Crye${g}Pants_NoKnees /$N/SK_$N - Shorts
  OUT=dist/GML/plugins/CryeShorts/Mods/$N; mkdir -p $OUT/Content/Paks/Windows
  $RETOC to-zen --version UE5_7 build/legacy/$g $OUT/Content/Paks/Windows/${N}Geronimo-Windows.utoc
  rm -f $OUT/Content/Paks/Windows/*.pak
  rm -rf build/pak/$N; mkdir -p build/pak/$N/Geronimo/Mods/$N
  python3 tools/registry.py build/registry_src.bin build/pak/$N/Geronimo/Mods/$N/AssetRegistry.bin $N DA_Pants_$N SK_$N
  $REPAK pack --version V11 --mount-point "../../../Geronimo/Mods/$N/" build/pak/$N/Geronimo/Mods/$N $OUT/Content/Paks/Windows/${N}Geronimo-Windows.pak
  cat > $OUT/$N.uplugin <<EOF
{
	"FileVersion": 3,
	"Version": 1,
	"VersionName": "0.1.0",
	"FriendlyName": "$N",
	"Description": "Crye $g combat pants cut off above the knee (kit station pants)",
	"Category": "Modding",
	"CreatedBy": "RemArrow",
	"CanContainContent": true,
	"IsBetaVersion": false,
	"Installed": false,
	"EnabledByDefault": true
}
EOF
done
find dist -type f
