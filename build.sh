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

# O Termux ARM64 atual pode fornecer AAPT2 sem o comando legado aapt.
AAPT=""
if command -v aapt >/dev/null 2>&1; then
  AAPT="$(command -v aapt)"
elif command -v aapt2 >/dev/null 2>&1; then
  AAPT="$(command -v aapt2)"
else
  die "AAPT nao encontrado -> pkg install aapt"
fi

for t in zip apksigner keytool; do
  command -v "$t" >/dev/null 2>&1 || die "$t nao encontrado -> pkg install zip apksigner openjdk-21"
done

# zipalign nao existe em alguns repositorios Termux ARM64. Ele e recomendado,
# mas nao e obrigatorio para instalar/assinar o APK; sem ele usamos o APK base.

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

if ! "$AAPT" version 2>&1 | grep -qi '(aapt)'; then
  # AAPT legado: empacota o manifest e injeta o DEX.
  "$AAPT" package -f -M AndroidManifest.xml -I "$AJAR" -F "$B/base.apk"
  ( cd "$B" && "$AAPT" add base.apk classes.dex >/dev/null )
else
  # AAPT2: link gera o APK base; zip adiciona o DEX sem usar o comando legado "aapt add".
  "$AAPT" link -o "$B/base.apk" -I "$AJAR" --manifest AndroidManifest.xml
  ( cd "$B" && zip -q -u base.apk classes.dex )
fi
if command -v zipalign >/dev/null 2>&1; then
  zipalign -f 4 "$B/base.apk" "$B/al.apk"
else
  echo "AVISO: zipalign indisponivel; seguindo sem alinhamento (APK ainda pode ser instalado)."
  cp "$B/base.apk" "$B/al.apk"
fi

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