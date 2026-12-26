
#!/data/data/com.termux/files/usr/bin/bash
# Sato-hub / ax — build de APK no Termux
# uso: bash build.sh <campanha> <base>

set -euo pipefail
cd "$(dirname "$0")"

CAMP="${1:?uso: bash build.sh <campanha> <base>}"
BASE="${2:?faltou a base}"

die() { echo "ERRO: $*" >&2; exit 1; }

# ---------- dependencias ----------
for t in zip apksigner keytool javap javac d8 od; do
  command -v "$t" >/dev/null 2>&1 || die "$t nao encontrado"
done

# ---------- android.jar ----------
jar_ok() {
  local j="$1"
  [ -f "$j" ] || return 1
  javap -classpath "$j" android.app.Activity >/dev/null 2>&1 || return 1
  javap -classpath "$j" java.lang.invoke.LambdaMetafactory 2>/dev/null |
    grep -q 'metafactory'
}

AJAR=""
while IFS= read -r c; do
  [ -n "$c" ] || continue
  if jar_ok "$c"; then
    AJAR="$(cd "$(dirname "$c")" && pwd)/$(basename "$c")"
    break
  fi
done < <(
  {
    [ -n "${ANDROID_JAR:-}" ] && echo "$ANDROID_JAR"
    echo "$PWD/android.jar"
    find "$PWD" -maxdepth 1 -name 'android-*.jar' 2>/dev/null
    find "$HOME/android-sdk/platforms" -name android.jar 2>/dev/null | sort -Vr
  }
)

[ -n "$AJAR" ] || die "android.jar valido nao encontrado"

echo "usando jar: $AJAR"

# ---------- aapt ----------
acha_aapt2() {
  local c
  while IFS= read -r c; do
    [ -n "$c" ] && [ -x "$c" ] || continue
    "$c" version >/dev/null 2>&1 && {
      printf '%s\n' "$c"
      return 0
    }
  done < <(
    command -v aapt2 2>/dev/null
    echo "${PREFIX:-/data/data/com.termux/files/usr}/bin/aapt2"
    find "$HOME/android-sdk" -name aapt2 -type f 2>/dev/null | sort -Vr
  )
  return 1
}

AAPT=""
AAPT2=0

if AAPT="$(acha_aapt2)"; then
  AAPT2=1
elif command -v aapt >/dev/null 2>&1 && aapt v >/dev/null 2>&1; then
  AAPT="$(command -v aapt)"
else
  die "aapt2 nao encontrado. Instale com: pkg install aapt2"
fi

echo "usando aapt: $AAPT (aapt2=$AAPT2)"

# ---------- apktool ----------
MANIFEST="AndroidManifest.xml"
[ -f "$MANIFEST" ] || die "AndroidManifest.xml nao encontrado"

FIRST_BYTE="$(od -An -t u1 -N1 "$MANIFEST" | tr -d ' ')"

TMP=""

if [ "$FIRST_BYTE" != "60" ]; then
  echo "Manifest binario detectado."

  command -v apktool >/dev/null 2>&1 ||
    die "apktool nao encontrado. Instale: pkg install apktool"

  TMP="$(mktemp -d)"
  trap '[ -n "${TMP:-}" ] && rm -rf "$TMP"' EXIT

  mkdir -p "$TMP/input"
  cp "$MANIFEST" "$TMP/input/AndroidManifest.xml"

  (
    cd "$TMP/input"
    zip -q "$TMP/manifest.apk" AndroidManifest.xml
  )

  echo "Decodificando Manifest..."

  apktool d -f -r -s "$TMP/manifest.apk" \
    -o "$TMP/decoded" ||
    die "nao foi possivel decodificar o Manifest"

  [ -s "$TMP/decoded/AndroidManifest.xml" ] ||
    die "Manifest decodificado vazio"

  MANIFEST="$TMP/decoded/AndroidManifest.xml"

  echo "Manifest convertido para XML."
else
  echo "Manifest XML de texto detectado."
fi

# ---------- compilador ----------
USAR_JAVAC=0

if command -v javac >/dev/null 2>&1; then
  USAR_JAVAC=1
elif command -v ecj >/dev/null 2>&1; then
  USAR_JAVAC=0
else
  die "sem compilador Java"
fi

# ---------- build ----------
B="build/$CAMP"

rm -rf "$B"
mkdir -p "$B/classes" data/apk

sed -e "s|__BASE__|$BASE|g" \
    -e "s|__CAMP__|$CAMP|g" \
    src/MainActivity.java > "$B/MainActivity.java"

echo "Compilando Java..."

if [ "$USAR_JAVAC" = 1 ] && javac --release 8 -version >/dev/null 2>&1; then
  javac --release 8 -Xlint:-options -encoding UTF-8 \
    -classpath "$AJAR" -d "$B/classes" "$B/MainActivity.java"
elif [ "$USAR_JAVAC" = 1 ]; then
  javac -source 8 -target 8 -Xlint:-options -encoding UTF-8 \
    -classpath "$AJAR" -d "$B/classes" "$B/MainActivity.java"
else
  ecj -source 8 -target 8 -encoding UTF-8 \
    -cp "$AJAR" -d "$B/classes" "$B/MainActivity.java"
fi

echo "Gerando DEX..."

d8 --min-api 21 --lib "$AJAR" \
  --output "$B" $(find "$B/classes" -name '*.class')

[ -f "$B/classes.dex" ] || die "classes.dex nao foi gerado"

# ---------- empacotamento ----------
echo "Gerando APK base..."

if [ "$AAPT2" = 0 ]; then
  "$AAPT" package -f -M "$MANIFEST" \
    -I "$AJAR" -F "$B/base.apk"

  (cd "$B" && "$AAPT" add base.apk classes.dex >/dev/null)
else
  "$AAPT" link -o "$B/base.apk" \
    -I "$AJAR" --manifest "$MANIFEST"

  (cd "$B" && zip -q -u base.apk classes.dex)
fi

[ -s "$B/base.apk" ] || die "APK base nao foi criado"

# ---------- alinhamento ----------
if command -v zipalign >/dev/null 2>&1; then
  zipalign -f 4 "$B/base.apk" "$B/al.apk"
else
  echo "AVISO: zipalign indisponivel."
  cp "$B/base.apk" "$B/al.apk"
fi

# ---------- assinatura ----------
KS="$HOME/.qrx.keystore"

if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -storetype PKCS12 \
    -alias qrx -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass qrx123 -keypass qrx123 \
    -dname "CN=qrx" >/dev/null 2>&1
fi

echo "Assinando APK..."

apksigner sign \
  --ks "$KS" \
  --ks-pass pass:qrx123 \
  --key-pass pass:qrx123 \
  --min-sdk-version 21 \
  --out "data/apk/$CAMP.apk" "$B/al.apk"

apksigner verify "data/apk/$CAMP.apk" ||
  die "falha na verificacao da assinatura"

echo "$BASE" > "data/apk/$CAMP.base"

echo
echo "================================"
echo " BUILD CONCLUIDO"
echo " APK: data/apk/$CAMP.apk"
echo "================================"
