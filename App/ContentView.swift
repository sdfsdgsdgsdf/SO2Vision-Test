import SwiftUI
import ReplayKit
import Combine
import UIKit

private let sharedSuite = "group.com.so2vision.shared"

private struct DetectionBox: Decodable {
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
}

struct ContentView: View {
    @State private var detectedCount = 0
    @State private var boxes: [DetectionBox] = []
    @State private var lastUpdated = "Ожидание трансляции"
    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationView {
            VStack(spacing: 18) {
                Image(systemName: "viewfinder").font(.system(size: 42)).foregroundColor(.cyan)
                Text("SO2Vision").font(.largeTitle.bold())
                Text("Анализ видимых силуэтов").font(.headline).foregroundColor(.secondary)

                VStack(spacing: 6) {
                    Text("\(detectedCount)").font(.system(size: 58, weight: .bold, design: .rounded))
                    Text("обнаружено силуэтов").font(.subheadline).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity).padding(18)
                .background(Color(.secondarySystemBackground)).clipShape(RoundedRectangle(cornerRadius: 18))

                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 14).fill(Color.black)
                        ForEach(Array(boxes.enumerated()), id: \.offset) { _, box in
                            Rectangle()
                                .stroke(Color.cyan, lineWidth: 2)
                                .frame(width: max(2, proxy.size.width * box.width),
                                       height: max(2, proxy.size.height * box.height))
                                .position(x: proxy.size.width * (box.x + box.width / 2),
                                          y: proxy.size.height * (1 - box.y - box.height / 2))
                        }
                        if boxes.isEmpty {
                            Text("Здесь появятся рамки обнаруженных силуэтов")
                                .font(.caption).foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .frame(height: 190)

                BroadcastPicker().frame(width: 64, height: 64)
                Text("Нажми кнопку трансляции и выбери «Начать эфир».")
                    .font(.footnote).multilineTextAlignment(.center).foregroundColor(.secondary)
                Text(lastUpdated).font(.caption).foregroundColor(.secondary)
                Spacer(minLength: 0)
                Text("Рамки показываются только в этом приложении. Скрытых за стенами противников и наложения поверх игры нет.")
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
        if let json = defaults?.string(forKey: "visibleHumanBoxes"),
           let data = json.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([DetectionBox].self, from: data) {
            boxes = decoded
        } else {
            boxes = []
        }
        if let date = defaults?.object(forKey: "lastFrameDate") as? Date {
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
