import ReplayKit
import Vision
import CoreImage
import Foundation

final class SampleHandler: RPBroadcastSampleHandler {
    private let suiteName = "group.com.so2vision.shared"
    private var lastAnalysis = Date.distantPast
    private let request: VNDetectHumanRectanglesRequest = {
        let request = VNDetectHumanRectanglesRequest()
        request.upperBodyOnly = false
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
            let count = request.results?.count ?? 0
            let defaults = UserDefaults(suiteName: suiteName)
            defaults?.set(count, forKey: "visibleHumanCount")
            defaults?.set(now, forKey: "lastFrameDate")
            let boxes = (request.results ?? []).map { observation in
                ["x": observation.boundingBox.origin.x,
                 "y": observation.boundingBox.origin.y,
                 "width": observation.boundingBox.width,
                 "height": observation.boundingBox.height]
            }
            if let data = try? JSONSerialization.data(withJSONObject: boxes),
               let json = String(data: data, encoding: .utf8) {
                defaults?.set(json, forKey: "visibleHumanBoxes")
            }
        } catch {
            NSLog("SO2Vision Vision analysis error: %@", error.localizedDescription)
        }
    }
}
