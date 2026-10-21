import SwiftUI

/// Tek ekran: hâtır aç (ses/foto, birden çok) → Kaydet → (açılışta bir kez) bir soru → kapanış.
struct AnaEkran: View {
    private enum Hal: Equatable {
        case kayit, soru(String), kapanis
    }

    @State private var hal = Hal.kayit
    @State private var parcalar = Defter.taslakParcalari
    @State private var kaydedici = Kaydedici()
    @State private var kameraAcik = false
    @State private var vazgecSor = false
    @State private var yolAcik = false
    @State private var bekleyen: Hatir?
    @State private var soruSoruldu = false   // her açılışta en fazla bir soru

    var body: some View {
        ZStack {
            Tema.zemin.ignoresSafeArea()
            switch hal {
            case .kayit: kayitGorunumu
            case .soru(let s): soruGorunumu(s)
            case .kapanis: kapanisGorunumu
            }
        }
        .animation(.easeInOut(duration: 0.4), value: hal)
        // Gizli kapı: sağ üst köşeye 3 sn basılı tutunca Yol açılır (kayıt gerekmeden).
        .overlay(alignment: .topTrailing) {
            Color.clear
                .frame(width: 88, height: 88)
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 3) { yolAcik = true }
                .accessibilityLabel("Yol")
        }
        .sensoryFeedback(.selection, trigger: yolAcik)
        .fullScreenCover(isPresented: $kameraAcik) {
            Kamera { resim in
                kameraAcik = false
                if let veri = resim?.jpegData(compressionQuality: 0.7) {
                    try? veri.write(to: Defter.yeniParca(uzanti: "jpg"))
                    parcalar = Defter.taslakParcalari
                }
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $yolAcik) { YolEkrani() }
    }

    private var kayitGorunumu: some View {
        VStack(spacing: 32) {
            parcaSirasi.frame(height: 64)
            Spacer()
            Button {
                if kaydedici.kayitta {
                    _ = kaydedici.bitir()
                    parcalar = Defter.taslakParcalari
                } else {
                    Task { await kaydedici.baslat(Defter.yeniParca(uzanti: "m4a")) }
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
            .accessibilityLabel("Fotoğraf ekle")
            .opacity(kaydedici.kayitta ? 0 : 1)
            Spacer()
            if !parcalar.isEmpty && !kaydedici.kayitta {
                VStack(spacing: 12) {
                    Button("Kaydet") { kaydet() }
                        .buttonStyle(.borderedProminent)
                        .tint(Tema.filiz)
                    Button("Vazgeç") { vazgecSor = true }
                        .font(.footnote)
                        .foregroundStyle(Tema.soluk)
                }
                .confirmationDialog("Bu hâtır kaydedilmeden kapansın mı?", isPresented: $vazgecSor,
                                    titleVisibility: .visible) {
                    Button("Kaydetmeden kapat", role: .destructive) {
                        Defter.vazgec()
                        parcalar = []
                    }
                }
            }
        }
        .padding(.vertical, 24)
    }

    /// Hâtıra eklenenler: ses için dalga simgesi, foto için küçük resim.
    private var parcaSirasi: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(parcalar, id: \.self) { p in
                    Group {
                        if p.hasSuffix(".jpg"), let r = UIImage(contentsOfFile: Defter.taslak.appendingPathComponent(p).path) {
                            Image(uiImage: r).resizable().scaledToFill()
                        } else {
                            Image(systemName: "waveform").foregroundStyle(Tema.filiz)
                        }
                    }
                    .frame(width: 56, height: 56)
                    .background(Tema.filiz.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private func soruGorunumu(_ soru: String) -> some View {
        VStack(spacing: 32) {
            Spacer()
            Text(soru)
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(Tema.yazi)
                .padding(.horizontal, 32)
            HStack(spacing: 16) {
                ForEach(["hayır", "biraz", "evet"], id: \.self) { c in
                    Button(c.capitalized) { cevapla(soru, c) }
                        .buttonStyle(.bordered)
                        .tint(Tema.filiz)
                }
            }
            Button("Geç") { cevapla(soru, nil) }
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
            HStack(spacing: 32) {
                Button("Yeni hâtır") { hal = .kayit }
                Button("Yol") { yolAcik = true }
            }
            .font(.footnote)
            .foregroundStyle(Tema.soluk)
            .padding(.bottom, 24)
        }
        .font(.title3)
        .foregroundStyle(Tema.yazi)
    }

    private func kaydet() {
        guard let h = Defter.kaydet() else { return }
        parcalar = []
        if soruSoruldu {
            Defter.ekle(h)
            hal = .kapanis
        } else {
            soruSoruldu = true
            bekleyen = h
            hal = .soru(Terazi.rastgele)
        }
    }

    private func cevapla(_ soru: String, _ cevap: String?) {
        if var h = bekleyen {
            h.soru = soru
            h.cevap = cevap
            Defter.ekle(h)
        }
        bekleyen = nil
        hal = .kapanis
    }
}

enum Tema {
    static let zemin = renk(0xF4EFE6, 0x1E1B17)
    static let filiz = renk(0x5B7F4A, 0x8FB574)
    static let toprak = renk(0x8A6A45, 0xB08D63)
    static let yazi = renk(0x3A352E, 0xE8E2D6)
    static let soluk = renk(0x9A9284, 0x7D766A)

    static func renk(_ acik: UInt32, _ koyu: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? hex(koyu) : hex(acik) })
    }

    private static func hex(_ v: UInt32) -> UIColor {
        UIColor(red: CGFloat(v >> 16 & 0xFF) / 255, green: CGFloat(v >> 8 & 0xFF) / 255,
                blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }
}
