import ReplayKit
import Vision

class SampleHandler: RPBroadcastSampleHandler {
    private let defaults = UserDefaults(suiteName: "group.com.example.screentranslate")
    private var count = 0
    private var lastTime = Date.distantPast
    private var busy = false
    private var lastText = ""

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        count = 0
        lastText = ""
        defaults?.set(0, forKey: "frames")
        defaults?.set("", forKey: "original")
        defaults?.set("", forKey: "translated")
        defaults?.set("", forKey: "status")
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        count += 1
        if count % 15 == 0 { defaults?.set(count, forKey: "frames") }

        guard !busy,
              Date().timeIntervalSince(lastTime) > 1.5,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        busy = true
        lastTime = Date()
        recognize(pixelBuffer)
    }

    private func recognize(_ pixelBuffer: CVPixelBuffer) {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        let lang = defaults?.string(forKey: "ocrLang") ?? "en-US"
        request.recognitionLanguages = [lang]

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])

        let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        var text = lines.joined(separator: "\n")
        if text.count > 3000 { text = String(text.prefix(3000)) }

        guard !text.isEmpty, text != lastText else { busy = false; return }
        lastText = text
        defaults?.set(text, forKey: "original")
        translate(text)
    }

    private func translate(_ text: String) {
        guard let key = defaults?.string(forKey: "apiKey"), !key.isEmpty else {
            defaults?.set("Chưa nhập Google API key", forKey: "status")
            busy = false
            return
        }
        let target = defaults?.string(forKey: "targetLang") ?? "vi"

        var comps = URLComponents(string: "https://translation.googleapis.com/language/translate/v2")!
        comps.queryItems = [URLQueryItem(name: "key", value: key)]
        var req = URLRequest(url: comps.url!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["q": text, "target": target, "format": "text"]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: req) { [weak self] data, _, error in
            guard let self = self else { return }
            defer { self.busy = false }
            if let error = error {
                self.defaults?.set("Lỗi mạng: \(error.localizedDescription)", forKey: "status")
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
            if let err = json["error"] as? [String: Any], let msg = err["message"] as? String {
                self.defaults?.set("Lỗi API: \(msg)", forKey: "status")
                return
            }
            if let d = json["data"] as? [String: Any],
               let arr = d["translations"] as? [[String: Any]],
               let out = arr.first?["translatedText"] as? String {
                self.defaults?.set(out, forKey: "translated")
                self.defaults?.set("", forKey: "status")
            }
        }.resume()
    }
}
