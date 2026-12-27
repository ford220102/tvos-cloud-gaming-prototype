import Foundation
import SwiftUI
import GameController
import AVKit
import AVFoundation

struct ContentView: View {
    @State private var address = ""
    @State private var player: AVPlayer?
    @State private var notice = "Wprowadź adres własnego strumienia HLS (HTTPS, .m3u8)."
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("Cloud Play Lab")
                        .font(.largeTitle.bold())
                    Text("PROTOTYP • tvOS 17+")
                        .font(.headline)
                        .foregroundStyle(.green)
                    Text("Test pada i odtwarzania na Apple TV. Xbox Cloud Gaming oraz Remote Play nie są zintegrowane.")
                        .font(.title3)
                    HStack(alignment: .top, spacing: 36) {
                        VStack(alignment: .leading, spacing: 18) {
                            Text("Kontroler").font(.title2.bold())
                            ControllerPanel()
                            Text("Sparuj pad przez Ustawienia → Piloty i urządzenia → Bluetooth.")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        VStack(alignment: .leading, spacing: 18) {
                            Text("Odtwarzanie HLS").font(.title2.bold())
                            TextField("https://…/test.m3u8", text: $address)
                                .accessibilityLabel("Adres testowego strumienia HLS")
                            HStack {
                                Button("Odtwórz", action: startPlayback)
                                Button("Zatrzymaj", action: stopPlayback)
                                .disabled(player == nil)
                            }
                            Text(notice).font(.caption)
                            if let player {
                                VideoPlayer(player: player)
                                    .frame(height: 270)
                                    .accessibilityLabel("Odtwarzacz testowego strumienia")
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(28)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24))
                    Text("Bez konta Microsoft, bez reklam i bez zbierania danych. Używaj tylko strumienia, do którego masz uprawnienia.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(60)
            }
            .background(Color(red: 0.028, green: 0.068, blue: 0.075))
            .navigationTitle("Cloud Play Lab")
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { stopPlayback() }
        }
        .onDisappear { stopPlayback() }
    }

    private func startPlayback() {
        guard let url = StreamURL.parse(address) else {
            notice = "Nieprawidłowy adres HTTPS .m3u8."
            return
        }
        stopPlayback()
        let newPlayer = AVPlayer(url: url)
        player = newPlayer
        notice = "Próba odtwarzania. Sukces zależy od dostępności i zgodności strumienia."
        newPlayer.play()
    }

    private func stopPlayback() {
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        notice = "Odtwarzanie zatrzymane."
    }
}

struct ControllerPanel: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.2)) { _ in
            if let controller = GCController.controllers().first(where: { $0.extendedGamepad != nil }),
               let pad = controller.extendedGamepad {
                VStack(alignment: .leading, spacing: 12) {
                    Text(controller.vendorName ?? "Pad").font(.headline)
                    HStack {
                        indicator("A", pad.buttonA.isPressed)
                        indicator("B", pad.buttonB.isPressed)
                        indicator("X", pad.buttonX.isPressed)
                        indicator("Y", pad.buttonY.isPressed)
                    }
                    HStack {
                        indicator("LB", pad.leftShoulder.isPressed)
                        indicator("RB", pad.rightShoulder.isPressed)
                        indicator("LT", pad.leftTrigger.isPressed)
                        indicator("RT", pad.rightTrigger.isPressed)
                    }
                    Text(String(format: "Lewy: %.2f / %.2f", pad.leftThumbstick.xAxis.value, pad.leftThumbstick.yAxis.value))
                        .monospacedDigit()
                    Text(String(format: "Prawy: %.2f / %.2f", pad.rightThumbstick.xAxis.value, pad.rightThumbstick.yAxis.value))
                        .monospacedDigit()
                }
            } else {
                Label("Brak sparowanego pada", systemImage: "gamecontroller")
                    .foregroundStyle(.orange)
            }
        }
    }

    private func indicator(_ name: String, _ pressed: Bool) -> some View {
        Text(name)
            .font(.headline.monospaced())
            .frame(width: 72, height: 50)
            .background(pressed ? Color.green : Color.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 10))
            .foregroundStyle(pressed ? Color.black : Color.white)
            .accessibilityLabel("\(name): \(pressed ? "wciśnięty" : "zwolniony")")
    }
}
