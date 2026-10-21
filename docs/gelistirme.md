# Geliştirme rolü

Önce `CLAUDE.md` ve `docs/istisare.md` içindeki terazi ve çerçeveyi bil; ürün kararları bunlara uymalı.

## Durum
Tasarım aşaması, kod yok. Platform: iOS (teyit edilecek).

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
Uygulama → iCloud Drive `Tohum/ses/*.m4a` (taslak) → Mac'te whisper.cpp → Claude anlamdan sade amaçlar çıkarıp veriye yazar → commit.

## Açık konular
Platform teyidi, veri biçimi, soru emekliliği kuralı, iCloud klasör yolu, whisper.cpp kurulumu.
