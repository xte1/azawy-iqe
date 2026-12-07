import AVFoundation
import UIKit

/// Keeps Henge running while it is not on screen, for a long download or a restore. iOS suspends an app a few
/// seconds after it leaves the screen unless it is playing sound (Henge declares the audio background mode), so
/// this plays silence, mixed with whatever else is playing. It stops when the work is done.
@MainActor
enum KeepAlive {
    private static var engine: AVAudioEngine?
    private static var player: AVAudioPlayerNode?

    static func start() {
        guard engine == nil else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, options: [.mixWithOthers])
        try? session.setActive(true)
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 44100) else { return }
        buffer.frameLength = 44100
        if let samples = buffer.floatChannelData?[0] {
            for i in 0..<Int(buffer.frameLength) { samples[i] = 0 }
        }
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        do { try engine.start() } catch {
            HengeLog.log("keepalive", "could not start: \(error.localizedDescription)")
            return
        }
        player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        player.play()
        Self.engine = engine
        Self.player = player
        HengeLog.log("keepalive", "on: Henge keeps running in the background")
    }

    static func stop() {
        player?.stop()
        engine?.stop()
        player = nil
        engine = nil
        HengeLog.log("keepalive", "off")
    }
}
