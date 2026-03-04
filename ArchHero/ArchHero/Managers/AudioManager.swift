import AVFoundation
import SpriteKit

class AudioManager {

    static let shared = AudioManager()
    private var isMuted: Bool = false

    private init() {}

    var muted: Bool {
        get { isMuted }
        set { isMuted = newValue }
    }

    // Play action sounds through SpriteKit nodes
    func playHitSound(on node: SKNode) {
        guard !isMuted else { return }
        // SpriteKit built-in sound support - would use actual audio files in production
    }

    func playDeathSound(on node: SKNode) {
        guard !isMuted else { return }
    }

    func playPickupSound(on node: SKNode) {
        guard !isMuted else { return }
    }

    func playLevelUpSound(on node: SKNode) {
        guard !isMuted else { return }
    }

    func playShootSound(on node: SKNode) {
        guard !isMuted else { return }
    }

    func playBossMusic(on node: SKNode) {
        guard !isMuted else { return }
    }

    func toggleMute() {
        isMuted = !isMuted
    }
}
