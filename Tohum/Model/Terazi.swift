/// Değişmez çekirdek: üç eksen, iki yüz (bkz. docs/istisare.md).
enum Terazi {
    static let niyet = [
        "Bunda Allah rızası mı var, yoksa haz, övülme, görünme mi?",
        "Bu, seni Allah'a yaklaştırma isteği taşıyor mu?",
        "Bu, insana ve doğaya fayda gözetiyor mu?",
    ]
    static let karar = [
        "Bu, seni harama ya da şüpheliye yaklaştırır mı?",
        "Bu, namaz vaktini ya da huzurunu daraltır mı?",
        "Bu, sadaka imkânını azaltır mı?",
    ]
    static var rastgele: String { (niyet + karar).randomElement()! }
}
