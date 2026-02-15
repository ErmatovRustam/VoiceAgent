import Foundation
import Combine

@MainActor
class RecordingController: ObservableObject {
    
    static let shared = RecordingController()
    
    // MARK: - Published State
    
    @Published var isRecording: Bool = false
    @Published var transcribedText: String = ""
    
    // MARK: - Dependencies
    
    let speechRecognizer = SpeechRecognizer()
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init() {
        // Forward SpeechRecognizer updates to this controller
        speechRecognizer.$transcribedText
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newText in
                guard !newText.isEmpty else { return }   // 👈 ignore empty reset
                self?.transcribedText = newText
            }
            .store(in: &cancellables)

    }
    
    // MARK: - Recording
    
    func start() {
        guard !isRecording else { return }
        
        transcribedText = ""
        speechRecognizer.transcribedText = ""
        
        speechRecognizer.startTranscribing()
        isRecording = true
    }
    
    func stop() {
        guard isRecording else { return }
        
        speechRecognizer.stopTranscribing()
        isRecording = false
    }
}
