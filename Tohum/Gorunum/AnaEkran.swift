import SwiftUI

/// Tek ekran: kaydet → (açılışta bir kez) bir soru → kapanış.
struct AnaEkran: View {
    private enum Hal { case bekle, soru(Durak), kapanis }

    @State private var hal = Hal.bekle
    @State private var kaydedici = Kaydedici()
    @State private var kameraAcik = false
    @State private var soruSoruldu = false   // her açılışta en fazla bir soru

    var body: some View {
        ZStack {
            Tema.zemin.ignoresSafeArea()
            switch hal {
            case .bekle: kayitGorunumu
            case .soru(let d): soruGorunumu(d)
            case .kapanis: kapanisGorunumu
            }
        }
        .animation(.easeInOut(duration: 0.4), value: halAdi)
        .fullScreenCover(isPresented: $kameraAcik) {
            Kamera { resim in
                kameraAcik = false
                if let veri = resim?.jpegData(compressionQuality: 0.7) {
                    let url = Defter.yeniDosya(uzanti: "jpg")
                    try? veri.write(to: url)
                    kaydedildi(Durak(zaman: .now, tur: "foto", dosya: url.lastPathComponent))
                }
            }
            .ignoresSafeArea()
        }
    }

    private var halAdi: Int {
        switch hal { case .bekle: 0; case .soru: 1; case .kapanis: 2 }
    }

    private var kayitGorunumu: some View {
        VStack(spacing: 40) {
            Spacer()
            Button {
                if kaydedici.kayitta {
                    if let url = kaydedici.bitir() {
                        kaydedildi(Durak(zaman: .now, tur: "ses", dosya: url.lastPathComponent))
                    }
                } else {
                    Task { await kaydedici.baslat() }
                }
            } label: {
                Image(systemName: kaydedici.kayitta ? "stop.fill" : "mic.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(Tema.zemin)
                    .frame(width: 160, height: 160)
                    .background(Circle().fill(kaydedici.kayitta ? Tema.toprak : Tema.filiz))
            }
            .accessibilityLabel(kaydedici.kayitta ? "Kaydı bitir" : "Sesle kaydet")

            Button { kameraAcik = true } label: {
                Image(systemName: "camera")
                    .font(.title2)
                    .foregroundStyle(Tema.filiz)
                    .frame(width: 64, height: 64)
            }
            .accessibilityLabel("Fotoğrafla kaydet")
            .opacity(kaydedici.kayitta ? 0 : 1)
            Spacer()
        }
    }

    private func soruGorunumu(_ durak: Durak) -> some View {
        VStack(spacing: 32) {
            Spacer()
            Text(durak.soru ?? "")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(Tema.yazi)
                .padding(.horizontal, 32)
            HStack(spacing: 16) {
                ForEach(["hayır", "biraz", "evet"], id: \.self) { c in
                    Button(c.capitalized) { cevapla(durak, c) }
                        .buttonStyle(.bordered)
                        .tint(Tema.filiz)
                }
            }
            Button("Geç") { cevapla(durak, nil) }
                .font(.footnote)
                .foregroundStyle(Tema.soluk)
            Spacer()
        }
    }

    private var kapanisGorunumu: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("Bugünlük bu kadar.")
            Text("Allah'a emanet.")
            Spacer()
            Button("Yeni kayıt") { hal = .bekle }
                .font(.footnote)
                .foregroundStyle(Tema.soluk)
                .padding(.bottom, 24)
        }
        .font(.title3)
        .foregroundStyle(Tema.yazi)
    }

    private func kaydedildi(_ durak: Durak) {
        if soruSoruldu {
            Defter.ekle(durak)
            hal = .kapanis
        } else {
            soruSoruldu = true
            var d = durak
            d.soru = Terazi.rastgele
            hal = .soru(d)
        }
    }

    private func cevapla(_ durak: Durak, _ cevap: String?) {
        var d = durak
        d.cevap = cevap
        Defter.ekle(d)
        hal = .kapanis
    }
}

enum Tema {
    static let zemin = renk(0xF4EFE6, 0x1E1B17)
    static let filiz = renk(0x5B7F4A, 0x8FB574)
    static let toprak = renk(0x8A6A45, 0xB08D63)
    static let yazi = renk(0x3A352E, 0xE8E2D6)
    static let soluk = renk(0x9A9284, 0x7D766A)

    private static func renk(_ acik: UInt32, _ koyu: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? hex(koyu) : hex(acik) })
    }

    private static func hex(_ v: UInt32) -> UIColor {
        UIColor(red: CGFloat(v >> 16 & 0xFF) / 255, green: CGFloat(v >> 8 & 0xFF) / 255,
                blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }
}
