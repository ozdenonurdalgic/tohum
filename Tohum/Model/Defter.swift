import Foundation

/// Yolculuğun bir durağı: bir kayıt ve (sorulduysa) terazi cevabı.
struct Durak: Codable {
    var zaman: Date
    var tur: String          // "ses" | "foto"
    var dosya: String
    var soru: String?
    var cevap: String?       // "hayır" | "biraz" | "evet" | nil (geçildi)
}

/// Her şey Documents/tohum altında, yalnız telefonda. Claude `devicectl` ile Mac'e çeker.
enum Defter {
    static let kok = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("tohum", isDirectory: true)
    private static let log = kok.appendingPathComponent("duraklar.jsonl")

    static func yeniDosya(uzanti: String) -> URL {
        try? FileManager.default.createDirectory(at: kok, withIntermediateDirectories: true)
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMdd-HHmmss"
        return kok.appendingPathComponent("\(f.string(from: .now)).\(uzanti)")
    }

    static func ekle(_ durak: Durak) {
        let k = JSONEncoder()
        k.dateEncodingStrategy = .iso8601
        guard var satir = try? k.encode(durak) else { return }
        satir.append(0x0A)
        if let h = try? FileHandle(forWritingTo: log) {
            h.seekToEndOfFile(); h.write(satir); try? h.close()
        } else {
            try? satir.write(to: log)
        }
    }
}
