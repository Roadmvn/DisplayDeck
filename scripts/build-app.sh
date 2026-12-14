#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

# Les essais locaux doivent conserver leur propre entrée dans les réglages de confidentialité.
# Seul le paquet destiné au DMG utilise l'identité de la version installée.
if [[ $# == 0 ]]; then
    app="build/DisplayDeck Dev.app"
elif [[ $# == 2 && "$1" == "--distribution" && -d "$2" && ! -e "$2/DisplayDeck.app" ]]; then
    app="$2/DisplayDeck.app"
else
    echo "Usage: $0 [--distribution <empty staging directory>]" >&2
    exit 2
fi

# binaire universel : le DDC exige Apple Silicon, mais le reste de l'app tourne aussi sur Intel.
# Un `swift build` par architecture plutôt que `--arch a --arch b` en un seul appel : le mode
# multi-arch passe par xcbuild, absent sans Xcode complet, alors que ceci marche avec les
# Command Line Tools seuls.
slices=()
for arch in arm64 x86_64; do
    swift build -c release --arch "$arch"
    slices+=("$(swift build -c release --arch "$arch" --show-bin-path)/DisplayDeck")
done
if [[ $# == 0 ]]; then
    rm -rf "$app"
fi
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "${slices[@]}" -output "$app/Contents/MacOS/DisplayDeck"
cp Resources/Info.plist "$app/Contents/Info.plist"
if [[ $# == 0 ]]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier com.roadmvn.DisplayDeck.dev" "$app/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleName DisplayDeck Dev" "$app/Contents/Info.plist"
fi

./scripts/make-icon.sh
cp build/AppIcon.icns "$app/Contents/Resources/"

# la release injecte la version du tag ; en local, celle de Resources/Info.plist reste la référence
if [[ -n "${VERSION:-}" ]]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$app/Contents/Info.plist"
fi

# Une identité demandée mais introuvable doit faire échouer le build.
codesign --force --sign "${DISPLAYDECK_SIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
echo "OK : $app"
