#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="${1:-$SCRIPT_DIR}"
GODOT="$HOME/Godot_v4.2.2-stable_linux.x86_64"
BUILD="$HOME/android-build"
SDK="$BUILD/android-sdk"
JDK="$BUILD/jdk"
TEMPLATES="$HOME/.local/share/godot/export_templates/4.2.2.stable"

download() {
  if [ -s "$2" ]; then
    return 0
  fi
  if command -v curl >/dev/null 2>&1; then
    curl -L --fail --retry 2 -o "$2" "$1"
  else
    wget -O "$2" "$1"
  fi
}

if [ ! -x "$GODOT" ]; then
  echo "Godot introuvable : $GODOT"
  exit 1
fi
if [ ! -f "$PROJECT/project.godot" ]; then
  echo "Projet introuvable : $PROJECT"
  exit 1
fi
if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
  echo "curl ou wget est necessaire pour telecharger les outils Android."
  exit 1
fi
if ! command -v unzip >/dev/null 2>&1; then
  echo "unzip est necessaire pour installer les outils Android."
  exit 1
fi

mkdir -p "$BUILD/downloads" "$SDK/platforms" "$SDK/build-tools" "$JDK"

if [ ! -f "$TEMPLATES/android_debug.apk" ]; then
  echo "Telechargement des modeles d'export Godot..."
  download "https://github.com/godotengine/godot/releases/download/4.2.2-stable/Godot_v4.2.2-stable_export_templates.tpz" "$BUILD/downloads/templates.tpz"
  rm -rf "$BUILD/templates"
  mkdir -p "$BUILD/templates" "$TEMPLATES"
  unzip -q -o "$BUILD/downloads/templates.tpz" "templates/android_debug.apk" "templates/android_release.apk" -d "$BUILD/templates"
  cp -a "$BUILD/templates/templates/." "$TEMPLATES/"
  rm -rf "$BUILD/templates" "$BUILD/downloads/templates.tpz"
fi

if [ ! -x "$JDK/bin/java" ]; then
  echo "Telechargement de Java 17..."
  rm -rf "$JDK"
  mkdir -p "$JDK"
  download "https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse" "$BUILD/downloads/jdk.tar.gz"
  tar -xzf "$BUILD/downloads/jdk.tar.gz" -C "$JDK" --strip-components=1
  rm -f "$BUILD/downloads/jdk.tar.gz"
fi

if [ ! -f "$SDK/platforms/android-34/android.jar" ]; then
  echo "Telechargement du SDK Android 34..."
  rm -rf "$BUILD/platform-extract" "$SDK/platforms/android-34"
  mkdir -p "$BUILD/platform-extract"
  download "https://dl.google.com/android/repository/platform-34-ext8_r01.zip" "$BUILD/downloads/platform.zip"
  unzip -q -o "$BUILD/downloads/platform.zip" -d "$BUILD/platform-extract"
  mv "$BUILD/platform-extract/android-34" "$SDK/platforms/android-34"
  rm -rf "$BUILD/platform-extract" "$BUILD/downloads/platform.zip"
fi

if [ ! -x "$SDK/build-tools/34.0.0/apksigner" ]; then
  echo "Telechargement des tools de signature Android..."
  rm -rf "$BUILD/buildtools-extract" "$SDK/build-tools/34.0.0"
  mkdir -p "$BUILD/buildtools-extract"
  download "https://dl.google.com/android/repository/build-tools_r34-linux.zip" "$BUILD/downloads/build-tools.zip"
  unzip -q -o "$BUILD/downloads/build-tools.zip" -d "$BUILD/buildtools-extract"
  mv "$BUILD/buildtools-extract/android-14" "$SDK/build-tools/34.0.0"
  rm -rf "$BUILD/buildtools-extract" "$BUILD/downloads/build-tools.zip"
fi

if [ ! -x "$SDK/platform-tools/adb" ]; then
  echo "Telechargement des tools Android..."
  download "https://dl.google.com/android/repository/platform-tools_r34.0.0-linux.zip" "$BUILD/downloads/platform-tools.zip"
  unzip -q -o "$BUILD/downloads/platform-tools.zip" -d "$SDK"
  rm -f "$BUILD/downloads/platform-tools.zip"
fi

export JAVA_HOME="$JDK"
export ANDROID_HOME="$SDK"
export ANDROID_SDK_ROOT="$SDK"
export PATH="$JAVA_HOME/bin:$SDK/build-tools/34.0.0:$SDK/platform-tools:$PATH"

if [ ! -f "$BUILD/debug.keystore" ]; then
  keytool -genkeypair -keystore "$BUILD/debug.keystore" -storepass android -keypass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Android Debug,O=Android,C=US'
fi

SETTINGS="$HOME/.config/godot/editor_settings-4.tres"
if [ ! -f "$SETTINGS" ]; then
  "$GODOT" --headless --path "$PROJECT" --editor --quit >/dev/null 2>&1 || true
fi
if [ ! -f "$SETTINGS" ]; then
  echo "Impossible de créer la configuration Godot : $SETTINGS"
  exit 1
fi
sed -i \
  -e "s|^export/android/java_sdk_path = .*|export/android/java_sdk_path = \"$JDK\"|" \
  -e "s|^export/android/android_sdk_path = .*|export/android/android_sdk_path = \"$SDK\"|" \
  -e "s|^export/android/debug_keystore = .*|export/android/debug_keystore = \"$BUILD/debug.keystore\"|" \
  -e "s|^export/android/debug_keystore_user = .*|export/android/debug_keystore_user = \"androiddebugkey\"|" \
  -e "s|^export/android/debug_keystore_pass = .*|export/android/debug_keystore_pass = \"android\"|" \
  "$SETTINGS"

if ! grep -q 'textures/vram_compression/import_etc2_astc' "$PROJECT/project.godot"; then
  sed -i '/^\[rendering\]$/a\textures/vram_compression/import_etc2_astc=true' "$PROJECT/project.godot"
fi

echo "Import du projet Godot..."
"$GODOT" --headless --path "$PROJECT" --editor --quit >/dev/null 2>&1 || true
mkdir -p "$BUILD/output"
echo "Creation de l'APK..."
"$GODOT" --headless --path "$PROJECT" --export-debug Android "$BUILD/output/ma-ville-debug.apk"
ls -lh "$BUILD/output/ma-ville-debug.apk"
echo "APK pret : $BUILD/output/ma-ville-debug.apk"
