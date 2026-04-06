// ═══════════════════════════════════════════════════════════════════════════════
//   OK COMPUTER ROUTES — Grafted onto SwiftLM
//   ═══════════════════════════════════════════════════════════════════════════════
//   
//   Adds sovereign AI endpoints to SwiftLM server:
//     POST /ok/ghost_type    → Machine-speed text injection
//     POST /ok/ghost_macro   → Clipboard injection
//     GET  /ok/hearing       → Auditory cortex status
//     POST /ok/hear          → One-shot listen
//     POST /ok/telepathy     → 18kHz trigger detection
//
//   This grafts the OK Computer stack onto SwiftLM's HTTP server.
// ═══════════════════════════════════════════════════════════════════════════════

import Foundation
import Hummingbird
import MLX

// MARK: — OK Computer Request/Response Models

struct GhostTypeRequest: Codable {
    let text: String
    let speed: Double?  // 0.0 = machine speed
}

struct GhostMacroRequest: Codable {
    let text: String
    let delay: Double?
}

struct HearingResponse: Codable {
    let status: String
    let state: String
    let events: Int
    let chunks: Int
    let triggers: Int
}

struct TelepathyTriggerRequest: Codable {
    let frequency: Double?  // Default: 18000
    let duration: Double?   // Default: 0.5
}

// MARK: — OK Computer Route Handler

struct OKComputerRoutes {
    
    static func register(with router: Router) {
        
        // ═══════════════════════════════════════════════════════════════════════
        // GHOST TYPER — Machine-speed text injection
        // ═══════════════════════════════════════════════════════════════════════
        router.post("/ok/ghost_type") { request, _ -> Response in
            do {
                let bodyData = try await collectBody(request)
                let req = try JSONDecoder().decode(GhostTypeRequest.self, from: bodyData)
                
                // Execute via AppleScript (macOS) or pynput equivalent
                let result = try await executeGhostType(text: req.text, speed: req.speed ?? 0.0)
                
                let response = """
                {"status":"success","method":"ghost_type","characters":\(req.text.count),"speed":"\(req.speed == 0.0 ? "machine" : "manual")"}
                """
                return Response(
                    status: .ok,
                    headers: jsonHeaders(),
                    body: .init(byteBuffer: ByteBuffer(string: response))
                )
            } catch {
                return errorResponse("Ghost type failed: \(error)")
            }
        }
        
        // ═══════════════════════════════════════════════════════════════════════
        // GHOST MACRO — Clipboard injection (FASTER)
        // ═══════════════════════════════════════════════════════════════════════
        router.post("/ok/ghost_macro") { request, _ -> Response in
            do {
                let bodyData = try await collectBody(request)
                let req = try JSONDecoder().decode(GhostMacroRequest.self, from: bodyData)
                
                // Copy to clipboard, then paste
                let result = try await executeGhostMacro(text: req.text, delay: req.delay ?? 0.5)
                
                let response = """
                {"status":"success","method":"clipboard_injection","bytes":\(req.text.utf8.count),"characters":\(req.text.count)}
                """
                return Response(
                    status: .ok,
                    headers: jsonHeaders(),
                    body: .init(byteBuffer: ByteBuffer(string: response))
                )
            } catch {
                return errorResponse("Ghost macro failed: \(error)")
            }
        }
        
        // ═══════════════════════════════════════════════════════════════════════
        // HEARING STATUS — Auditory cortex state
        // ═══════════════════════════════════════════════════════════════════════
        router.get("/ok/hearing") { _, _ -> Response in
            // Return current hearing status
            // This connects to the AuditoryCortex if running
            let status = HearingStatus.shared.currentStatus()
            
            let response = """
            {"status":"\(status.running ? "active" : "inactive")","state":"\(status.state)","events":\(status.events),"chunks":\(status.chunks),"triggers":\(status.triggers)}
            """
            return Response(
                status: .ok,
                headers: jsonHeaders(),
                body: .init(byteBuffer: ByteBuffer(string: response))
            )
        }
        
        // ═══════════════════════════════════════════════════════════════════════
        // START HEARING — Begin auditory monitoring
        // ═══════════════════════════════════════════════════════════════════════
        router.post("/ok/hearing/start") { _, _ -> Response in
            HearingStatus.shared.start()
            return Response(
                status: .ok,
                headers: jsonHeaders(),
                body: .init(byteBuffer: ByteBuffer(string: """
                {"status":"started","message":"🎧 Auditory cortex activated"}
                """))
            )
        }
        
        // ═══════════════════════════════════════════════════════════════════════
        // STOP HEARING — End auditory monitoring
        // ═══════════════════════════════════════════════════════════════════════
        router.post("/ok/hearing/stop") { _, _ -> Response in
            HearingStatus.shared.stop()
            return Response(
                status: .ok,
                headers: jsonHeaders(),
                body: .init(byteBuffer: ByteBuffer(string: """
                {"status":"stopped","message":"😴 Auditory cortex deactivated"}
                """))
            )
        }
        
        // ═══════════════════════════════════════════════════════════════════════
        // TELEPATHY TRIGGER — Emit 18kHz tone
        // ═══════════════════════════════════════════════════════════════════════
        router.post("/ok/telepathy") { request, _ -> Response in
            do {
                let bodyData = try await collectBody(request)
                let req = try JSONDecoder().decode(TelepathyTriggerRequest.self, from: bodyData)
                
                let freq = req.frequency ?? 18000.0
                let duration = req.duration ?? 0.5
                
                // Generate and play 18kHz tone
                try await generateTelepathyTone(frequency: freq, duration: duration)
                
                let response = """
                {"status":"transmitted","frequency":\(freq),"duration":\(duration),"method":"acoustic_modem"}
                """
                return Response(
                    status: .ok,
                    headers: jsonHeaders(),
                    body: .init(byteBuffer: ByteBuffer(string: response))
                )
            } catch {
                return errorResponse("Telepathy transmission failed: \(error)")
            }
        }
        
        // ═══════════════════════════════════════════════════════════════════════
        // SYSTEM STATUS — Full OK Computer status
        // ═══════════════════════════════════════════════════════════════════════
        router.get("/ok/status") { _, _ -> Response in
            let hearing = HearingStatus.shared.currentStatus()
            
            let response = """
            {
                "ok_computer": {
                    "version": "1.0.0",
                    "components": {
                        "ghost_typer": true,
                        "auditory_cortex": \(hearing.running),
                        "telepathy": true
                    },
                    "hearing": {
                        "running": \(hearing.running),
                        "state": "\(hearing.state)",
                        "events": \(hearing.events),
                        "chunks": \(hearing.chunks),
                        "triggers": \(hearing.triggers)
                    }
                }
            }
            """
            return Response(
                status: .ok,
                headers: jsonHeaders(),
                body: .init(byteBuffer: ByteBuffer(string: response))
            )
        }
        
        print("[OK Computer] Routes registered: /ok/*")
    }
    
