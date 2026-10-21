#!/bin/bash
# yol/*.md dosyalarını telefondaki Tohum'a gönderir (Yol ekranında okunur).
cd "$(dirname "$0")/.."
python3 -I arac/kese_denetle.py || exit 1
CIHAZ="${CIHAZ:-Akşam}"
KIMLIK=$(xcrun devicectl list devices 2>/dev/null | awk -v a="$CIHAZ" '$1==a' | grep -oE '[0-9A-F]{8}-[0-9A-F]{16}' | head -1)
[ -z "$KIMLIK" ] && { echo "Cihaz bulunamadı: $CIHAZ"; exit 1; }
xcrun devicectl device copy to --device "$KIMLIK" --domain-type appDataContainer \
  --domain-identifier com.ozden.tohum --source yol --destination Documents/tohum/yol >/dev/null \
  && echo "Yol gönderildi."
