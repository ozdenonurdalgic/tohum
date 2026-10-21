import SwiftUI

/// yol/kese.json: hâtırlar ve onlardan süzülen tohum ve hipotezler. Claude istişareden sonra yazar.
/// Her öğe dört eksenle işaretlenir: tür (sekme), konu (simge + renk), ağırlık (dolu/çerçeve), durum (soluk/filiz).
struct Kese: Codable {
    var ogeler: [Oge] = []

    enum Tur: String, Codable, CaseIterable {
        case hatir, tohum, hipotez
        var ad: String {
            switch self { case .hatir: "Hâtırlar"; case .tohum: "Tohumlar"; case .hipotez: "Hipotezler" }
        }
        var simge: String {
            switch self { case .hatir: "drop"; case .tohum: "leaf"; case .hipotez: "diamond" }
        }
    }

    enum Konu: String, Codable {
        case kainat, ilim, nefis, ibadet, insanlar, dunya
        var ad: String {
            switch self {
            case .kainat: "Kâinat"; case .ilim: "İlim"; case .nefis: "Nefis ve kalp"
            case .ibadet: "İbadet"; case .insanlar: "İnsanlar ve sadaka"; case .dunya: "Dünya işi"
            }
        }
        var simge: String {
            switch self {
            case .kainat: "atom"; case .ilim: "function"; case .nefis: "heart"
            case .ibadet: "moon.stars"; case .insanlar: "person.2"; case .dunya: "house"
            }
        }
        var renk: Color {
            switch self {
            case .kainat: Tema.renk(0x6B7FA0, 0x9AAAC6)
            case .ilim: Tema.renk(0x8A7AA8, 0xB2A5CC)
            case .nefis: Tema.renk(0xA8705E, 0xC9937F)
            case .ibadet: Tema.filiz
            case .insanlar: Tema.renk(0xB08A3E, 0xD1AE62)
            case .dunya: Tema.renk(0x7D7468, 0xA89E90)
            }
        }
    }

    enum Agirlik: String, Codable { case ana, yan }
    enum Durum: String, Codable { case kesede, ekildi, birakildi }

    struct Oge: Codable, Identifiable {
        var id: String
        var tur: Tur
        var baslik: String          // en fazla 4 kelime
        var konu: Konu
        var agirlik: Agirlik
        var durum: Durum
        var tarih: String           // yyyy-MM-dd
        var bag: [String]?
        var istisare: String?       // yol/ altındaki tarihli .md
        var ayrinti: String?

        var kisaTarih: String {
            let p = tarih.split(separator: "-")
            return p.count == 3 ? "\(p[2]).\(p[1])" : tarih
        }
    }

    static func oku() -> Kese {
        guard let v = try? Data(contentsOf: Defter.yol.appendingPathComponent("kese.json")) else { return Kese() }
        return (try? JSONDecoder().decode(Kese.self, from: v)) ?? Kese()
    }

    func oge(_ id: String) -> Oge? { ogeler.first { $0.id == id } }
}
