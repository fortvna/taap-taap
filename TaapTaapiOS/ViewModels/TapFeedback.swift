import AVFoundation
#if os(iOS)
import UIKit
#else
import AppKit
#endif

@MainActor
final class TapFeedback {
    static let soundKey = "taap.soundEnabled"
    static let hapticsKey = "taap.hapticsEnabled"

    private let hitSound: AVAudioPlayer?
    private let missSound: AVAudioPlayer?
    #if os(iOS)
    private let hitHaptic = UIImpactFeedbackGenerator(style: .rigid)
    private let missHaptic = UINotificationFeedbackGenerator()
    #endif

    init() {
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        #endif
        hitSound = Self.load("TapHit")
        missSound = Self.load("TapMiss")
        #if os(iOS)
        hitHaptic.prepare()
        missHaptic.prepare()
        #endif
    }

    private static func load(_ name: String) -> AVAudioPlayer? {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle.main
        #endif
        guard let data = NSDataAsset(name: NSDataAsset.Name(name), bundle: bundle)?.data,
              let player = try? AVAudioPlayer(data: data) else { return nil }
        player.prepareToPlay()
        return player
    }

    func play(hit: Bool) {
        if UserDefaults.standard.object(forKey: Self.soundKey) as? Bool ?? true {
            let sound = hit ? hitSound : missSound
            sound?.currentTime = 0
            sound?.play()
        }
        #if os(iOS)
        if UserDefaults.standard.object(forKey: Self.hapticsKey) as? Bool ?? true {
            if hit {
                hitHaptic.impactOccurred()
                hitHaptic.prepare()
            } else {
                missHaptic.notificationOccurred(.error)
                missHaptic.prepare()
            }
        }
        #endif
    }
}
