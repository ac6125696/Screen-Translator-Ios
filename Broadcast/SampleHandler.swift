import ReplayKit

class SampleHandler: RPBroadcastSampleHandler {
    private var count = 0
    private let defaults = UserDefaults(suiteName: "group.com.example.screentranslate")

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        count = 0
        defaults?.set(0, forKey: "frames")
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        count += 1
        if count % 15 == 0 { defaults?.set(count, forKey: "frames") }
    }
}
