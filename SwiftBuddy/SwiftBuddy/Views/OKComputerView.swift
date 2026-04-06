// ═══════════════════════════════════════════════════════════════════════════════
//   OK COMPUTER VIEW — SwiftBuddy Integration
//   ═══════════════════════════════════════════════════════════════════════════════
//   
//   Adds OK Computer controls to SwiftBuddy iOS app:
//   • Ghost Typer panel
//   • Hearing status indicator
//   • Telepathy trigger button
//   • Connection status to desktop
// ═══════════════════════════════════════════════════════════════════════════════

import SwiftUI
import AVFoundation

struct OKComputerView: View {
    @StateObject private var okComputer = OKComputerBridge()
    @State private var ghostText: String = ""
    @State private var showingTelepathyAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: — Connection Status
                    connectionStatusCard
                    
                    // MARK: — Ghost Typer
                    ghostTyperCard
                    
                    // MARK: — Hearing Status
                    hearingCard
                    
                    // MARK: — Telepathy
                    telepathyCard
                    
                    // MARK: — System Info
                    systemInfoCard
                }
                .padding()
            }
            .navigationTitle("🖥️ OK Computer")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: — Connection Status Card
    private var connectionStatusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "desktopcomputer")
                    .font(.title2)
                Text("Desktop Connection")
                    .font(.headline)
                Spacer()
                StatusDot(isActive: okComputer.isConnected)
            }
            
            HStack {
                Text("Status:")
                    .foregroundColor(.secondary)
                Text(okComputer.isConnected ? "Connected" : "Disconnected")
                    .foregroundColor(okComputer.isConnected ? .green : .red)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if okComputer.isConnected {
                Text("IP: \(okComputer.desktopIP)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: — Ghost Typer Card
    private var ghostTyperCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "keyboard")
                    .font(.title2)
                Text("Ghost Typer")
                    .font(.headline)
                Spacer()
            }
            
            Text("Send text to desktop at machine speed")
                .font(.caption)
                .foregroundColor(.secondary)
            
            TextEditor(text: $ghostText)
                .frame(height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            
            HStack(spacing: 12) {
                Button(action: {
                    okComputer.ghostType(text: ghostText, speed: 0.0)
                }) {
                    Label("Machine Speed", systemImage: "bolt.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(ghostText.isEmpty || !okComputer.isConnected)
                
                Button(action: {
                    okComputer.ghostMacro(text: ghostText)
                }) {
                    Label("Clipboard", systemImage: "doc.on.clipboard")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(ghostText.isEmpty || !okComputer.isConnected)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: — Hearing Card
    private var hearingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "ear.fill")
                    .font(.title2)
                Text("Auditory Cortex")
                    .font(.headline)
                Spacer()
                
                // Status indicator
                HStack(spacing: 4) {
                    Circle()
                        .fill(okComputer.hearingStatus == "listening" ? Color.green : Color.gray)
                        .frame(width: 8, height: 8)
                    Text(okComputer.hearingStatus.capitalized)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Stats
            HStack(spacing: 20) {
                StatBox(title: "Events", value: "\(okComputer.hearingEvents)")
                StatBox(title: "Chunks", value: "\(okComputer.hearingChunks)")
                StatBox(title: "Triggers", value: "\(okComputer.hearingTriggers)")
            }
            
            // Toggle button
            Button(action: {
                if okComputer.hearingStatus == "listening" {
                    okComputer.stopHearing()
                } else {
                    okComputer.startHearing()
                }
            }) {
                Label(
                    okComputer.hearingStatus == "listening" ? "Stop Listening" : "Start Listening",
                    systemImage: okComputer.hearingStatus == "listening" ? "stop.fill" : "play.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(okComputer.hearingStatus == "listening" ? .red : .green)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: — Telepathy Card
    private var telepathyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.title2)
                Text("Telepathy")
                    .font(.headline)
                Spacer()
            }
            
            Text("Send 18kHz acoustic signal to desktop")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: {
                showingTelepathyAlert = true
            }) {
                Label("Transmit Signal", systemImage: "waveform")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .alert("Transmit Telepathy Signal", isPresented: $showingTelepathyAlert) {
                Button("Transmit", role: .destructive) {
                    okComputer.transmitTelepathy()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will emit an 18kHz tone that may be audible to pets. Ensure your desktop is listening.")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: — System Info Card
    private var systemInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "info.circle")
                    .font(.title2)
                Text("System")
                    .font(.headline)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                InfoRow(label: "Ghost Typer", value: "Available")
                InfoRow(label: "Auditory Cortex", value: "Available")
                InfoRow(label: "Telepathy", value: "Available")
                InfoRow(label: "Version", value: "1.0.0")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: — Supporting Views

struct StatusDot: View {
    let isActive: Bool
    
    var body: some View {
        Circle()
            .fill(isActive ? Color.green : Color.red)
            .frame(width: 10, height: 10)
            .overlay(
                Circle()
                    .stroke(isActive ? Color.green.opacity(0.3) : Color.red.opacity(0.3), lineWidth: 4)
            )
    }
}

struct StatBox: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
        .font(.subheadline)
    }
}

// MARK: — Bridge ViewModel

class OKComputerBridge: ObservableObject {
    @Published var isConnected = false
    @Published var desktopIP = "192.168.1.x"
    @Published var hearingStatus = "idle"
    @Published var hearingEvents = 0
    @Published var hearingChunks = 0
    @Published var hearingTriggers = 0
    
    private var timer: Timer?
    
    init() {
        // Poll for status every 2 seconds
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            self.checkStatus()
        }
    }
    
    func checkStatus() {
        // In real implementation, this would ping the desktop server
        // For now, just simulate
        #if DEBUG
        isConnected = true
        desktopIP = "192.168.1.100"
        #endif
    }
    
    func ghostType(text: String, speed: Double) {
        // Send to desktop via HTTP
        guard let url = URL(string: "http://\(desktopIP):5413/ok/ghost_type") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["text": text, "speed": speed] as [String: Any]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request).resume()
    }
    
    func ghostMacro(text: String) {
        // Send to desktop via HTTP
        guard let url = URL(string: "http://\(desktopIP):5413/ok/ghost_macro") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["text": text, "delay": 0.5] as [String: Any]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request).resume()
    }
    
    func startHearing() {
        guard let url = URL(string: "http://\(desktopIP):5413/ok/hearing/start") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in
            DispatchQueue.main.async {
                self?.hearingStatus = "listening"
            }
        }.resume()
    }
    
    func stopHearing() {
        guard let url = URL(string: "http://\(desktopIP):5413/ok/hearing/stop") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in
            DispatchQueue.main.async {
                self?.hearingStatus = "idle"
            }
        }.resume()
    }
    
    func transmitTelepathy() {
        // Play 18kHz tone locally (desktop hears it)
        #if os(iOS)
        generateTone(frequency: 18000, duration: 0.5)
        #endif
        
        // Also notify desktop
        guard let url = URL(string: "http://\(desktopIP):5413/ok/telepathy") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["frequency": 18000.0, "duration": 0.5] as [String: Any]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request).resume()
    }
    
    private func generateTone(frequency: Double, duration: Double) {
        #if os(iOS)
        // Generate and play tone using AVAudioEngine
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        
        let sampleRate = 44100.0
        let numSamples = Int(duration * sampleRate)
        
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format!, frameCapacity: AVAudioFrameCount(numSamples)) else { return }
        
        buffer.frameLength = AVAudioFrameCount(numSamples)
        
        let data = buffer.floatChannelData![0]
        for i in 0..<numSamples {
            let t = Double(i) / sampleRate
            data[i] = Float(sin(2.0 * .pi * frequency * t) * 0.5) // Half volume
        }
        
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format!)
        
        do {
            try engine.start()
            player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
            player.play()
        } catch {
            print("Failed to play tone: \(error)")
        }
        #endif
    }
}

// MARK: — Preview

struct OKComputerView_Previews: PreviewProvider {
    static var previews: some View {
        OKComputerView()
    }
}
