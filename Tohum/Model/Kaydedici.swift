import AVFoundation
import Observation

@MainActor @Observable
final class Kaydedici {
    private(set) var kayitta = false
    private var kayit: AVAudioRecorder?

    func baslat() async {
        guard await AVAudioApplication.requestRecordPermission() else { return }
        let oturum = AVAudioSession.sharedInstance()
        try? oturum.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? oturum.setActive(true)
        // 16 kHz tek kanal: Mac'te whisper'a doğrudan uygun.
        let ayar: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
        ]
        kayit = try? AVAudioRecorder(url: Defter.yeniDosya(uzanti: "m4a"), settings: ayar)
        kayitta = kayit?.record() ?? false
    }

    func bitir() -> URL? {
        guard let k = kayit else { return nil }
        k.stop()
        kayit = nil
        kayitta = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        return k.url
    }
}
