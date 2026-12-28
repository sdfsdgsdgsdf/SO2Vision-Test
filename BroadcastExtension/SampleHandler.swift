import ReplayKit
import Vision
import Foundation

final class SampleHandler: RPBroadcastSampleHandler {
    private let suiteName = "group.com.so2vision.shared"
    private var lastAnalysis = Date.distantPast
    private let request: VNDetectHumanRectanglesRequest = {
        let request = VNDetectHumanRectanglesRequest()
        request.upperBodyOnly = false
        return request
    }()

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        UserDefaults(suiteName: suiteName)?.set(0, forKey: "visibleHumanCount")
    }
    override func broadcastPaused() {}
    override func broadcastResumed() {}
    override func broadcastFinished() {}

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        let now = Date()
        guard now.timeIntervalSince(lastAnalysis) >= 0.35 else { return }
        lastAnalysis = now
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        do {
            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up)
            try handler.perform([request])
            let observations = request.results ?? []
            let defaults = UserDefaults(suiteName: suiteName)
            defaults?.set(observations.count, forKey: "visibleHumanCount")
            defaults?.set(now, forKey: "lastFrameDate")
            let boxes = observations.map { item in
                ["x": item.boundingBox.origin.x, "y": item.boundingBox.origin.y,
                 "width": item.boundingBox.width, "height": item.boundingBox.height]
            }
            if let data = try? JSONSerialization.data(withJSONObject: boxes),
               let json = String(data: data, encoding: .utf8) {
                defaults?.set(json, forKey: "visibleHumanBoxes")
            }
        } catch {
            NSLog("SO2Vision analysis error: %@", error.localizedDescription)
        }
    }
}
