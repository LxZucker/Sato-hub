#!/data/data/com.termux/files/usr/bin/bash
# Sato-hub / ax — build de APK no Termux
# uso: bash build.sh <campanha> <base>

set -euo pipefail

cd "$(dirname "$0")"

CAMP="${1:?uso: bash build.sh <campanha> <base>}"
BASE="${2:?faltou a base}"

die() { echo "ERRO: $*" >&2; exit 1; }

# ---------- toolchain ----------
# >>> CORRIGIDO: so aceita jar que realmente tenha os stubs de lambda.
# Um android.jar velho/truncado passa por "arquivo existe" mas quebra o javac
# em qualquer lambda com "cannot find symbol: metafactory".
jar_ok() {
  local j="$1"
  [ -f "$j" ] || return 1
  javap -classpath "$j" android.app.Activity >/dev/null 2>&1 || return 1
  javap -classpath "$j" java.lang.invoke.LambdaMetafactory 2>/dev/null \
    | grep -q 'metafactory'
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
[ -n "$AJAR" ] || die "nenhum android.jar valido (com LambdaMetafactory.metafactory) encontrado.
Baixe um android.jar de API 34+ e salve como ./android.jar na pasta do projeto."

echo "usando jar: $AJAR"

# O Termux ARM64 atual pode fornecer AAPT2 sem o comando legado aapt.
# >>> CORRIGIDO: detecta pelo nome do binario. O teste antigo por "version"
# casava com a string "(aapt)" do proprio aapt2 e invertia os ramos.
AAPT=""
if command -v aapt >/dev/null 2>&1; then
  AAPT="$(command -v aapt)"
  AAPT2=0
elif command -v aapt2 >/dev/null 2>&1; then
  AAPT="$(command -v aapt2)"
  AAPT2=1
else
  die "AAPT nao encontrado -> pkg install aapt"
fi

for t in zip apksigner keytool javap; do
  command -v "$t" >/dev/null 2>&1 || die "$t nao encontrado -> pkg install zip apksigner openjdk-21"
done

# zipalign nao existe em alguns repositorios Termux ARM64. Ele e recomendado,
# mas nao e obrigatorio para instalar/assinar o APK; sem ele usamos o APK base.

# >>> CORRIGIDO: d8 e obrigatorio nos dois caminhos (dx nao desugara lambda).
command -v d8 >/dev/null 2>&1 || die "d8 nao encontrado -> pkg install d8"

USAR_JAVAC=0
if command -v javac >/dev/null 2>&1; then
  USAR_JAVAC=1
elif command -v ecj >/dev/null 2>&1; then
  USAR_JAVAC=0
else
  die "sem compilador -> pkg install openjdk-21   (alternativa: pkg install ecj)"
fi

# ---------- build ----------
B="build/$CAMP"
rm -rf "$B"
mkdir -p "$B/classes" data/apk

sed -e "s|__BASE__|$BASE|g" -e "s|__CAMP__|$CAMP|g" src/MainActivity.java > "$B/MainActivity.java"

# >>> CORRIGIDO: --release 8 resolve java.* pela ct.sym do JDK (que tem
# LambdaMetafactory.metafactory) e usa o android.jar so para android.*.
# Sem -bootclasspath o jar velho deixa de ser fatal.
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

d8 --min-api 21 --lib "$AJAR" --output "$B" $(find "$B/classes" -name '*.class')

[ -f "$B/classes.dex" ] || die "nao gerou classes.dex"

if [ "$AAPT2" = 0 ]; then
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
  --min-sdk-version 21 --out "data/apk/$CAMP.apk" "$B/al.apk"

echo "$BASE" > "data/apk/$CAMP.base"
echo "ok: data/apk/$CAMP.apk"
