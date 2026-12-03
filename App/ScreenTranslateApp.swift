import SwiftUI
import ReplayKit

@main
struct ScreenTranslateApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct PickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let v = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        v.preferredExtension = "com.example.screentranslate.broadcast"
        v.showsMicrophoneButton = false
        return v
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct ContentView: View {
    @State private var frames = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Bấm nút bên dưới, chọn ScreenTranslate rồi Start Broadcast")
                .multilineTextAlignment(.center)
            PickerView().frame(width: 80, height: 80)
            Text("Số khung hình nhận được: \(frames)")
        }
        .padding()
        .onReceive(timer) { _ in
            let d = UserDefaults(suiteName: "group.com.example.screentranslate")
            frames = d?.integer(forKey: "frames") ?? 0
        }
    }
}
