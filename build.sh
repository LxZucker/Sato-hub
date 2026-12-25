#!/data/data/com.termux/files/usr/bin/bash
# Sato-hub / ax — build de APK no Termux
# uso: bash build.sh <campanha> <base>

set -euo pipefail

cd "$(dirname "$0")"

CAMP="${1:?uso: bash build.sh <campanha> <base>}"
BASE="${2:?faltou a base}"

die() { echo "ERRO: $*" >&2; exit 1; }

# ---------- toolchain ----------
AJAR=""
for c in "./android.jar" "$HOME/android-sdk/platforms/android-34/android.jar"; do
  if [ -f "$c" ]; then
    AJAR="$(cd "$(dirname "$c")" && pwd)/$(basename "$c")"
    break
  fi
done
[ -n "$AJAR" ] || die "falta android.jar na pasta do projeto"

for t in aapt zipalign apksigner keytool; do
  command -v "$t" >/dev/null || die "$t nao encontrado -> pkg install aapt apksigner zipalign openjdk-21"
done

USAR_JAVAC=0
if command -v javac >/dev/null && command -v d8 >/dev/null; then
  USAR_JAVAC=1
elif command -v ecj >/dev/null && command -v dx >/dev/null; then
  USAR_JAVAC=0
else
  die "sem compilador -> pkg install openjdk-21 d8   (alternativa: pkg install ecj dx)"
fi

# ---------- build ----------
B="build/$CAMP"
rm -rf "$B"
mkdir -p "$B/classes" data/apk

sed -e "s|__BASE__|$BASE|g" -e "s|__CAMP__|$CAMP|g" src/MainActivity.java > "$B/MainActivity.java"

if [ "$USAR_JAVAC" = 1 ]; then
  javac -source 8 -target 8 -bootclasspath "$AJAR" -d "$B/classes" "$B/MainActivity.java"
  d8 --min-api 21 --lib "$AJAR" --output "$B" $(find "$B/classes" -name '*.class')
else
  ecj -source 8 -target 8 -cp "$AJAR" -d "$B/classes" "$B/MainActivity.java"
  dx --dex --output="$B/classes.dex" "$B/classes"
fi

[ -f "$B/classes.dex" ] || die "nao gerou classes.dex"

aapt package -f -M AndroidManifest.xml -I "$AJAR" -F "$B/base.apk"
( cd "$B" && aapt add base.apk classes.dex >/dev/null )
zipalign -f 4 "$B/base.apk" "$B/al.apk"

KS="$HOME/.qrx.keystore"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -storetype PKCS12 \
    -alias qrx -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass qrx123 -keypass qrx123 -dname "CN=qrx" >/dev/null 2>&1
fi

apksigner sign --ks "$KS" --ks-pass pass:qrx123 --key-pass pass:qrx123 \
  --out "data/apk/$CAMP.apk" "$B/al.apk"

echo "$BASE" > "data/apk/$CAMP.base"
echo "ok: data/apk/$CAMP.apk"
