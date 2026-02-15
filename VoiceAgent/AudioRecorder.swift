import Foundation
import AVFoundation
import Combine
import AVFoundation
import AppKit



class AudioRecorder: NSObject, ObservableObject {
    
    private var recorder: AVAudioRecorder?
    
    @Published var isRecording = false
    
    func startRecording() {
        
        requestPermission()
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("recording.m4a")
        
        do {
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.record()
            isRecording = true
            print("Recording started at:", url)
        } catch {
            print("Recording failed:", error)
        }
    }


    
    func stopRecording() {
        recorder?.stop()
        isRecording = false
        print("Recording stopped")
    }
    
    func requestPermission() {
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            DispatchQueue.main.async {
                if granted {
                    print("Microphone permission granted")
                } else {
                    print("Microphone permission denied")
                }
            }
        }
    }

}
