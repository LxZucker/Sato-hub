#!/#!/data/data/com.termux/files/usr/bin/bash
set -e
CAMP="${1:?uso: bash build.sh <campanha> <base>}"
BASE="${2:?faltou a base}"
AJAR=""
for c in "./android.jar" "$HOME/android-sdk/platforms/android-34/android.jar"; do
  [ -f "$c" ] && AJAR="$c" && break
done
[ -n "$AJAR" ] || { echo "falta android.jar na pasta do projeto"; exit 1; }
B="build/$CAMP"
rm -rf "$B"; mkdir -p "$B/classes" data/apk

sed -e "s|__BASE__|$BASE|g" -e "s|__CAMP__|$CAMP|g" src/MainActivity.java > "$B/MainActivity.java"
ecj -source 8 -target 8 -cp "$AJAR" -d "$B/classes" "$B/MainActivity.java"
dx --dex --output="$B/classes.dex" "$B/classes"
aapt package -f -M AndroidManifest.xml -I "$AJAR" -F "$B/base.apk"
( cd "$B" && aapt add base.apk classes.dex )
zipalign -f 4 "$B/base.apk" "$B/al.apk"
[ -f "$HOME/.qrx.keystore" ] || keytool -genkeypair -keystore "$HOME/.qrx.keystore" \
  -alias qrx -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass qrx123 -keypass qrx123 -dname "CN=qrx" >/dev/null 2>&1
apksigner sign --ks "$HOME/.qrx.keystore" --ks-pass pass:qrx123 --key-pass pass:qrx123 \
  --out "data/apk/$CAMP.apk" "$B/al.apk"
echo "$BASE" > "data/apk/$CAMP.base"
echo "ok: data/apk/$CAMP.apk"