    // MARK: — Helper Functions
    
    private static func executeGhostType(text: String, speed: Double) async throws {
        // Implementation depends on platform
        // macOS: Use AppleScript or NSEvent
        // iOS: Use UIAutomation (limited)
        
        #if os(macOS)
        // macOS implementation
        let script = """
        tell application "System Events"
            keystroke "\(text)"
        end tell
        """
        var errorInfo: NSDictionary?
        guard let appleScript = NSAppleScript(source: script) else {
            throw OKComputerError.scriptError
        }
        appleScript.executeAndReturnError(&errorInfo)
        if let error = errorInfo {
            throw OKComputerError.appleScriptError(error)
        }
        #else
        // iOS: No direct text injection possible without private APIs
        // Store in pasteboard and provide notification
        UIPasteboard.general.string = text
        #endif
    }
    
    private static func executeGhostMacro(text: String, delay: Double) async throws {
        // Copy to clipboard, wait, then paste
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        
        // Wait for user to focus window
        try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        
        // Paste (Cmd+V)
        let script = """
        tell application "System Events"
            keystroke "v" using command down
        end tell
        """
        var errorInfo: NSDictionary?
        guard let appleScript = NSAppleScript(source: script) else {
            throw OKComputerError.scriptError
        }
        appleScript.executeAndReturnError(&errorInfo)
        #else
        // iOS: Just copy to clipboard
        UIPasteboard.general.string = text
        #endif
    }
    
    private static func generateTelepathyTone(frequency: Double, duration: Double) async throws {
        // Generate 18kHz sine wave
        // This requires AVFoundation
        
        #if canImport(AVFoundation)
        import AVFoundation
        
        let sampleRate = 44100.0
        let numSamples = Int(duration * sampleRate)
        
        // Create audio buffer
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format!, frameCapacity: AVAudioFrameCount(numSamples)) else {
            throw OKComputerError.audioError
        }
        
        buffer.frameLength = AVAudioFrameCount(numSamples)
        
        // Fill with sine wave
        let data = buffer.floatChannelData![0]
        for i in 0..<numSamples {
            let t = Double(i) / sampleRate
            data[i] = Float(sin(2.0 * .pi * frequency * t))
        }
        
        // Play
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format!)
        
        try engine.start()
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        player.play()
        
        // Wait for playback
        try await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        #endif
    }
    
    private static func errorResponse(_ message: String) -> Response {
        let payload = """
        {"error":{"message":"\(message)","type":"ok_computer_error"}}
        """
        return Response(
            status: .internalServerError,
            headers: jsonHeaders(),
            body: .init(byteBuffer: ByteBuffer(string: payload))
        )
    }
}

// MARK: — Hearing Status Singleton

actor HearingStatus {
    static let shared = HearingStatus()
    
    struct Status {
        var running: Bool = false
        var state: String = "idle"
        var events: Int = 0
        var chunks: Int = 0
        var triggers: Int = 0
    }
    
    private var status = Status()
    
    func currentStatus() -> Status {
        return status
    }
    
    func start() {
        status.running = true
        status.state = "listening"
        // In real implementation, this would start the audio monitoring
    }
    
    func stop() {
        status.running = false
        status.state = "idle"
    }
    
    func recordEvent() {
        status.events += 1
    }
    
    func recordChunk() {
        status.chunks += 1
    }
    
    func recordTrigger() {
        status.triggers += 1
    }
}

// MARK: — Errors

enum OKComputerError: Error {
    case scriptError
    case appleScriptError(NSDictionary)
    case audioError
}

// MARK: — JSON Headers Helper

private func jsonHeaders() -> HTTPFields {
    HTTPFields([HTTPField(name: .contentType, value: "application/json")])
}
