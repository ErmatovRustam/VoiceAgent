import SwiftUI

@main
struct VoiceAgentApp: App {
    
    @StateObject private var controller = RecordingController.shared
    @State private var animatePulse = false
    
    init() {
        GlobalShortcutManager.shared.registerHotKeys()
    }
    
    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .frame(width: 360, height: 460)
        } label: {
            
            ZStack {
                
                // Dark grey background
                Circle()
                    .fill(Color(nsColor: .darkGray))
                    .frame(width: 22, height: 22)
                
                // Mic icon
                Image(systemName: "mic.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(
                        controller.isRecording
                        ? .red
                        : Color.blue.opacity(0.9)
                    )
                    .scaleEffect(controller.isRecording && animatePulse ? 1.15 : 1.0)
                    .animation(
                        controller.isRecording
                        ? .easeInOut(duration: 0.8).repeatForever(autoreverses: true)
                        : .default,
                        value: animatePulse
                    )
            }
            .onChange(of: controller.isRecording) { isRecording in
                animatePulse = isRecording
            }
        }
        .menuBarExtraStyle(.window)
    }
}
