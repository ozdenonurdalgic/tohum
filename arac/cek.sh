#!/bin/bash
# Telefondaki Tohum kayıtlarını gelen/ altına çeker; yeni sesleri yazıya çevirir (gelen/*.txt).
cd "$(dirname "$0")/.."
CIHAZ="${CIHAZ:-Akşam}"
KIMLIK=$(xcrun devicectl list devices 2>/dev/null | awk -v a="$CIHAZ" '$1==a' | grep -oE '[0-9A-F]{8}-[0-9A-F]{16}' | head -1)
[ -z "$KIMLIK" ] && { echo "Cihaz bulunamadı: $CIHAZ"; exit 1; }
mkdir -p gelen
xcrun devicectl device copy from --device "$KIMLIK" --domain-type appDataContainer \
  --domain-identifier com.ozden.tohum --source Documents/tohum --destination gelen >/dev/null 2>&1 \
  || { echo "Çekilemedi (henüz kayıt yok olabilir)."; exit 1; }
find gelen -name "*.m4a" | sort | while read -r m; do
  t="${m%.m4a}.txt"; [ -e "$t" ] && continue
  afconvert -f WAVE -d LEI16@16000 -c 1 "$m" /tmp/tohum.wav && \
  whisper-cli -m ~/.whisper/ggml-large-v3-turbo-q5_0.bin -l tr -nt -np -f /tmp/tohum.wav 2>/dev/null > "$t"
  echo "yazıya çevrildi: $t"
done
