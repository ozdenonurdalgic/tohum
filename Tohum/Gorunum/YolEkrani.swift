import SwiftUI

/// Claude'un istişare sonrası gönderdiği yol/kese.json ve tarihli istişareleri yalnız okumak için gösterir.
struct YolEkrani: View {
    @State private var tur = Kese.Tur.hatir
    private let kese = Kese.oku()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Tür", selection: $tur) {
                    ForEach(Kese.Tur.allCases, id: \.self) { t in
                        Image(systemName: t.simge).accessibilityLabel(t.ad).tag(t)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)

                let ogeler = kese.ogeler.filter { $0.tur == tur }
                if ogeler.isEmpty {
                    Spacer()
                    Image(systemName: tur.simge).font(.largeTitle).foregroundStyle(Tema.soluk.opacity(0.5))
                    Spacer()
                } else {
                    List(ogeler) { o in
                        NavigationLink { OgeEkrani(oge: o, kese: kese) } label: { OgeSatiri(oge: o) }
                            .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Tema.zemin)
            .navigationTitle(tur.ad)
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(Tema.filiz)
    }
}

/// Konu simgesi; ana ağırlıkta dolu, yanda çerçeveli. Bırakılan soluk, ekilen filizli.
struct KonuIsareti: View {
    let oge: Kese.Oge
    var boy: CGFloat = 36

    var body: some View {
        let r = oge.konu.renk
        let ana = oge.agirlik == .ana
        Image(systemName: oge.konu.simge)
            .font(.system(size: boy * 0.45))
            .foregroundStyle(ana ? Tema.zemin : r)
            .frame(width: boy, height: boy)
            .background(Circle().fill(ana ? r : .clear))
            .overlay(Circle().stroke(r, lineWidth: 1.5))
            .overlay(alignment: .bottomTrailing) {
                if oge.durum == .ekildi {
                    Image(systemName: "leaf.fill").font(.system(size: boy * 0.3)).foregroundStyle(Tema.filiz)
                }
            }
            .opacity(oge.durum == .birakildi ? 0.35 : 1)
            .accessibilityLabel(oge.konu.ad)
    }
}

private struct OgeSatiri: View {
    let oge: Kese.Oge

    var body: some View {
        HStack(spacing: 14) {
            KonuIsareti(oge: oge)
            Text(oge.baslik).foregroundStyle(Tema.yazi)
            Spacer()
            Text(oge.kisaTarih).font(.caption).foregroundStyle(Tema.soluk)
        }
        .padding(.vertical, 4)
    }
}

private struct OgeEkrani: View {
    let oge: Kese.Oge
    let kese: Kese

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 16) {
                    KonuIsareti(oge: oge, boy: 56)
                    Text(oge.baslik).font(.title2.weight(.semibold))
                }
                if let a = oge.ayrinti {
                    MarkdownMetin(satirlar: a.components(separatedBy: "\n"))
                }
                let baglar = (oge.bag ?? []).compactMap(kese.oge)
                if !baglar.isEmpty {
                    HStack(spacing: 12) {
                        ForEach(baglar) { b in
                            NavigationLink { OgeEkrani(oge: b, kese: kese) } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: b.tur.simge).font(.caption)
                                    KonuIsareti(oge: b, boy: 28)
                                }
                            }
                            .accessibilityLabel(b.baslik)
                        }
                    }
                    .foregroundStyle(Tema.soluk)
                }
                if let i = oge.istisare {
                    NavigationLink("İstişare") { MetinEkrani(dosya: i) }.font(.footnote)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Tema.zemin)
        .foregroundStyle(Tema.yazi)
    }
}

/// Tarihli istişare dosyası.
struct MetinEkrani: View {
    let dosya: String

    var body: some View {
        let metin = (try? String(contentsOf: Defter.yol.appendingPathComponent(dosya), encoding: .utf8)) ?? ""
        ScrollView {
            MarkdownMetin(satirlar: metin.components(separatedBy: "\n"))
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Tema.zemin)
        .foregroundStyle(Tema.yazi)
    }
}

/// Sade markdown: başlıklar, madde işaretleri, satır içi vurgu.
struct MarkdownMetin: View {
    let satirlar: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, s in satir(s) }
        }
    }

    @ViewBuilder private func satir(_ s: String) -> some View {
        if s.hasPrefix("# ") {
            Text(vurgulu(String(s.dropFirst(2)))).font(.title2.weight(.semibold))
        } else if s.hasPrefix("## ") {
            Text(vurgulu(String(s.dropFirst(3)))).font(.headline).padding(.top, 12)
        } else if s.hasPrefix("- ") {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("·")
                Text(vurgulu(String(s.dropFirst(2))))
            }
        } else if !s.isEmpty {
            Text(vurgulu(s))
        }
    }

    private func vurgulu(_ s: String) -> AttributedString {
        (try? AttributedString(markdown: s)) ?? AttributedString(s)
    }
}
