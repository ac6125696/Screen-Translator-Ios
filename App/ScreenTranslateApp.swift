import SwiftUI
import ReplayKit

let groupID = "group.com.example.screentranslate"
let shared = UserDefaults(suiteName: groupID)

let targetLanguages: [(String, String)] = [
    ("Tiếng Việt", "vi"), ("English", "en"), ("中文 简体", "zh-CN"), ("中文 繁體", "zh-TW"),
    ("日本語", "ja"), ("한국어", "ko"), ("Français", "fr"), ("Deutsch", "de"),
    ("Español", "es"), ("Русский", "ru"), ("ภาษาไทย", "th"), ("Bahasa Indonesia", "id")
]

let ocrLanguages: [(String, String)] = [
    ("English", "en-US"), ("中文 简体", "zh-Hans"), ("中文 繁體", "zh-Hant"),
    ("Français", "fr-FR"), ("Deutsch", "de-DE"), ("Español", "es-ES"),
    ("Italiano", "it-IT"), ("Português", "pt-BR")
]

@main
struct ScreenTranslateApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct PickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let v = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
        v.preferredExtension = "com.example.screentranslate.broadcast"
        v.showsMicrophoneButton = false
        return v
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct ContentView: View {
    @AppStorage("apiKey", store: shared) private var apiKey = ""
    @AppStorage("targetLang", store: shared) private var targetLang = "vi"
    @AppStorage("ocrLang", store: shared) private var ocrLang = "en-US"
    @State private var frames = 0
    @State private var original = ""
    @State private var translated = ""
    @State private var status = ""
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Cài đặt")) {
                    SecureField("Google API key", text: $apiKey)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Picker("Ngôn ngữ trên màn hình", selection: $ocrLang) {
                        ForEach(ocrLanguages, id: \.1) { Text($0.0).tag($0.1) }
                    }
                    Picker("Dịch sang", selection: $targetLang) {
                        ForEach(targetLanguages, id: \.1) { Text($0.0).tag($0.1) }
                    }
                }
                Section(header: Text("Quay màn hình")) {
                    HStack {
                        Text("Bấm nút để bắt đầu")
                        Spacer()
                        PickerView().frame(width: 60, height: 60)
                    }
                    Text("Khung hình: \(frames)")
                    if !status.isEmpty { Text(status).foregroundColor(.red) }
                }
                Section(header: Text("Bản dịch")) {
                    Text(translated.isEmpty ? "(chưa có)" : translated)
                }
                Section(header: Text("Chữ gốc")) {
                    Text(original.isEmpty ? "(chưa có)" : original)
                }
            }
            .navigationTitle("Screen Translator")
        }
        .navigationViewStyle(.stack)
        .onReceive(timer) { _ in
            frames = shared?.integer(forKey: "frames") ?? 0
            original = shared?.string(forKey: "original") ?? ""
            translated = shared?.string(forKey: "translated") ?? ""
            status = shared?.string(forKey: "status") ?? ""
        }
    }
}
