import SwiftUI

/// Claude'un istişare sonrası gönderdiği yol/*.md dosyalarını yalnız okumak için gösterir.
struct YolEkrani: View {
    private static let keseler = [("hatirlar", "Hâtırlar"), ("tohumlar", "Tohumlar"), ("hipotezler", "Hipotezler")]

    private var dosyalar: [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: Defter.yol.path)) ?? [])
            .filter { $0.hasSuffix(".md") && $0 != "README.md" }
    }

    private var istisareler: [String] {
        dosyalar.filter { $0.first?.isNumber == true }.sorted(by: >)
    }

    var body: some View {
        NavigationStack {
            List {
                if dosyalar.isEmpty {
                    Text("Henüz bir şey yok.").foregroundStyle(Tema.soluk)
                }
                Section {
                    ForEach(Self.keseler.filter { dosyalar.contains("\($0.0).md") }, id: \.0) { k in
                        NavigationLink(k.1) { MetinEkrani(dosya: "\(k.0).md") }
                    }
                }
                if !istisareler.isEmpty {
                    Section("İstişareler") {
                        ForEach(istisareler, id: \.self) { d in
                            NavigationLink(MetinEkrani.baslik(d)) { MetinEkrani(dosya: d) }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Tema.zemin)
            .navigationTitle("Yol")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(Tema.filiz)
    }
}

/// Sade markdown: başlıklar, madde işaretleri, satır içi vurgu.
struct MetinEkrani: View {
    let dosya: String

    static func satirlar(_ d: String) -> [String] {
        let metin = (try? String(contentsOf: Defter.yol.appendingPathComponent(d), encoding: .utf8)) ?? ""
        return metin.components(separatedBy: "\n")
    }

    static func baslik(_ d: String) -> String {
        let ilk = satirlar(d).first { $0.hasPrefix("# ") } ?? d
        return String(ilk.drop(while: { $0 == "#" || $0 == " " }))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(Self.satirlar(dosya).enumerated()), id: \.offset) { _, s in
                    satir(s)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Tema.zemin)
        .foregroundStyle(Tema.yazi)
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
