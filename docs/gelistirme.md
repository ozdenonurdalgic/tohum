# Geliştirme rolü

Önce `CLAUDE.md` ve `docs/istisare.md` içindeki terazi ve çerçeveyi bil; ürün kararları bunlara uymalı.

## Durum
İlk iskelet (0.1). Platform: önce iOS (com.ozden.tohum); Mac sonra. Telefona `bash derle.sh` (xcodegen + "Akşam"a yükleme). Ücretsiz profil en fazla 3 uygulama. Kod Bağ modül kurallarına uygun tutulur (Bundle.main yok, UserDefaults.standard yok) ki ileride TohumKit olabilsin.

## Kod
- `Gorunum/AnaEkran`: tek ekran. Mikrofon ya da kamera bir **hâtır** açar; birden çok ses/foto eklenir (üstte küçük sıra) → Kaydet ya da Vazgeç (yalnız kaydetmeden önce, onaylı). Kaydedilen hâtır silinmez. Ardından (açılışta bir kez) terazi sorusu: o anki his, hüküm değil; asıl tartı istişarede. Kapanış: "Yeni hâtır" · "Yol". Gizli kapı: sağ üst köşeye 3 sn basılı tutmak Yol ekranını açar. `Tema` renkleri logo ile aynı.
- `Gorunum/YolEkrani`: salt okunur. Üstte üç simgeli sekme (damla · yaprak · elmas); satır = `KonuIsareti` (konu simgesi + renk; ana dolu, yan çerçeve; bırakılan soluk, ekilen filizli) + kısa başlık + tarih; dokununca ayrıntı, bağlı öğeler, İstişare (`MetinEkrani`, sade markdown). Yazıyı az tut.
- `Model/Kese`: `yol/kese.json` modeli ve konu → simge/renk. Değerler `arac/kese_denetle.py` ile aynı tutulmalı.
- `Model/Defter`: taslak `Documents/tohum/taslak/NN.m4a|jpg` (kapanırsa sürer) → `hatir/<yyyyMMdd-HHmmss>/`; `hatirlar.jsonl` (Hatir: zaman, id, parcalar, soru, cevap). İlk kayıt eski biçimde: kökte `20261021-100829.m4a` + `duraklar.jsonl`.
- `Model/Kaydedici`: AAC 16 kHz mono. `Model/Terazi`: 3 niyet + 3 karar sorusu.
- `arac/cek.sh`: telefondan `gelen/`e çeker, yeni sesleri (alt klasörler dahil) `.txt` yapar (git'te değil). `arac/gonder.sh`: `yol/` → telefon.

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
- Veri cihazda; yalnız Claude Mac'e çeker, dışarı gönderilmez.

## Ses hattı
iCloud'da yer yok; aracı Claude. Uygulama sesleri kendi Documents klasörüne yazar → Claude `xcrun devicectl device copy from` ile cihazdan çeker → `afconvert -f WAVE -d LEI16@16000 -c 1` → `whisper-cli -m ~/.whisper/ggml-large-v3-turbo-q5_0.bin -l tr -nt -np -f x.wav` → anlamdan sade amaçlar çıkarıp veriye yazar → commit. Türkçe içindeki İngilizce kelimeler büyük ölçüde doğru çıkıyor (test edildi); hatalar düzeltilmez, anlamdan çalışılır.

## Açık konular
"Bırakıldı" işareti (istişarede, yol/hatirlar.md'de); uygulama simgesi (logo.svg → PNG).
