import Foundation

/// Kalbe gelen bir şey: bir ya da birkaç ses ve fotoğraf, (sorulduysa) terazi cevabı.
/// Kaynağına hüküm verilmez; kaydedilen hâtır silinmez (istişarede "bırakıldı" denebilir).
struct Hatir: Codable {
    var zaman: Date
    var id: String
    var parcalar: [String]
    var soru: String?
    var cevap: String?       // "hayır" | "biraz" | "evet" | nil (geçildi)
}

/// Her şey Documents/tohum altında, yalnız telefonda. Claude `devicectl` ile çeker (arac/cek.sh)
/// ve istişare notlarını yol/ altına gönderir (arac/gonder.sh).
enum Defter {
    static let kok = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("tohum", isDirectory: true)
    static let taslak = kok.appendingPathComponent("taslak", isDirectory: true)
    static let yol = kok.appendingPathComponent("yol", isDirectory: true)
    private static let hatirlar = kok.appendingPathComponent("hatir", isDirectory: true)
    private static let log = kok.appendingPathComponent("hatirlar.jsonl")
    private static let fm = FileManager.default

    /// Kaydedilmemiş taslak parçaları (uygulama kapanmışsa kaldığı yerden sürer).
    static var taslakParcalari: [String] {
        ((try? fm.contentsOfDirectory(atPath: taslak.path)) ?? []).sorted()
    }

    static func yeniParca(uzanti: String) -> URL {
        try? fm.createDirectory(at: taslak, withIntermediateDirectories: true)
        let sira = String(format: "%02d", taslakParcalari.count + 1)
        return taslak.appendingPathComponent("\(sira).\(uzanti)")
    }

    /// Taslağı hatir/<id>/ altına taşır.
    static func kaydet() -> Hatir? {
        let parcalar = taslakParcalari
        guard !parcalar.isEmpty else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMdd-HHmmss"
        let id = f.string(from: .now)
        try? fm.createDirectory(at: hatirlar, withIntermediateDirectories: true)
        guard (try? fm.moveItem(at: taslak, to: hatirlar.appendingPathComponent(id))) != nil else { return nil }
        return Hatir(zaman: .now, id: id, parcalar: parcalar)
    }

    static func vazgec() { try? fm.removeItem(at: taslak) }

    static func ekle(_ hatir: Hatir) {
        let k = JSONEncoder()
        k.dateEncodingStrategy = .iso8601
        guard var satir = try? k.encode(hatir) else { return }
        satir.append(0x0A)
        if let h = try? FileHandle(forWritingTo: log) {
            h.seekToEndOfFile(); h.write(satir); try? h.close()
        } else {
            try? satir.write(to: log)
        }
    }
}
