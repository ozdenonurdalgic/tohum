# Geliştirme rolü

Önce `CLAUDE.md` ve `docs/istisare.md` içindeki terazi ve çerçeveyi bil; ürün kararları bunlara uymalı.

## Durum
Tasarım aşaması, kod yok. Platform: önce iOS; Mac uygulaması sonra (acele yok).

## Ürün ilkeleri
- Tek ekran, büyük kayıt düğmesi (ses ve foto). Yazmak zorunlu değil.
- Akış (feed), sayı, yüzde, seri, rozet, renk kalabalığı yok. Huzursuzluk veren her şeyden kaçın.
- Her açılışta en fazla bir soru; sonra "Bugünlük bu kadar, Allah'a emanet" ve kapanış. Zaman sınırı ya da sayaç yok: sınırı içerik koyar.
- **Kendini gereksiz kılma:** bırakma takvime göre değil hâle göre. Kullanıcı bir soruyu kendiliğinden tutarlı tartıyorsa o soru emekliye ayrılır (kural belirlenecek). Sonunda yalnız kayıt düğmesi kalır.
- Kullanım eğrisi: erken tepe, uzun ve yumuşak azalan kuyruk.
- **Yolculuk (git benzeri):** durak = kayıt + niyet notu + terazi işareti; dal = anlık perspektif; birleşme = bekletme ve teraziden geçiş; log = yol haritası. Kapanan dal silinmez.
- **İskele:** başlangıçta "nasip oldu" işaretleri geçici olarak var; kaldırma kararı kullanıcının, tarih yok.
- Yavaş katman değişikliği: bekletilir, gerekçe sorulur, onaylanır, eski sürüm saklanır.
- Uhrevî/dünyevî ağırlık haftalık yumuşak dalga olarak gösterilebilir; uyarı yalnız uzun süre bir uçta takılınca.
- Kullanıcı tarih koymaz; yalnız dış zorunlu tarih alanı.
- Veri cihazda ve kullanıcının iCloud'unda; dışarı gönderilmez.

## Ses hattı
iCloud'da yer yok; aracı Claude. Uygulama sesleri kendi Documents klasörüne yazar → Claude `xcrun devicectl device copy from` ile cihazdan çeker → `afconvert -f WAVE -d LEI16@16000 -c 1` → `whisper-cli -m ~/.whisper/ggml-large-v3-turbo-q5_0.bin -l tr -nt -np -f x.wav` → anlamdan sade amaçlar çıkarıp veriye yazar → commit. Türkçe içindeki İngilizce kelimeler büyük ölçüde doğru çıkıyor (test edildi); hatalar düzeltilmez, anlamdan çalışılır.

## Açık konular
Veri biçimi, soru emekliliği kuralı, devicectl ile çekmenin denenmesi.
