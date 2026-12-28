import SwiftUI
import ReplayKit
import Combine

private let sharedSuite = "group.com.so2vision.shared"

struct ContentView: View {
    @State private var detectedCount = 0
    @State private var lastUpdated = "Ожидание трансляции"
    @State private var isBroadcasting = false
    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationView {
            VStack(spacing: 22) {
                Image(systemName: "viewfinder").font(.system(size: 46)).foregroundColor(.cyan)
                Text("SO2Vision").font(.largeTitle.bold())
                Text("Анализ видимых силуэтов").font(.headline).foregroundColor(.secondary)
                VStack(spacing: 8) {
                    Text("\(detectedCount)").font(.system(size: 64, weight: .bold, design: .rounded))
                    Text("обнаружено силуэтов").font(.subheadline).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity).padding(24)
                .background(Color(.secondarySystemBackground)).clipShape(RoundedRectangle(cornerRadius: 18))
                BroadcastPicker().frame(width: 64, height: 64)
                Text("Нажми кнопку трансляции и выбери «Начать эфир». Во время трансляции расширение анализирует только то, что реально видно на экране.")
                    .font(.footnote).multilineTextAlignment(.center).foregroundColor(.secondary)
                Text(lastUpdated).font(.caption).foregroundColor(.secondary)
                Spacer()
                Text("Приложение не видит объекты за стенами и не накладывает рамки поверх игры.")
                    .font(.caption2).multilineTextAlignment(.center).foregroundColor(.secondary)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .onReceive(timer) { _ in refresh() }
        }
    }

    private func refresh() {
        let defaults = UserDefaults(suiteName: sharedSuite)
        detectedCount = defaults?.integer(forKey: "visibleHumanCount") ?? 0
        let date = defaults?.object(forKey: "lastFrameDate") as? Date
        if let date = date {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm:ss"
            lastUpdated = "Последний кадр: " + formatter.string(from: date)
        } else {
            lastUpdated = "Ожидание трансляции"
        }
    }
}

private struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: .zero)
        picker.preferredExtension = "com.so2vision.app.broadcast"
        picker.showsMicrophoneButton = false
        return picker
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
