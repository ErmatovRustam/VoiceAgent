import SwiftUI
import AppKit

struct ContentView: View {
    
    @StateObject private var controller = RecordingController.shared
    
    @State private var isProcessing = false
    @State private var hasUsedAI = false
    @State private var showSettings: Bool = false
    
    // MARK: - Clipboard
    
    func copyToClipboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
    
    // MARK: - Auto Paste
    func autoPasteTranscription() {
        let text = controller.transcribedText
        guard !text.isEmpty else { return }

        // Put text on the pasteboard so paste has content
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)

        // Simulate Command+V to paste into the frontmost app
        let src = CGEventSource(stateID: .hidSystemState)
        let keyVDown = CGEvent(keyboardEventSource: src, virtualKey: 0x09, keyDown: true) // kVK_ANSI_V = 0x09
        let keyVUp = CGEvent(keyboardEventSource: src, virtualKey: 0x09, keyDown: false)
        keyVDown?.flags = .maskCommand
        keyVDown?.post(tap: .cghidEventTap)
        keyVUp?.post(tap: .cghidEventTap)
    }
    
    // MARK: - AI Improve
    
    func polishText() async {
        guard !controller.transcribedText.isEmpty else { return }

        do {
            let updated = try await AIService.shared.transformText(
                controller.transcribedText,
                type: "improve"
            )

            controller.transcribedText = updated

        } catch {
            print("Improve failed:", error)
        }
    }

    
    // MARK: - AI Transform
    
    func transform(_ type: String) {
        Task {
            guard !controller.transcribedText.isEmpty else { return }
            
            isProcessing = true
            
            do {
                let updated = try await AIService.shared.transformText(
                    controller.transcribedText,
                    type: type
                )
                
                controller.transcribedText = updated
            } catch {
                print("Transform failed:", error)
            }
            
            isProcessing = false
        }
    }
    
    // MARK: - Recording
    
    func toggleRecording() {
        if controller.isRecording {
            controller.stop()
            autoPasteTranscription()
        } else {
            controller.start()
        }
    }
    
    var body: some View {
        
        VStack(spacing: 16) {
            
            // Header
            HStack(alignment: .center) {
                Text("🎙 Voice Agent")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Button {
                    showSettings.toggle()
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(6)
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showSettings, arrowEdge: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Shortcuts")
                            .font(.headline)
                        Divider()
                        // List your shortcut commands here
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Start Recording: ⌘⇧R")
                            Text("Stop Recording: ⌘⇧S")
                            Text("Copy Transcript: ⌘C")
                            Text("Improve Text: ⌘I")
                        }
                        .font(.system(size: 13))
                        .padding(.top, 2)
                        Text("After recording stops, paste the transcript from the clipboard with ⌘V.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }
                    .padding(12)
                    .frame(width: 240)
                }
            }
            
            // Text Container
            ZStack(alignment: .bottomTrailing) {
                
                ScrollViewReader { proxy in
                    ScrollView {
                        Text(controller.transcribedText)
                            .font(.system(size: 14))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .id("bottom")
                    }
                    .frame(minHeight: 160)
                    .frame(maxHeight: hasUsedAI && !controller.transcribedText.isEmpty ? 200 : .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.08))
                    )
                    .onChange(of: controller.transcribedText) {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
            }
            
            Spacer(minLength: 0)
            // Transform Buttons Row
            if hasUsedAI && !controller.transcribedText.isEmpty {
                HStack(spacing: 10) {
                    InlineTransformButton(
                        title: "Shorten",
                        color: .orange,
                        disabled: isProcessing
                    ) {
                        transform("shorten")
                    }
                    InlineTransformButton(
                        title: "Formal",
                        color: .blue,
                        disabled: isProcessing
                    ) {
                        transform("formal")
                    }
                    InlineTransformButton(
                        title: "Casual",
                        color: .green,
                        disabled: isProcessing
                    ) {
                        transform("casual")
                    }
                }
            }
            
            // Action Row

            HStack(spacing: 8) {
                let buttonHeight: CGFloat = 32

                Button {
                    copyToClipboard(controller.transcribedText)
                } label: {
                    Image(systemName: "doc.on.doc.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: buttonHeight)
                }
                .background(Color.blue.opacity(0.15))
                .foregroundColor(.blue)
                .cornerRadius(8)

                Button {
                    Task {
                        guard !controller.transcribedText.isEmpty else { return }

                        isProcessing = true
                        hasUsedAI = true

                        do {
                            let updated = try await AIService.shared.transformText(
                                controller.transcribedText,
                                type: "improve"
                            )

                            controller.transcribedText = updated
                        } catch {
                            print("Improve failed:", error)
                        }

                        isProcessing = false
                    }
                } label: {
                    Image(systemName: isProcessing ? "hourglass" : "sparkles")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: buttonHeight)
                }
                .background(Color.purple.opacity(0.15))
                .foregroundColor(.purple)
                .cornerRadius(8)
                .disabled(isProcessing)

                Button {
                    controller.transcribedText = ""
                    hasUsedAI = false
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: buttonHeight)
                }
                .background(Color.red.opacity(0.15))
                .foregroundColor(.red)
                .cornerRadius(8)
            }
            
            
            // Main Record Button
            
            Button {
                toggleRecording()
            } label: {
                HStack(spacing: 5) {
                    
                    Image(systemName: controller.isRecording ? "stop.fill" : "mic.fill")
                        .font(.system(size: 13, weight: .bold))
                    
                    Text(controller.isRecording ? "Stop Recording" : "Start Recording")
                        .font(.system(size: 14, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(controller.isRecording ? Color.red : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .padding(.bottom, 2)
            }
        }
        .padding(.horizontal, 12)
        .frame(maxHeight: .infinity)
        .frame(width: 360, height: 420)
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear {
            
            controller.speechRecognizer.requestPermission()
            
            GlobalShortcutManager.shared.onStart = {
                DispatchQueue.main.async {
                    if !controller.isRecording {
                        controller.start()
                    }
                }
            }
            
            GlobalShortcutManager.shared.onStop = {
                DispatchQueue.main.async {
                    if controller.isRecording {
                        controller.stop()
                        autoPasteTranscription()
                    }
                }
            }
        }
    }
}

