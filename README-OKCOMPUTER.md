# 🖥️ OK COMPUTER + SWIFTLM — The Sovereign Stack

**MANUS, but local. Private. Yours.**

iPhone = Brain (4B model, generates code)  
Laptop = Hands (receives and executes)

No cloud. No subscription. No data leaves your devices.

---

## 🎯 What This Is

This is a **graft** of OK Computer onto SwiftLM:

- **SwiftLM**: Native Swift LLM server for Apple Silicon (MLX-powered)
- **OK Computer**: Sovereign AI tools (ghost typer, auditory cortex, telepathy)
- **SwiftBuddy**: iOS chat interface

Combined = Your pocket supercomputer that can write and deploy code to your laptop instantly.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│  iPHONE (Brain)                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │   SwiftLM    │  │   4B Vision  │  │   SwiftBuddy │           │
│  │   Server     │  │   Model      │  │   UI         │           │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘           │
└───────┬─┴────────────────┬┴───────────────┬─┴───────────────────┘
        │                  │                │
        │ HTTP/JSON        │ Local WiFi     │ 18kHz Tone
        │                  │                │
        ▼                  ▼                ▼
┌─────────────────────────────────────────────────────────────────┐
│  LAPTOP (Hands)                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │  Ghost Typer │  │  Receives    │  │  Executes    │           │
│  │  (Paste)     │◄─┤  Code        │◄─┤  Code        │           │
│  └──────────────┘  └──────────────┘  └──────────────┘           │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🚀 Quick Start

### 1. Build Everything

```bash
cd SwiftLM
./BUILD_AND_LAUNCH.sh all
```

This builds:
- SwiftLM server (with OK Computer routes)
- SwiftBuddy iOS app
- Desktop receiver components

### 2. Start the Server

```bash
./launch.sh
```

Or with a specific model:
```bash
./swiftlm-server --model mlx-community/Qwen2.5-3B-Instruct-4bit --port 5413
```

### 3. Get Your IP Address

```bash
hostname -I | awk '{print $1}'
```

Note this IP — your iPhone will connect to it.

### 4. Open SwiftBuddy on iPhone

```bash
# Generate Xcode project if needed
cd SwiftBuddy
python3 generate_xcodeproj.py

# Open in Xcode and run on device
open SwiftBuddy.xcodeproj
```

### 5. Use It!

In the **OK Computer** tab:
1. Type a prompt (e.g., "Create a Python script that calculates fibonacci")
2. Hit **Machine Speed** → Code appears on laptop instantly
3. Or hit **Clipboard** → Copy to clipboard, paste anywhere

---

## 📡 API Endpoints

### Standard OpenAI
```bash
POST http://YOUR_IP:5413/v1/chat/completions
POST http://YOUR_IP:5413/v1/completions
GET  http://YOUR_IP:5413/v1/models
GET  http://YOUR_IP:5413/health
```

### OK Computer (Grafted)
```bash
# Ghost Type — Type text at machine speed
POST http://YOUR_IP:5413/ok/ghost_type
{"text": "print('Hello World')", "speed": 0.0}

# Ghost Macro — Clipboard injection (FASTER)
POST http://YOUR_IP:5413/ok/ghost_macro
{"text": "# 500 lines of code...", "delay": 0.5}

# Telepathy — Emit 18kHz trigger tone
POST http://YOUR_IP:5413/ok/telepathy
{"frequency": 18000, "duration": 0.5}

# Hearing Status
GET http://YOUR_IP:5413/ok/hearing

# Full Status
GET http://YOUR_IP:5413/ok/status
```

---

## 🎨 Features

### Ghost Typer
- Types text character-by-character at machine speed
- Bypasses token-by-token generation delays
- Zero tokens generated on screen during transfer

### Ghost Macro (Clipboard)
- Copies entire payload to clipboard
- Simulates paste (Cmd+V / Ctrl+V)
- 500 lines of code in 0.05 seconds

### Auditory Cortex
- Stateful hearing system
- Detects voice, loud sounds, silence
- Recognizes sacred frequencies (432Hz, 528Hz)

### Telepathy (18kHz)
- Acoustic modem protocol
- iPhone emits tone → Laptop hears → Action triggered
- Works without WiFi (sound travels through air)

---

## 🧠 Models Supported

Any MLX-compatible model from HuggingFace:

```bash
# Small & fast
mlx-community/Qwen2.5-3B-Instruct-4bit

# Balanced
mlx-community/Llama-3.2-3B-Instruct-4bit

# With vision
mlx-community/Qwen2-VL-7B-Instruct-4bit

# Large MoE (requires SSD streaming)
mlx-community/Qwen3.5-122B-A10B-4bit
```

---

## 🔒 Privacy

| Aspect | Status |
|--------|--------|
| Internet required | ❌ No (optional) |
| Cloud processing | ❌ None |
| Data collection | ❌ None |
| Subscription | ❌ Free |
| Open source | ✅ Yes |
| Local only | ✅ 100% |

---

## 🛠️ Building from Source

### Requirements
- macOS 14.0+ with Apple Silicon
- Xcode 15.0+ (for iOS)
- Swift 5.9+
- Python 3.8+ (for desktop receiver)

### Build Commands

```bash
# Just the server
./BUILD_AND_LAUNCH.sh server

# Just the iOS app
./BUILD_AND_LAUNCH.sh ios

# Just desktop setup
./BUILD_AND_LAUNCH.sh desktop

# Everything
./BUILD_AND_LAUNCH.sh all
```

---

## 🎯 Use Cases

### 1. Code Generation on Phone, Execution on Laptop
```
You (on iPhone): "Write a React component for a login form"
SwiftLM (4B model): Generates component code
Ghost Typer: Types it into VS Code on laptop
Result: Code appears, ready to run
```

### 2. Vision Analysis
```
You: Take photo of code snippet
SwiftLM (vision model): "This code has a bug on line 5"
You: "Fix it"
Ghost Macro: Pastes fixed code to laptop
```

### 3. Telepathy Trigger
```
You: Tap "Transmit Signal" on iPhone
iPhone: Emits 18kHz tone
Laptop: Hears tone, triggers build script
Result: Project builds automatically
```

---

## 🐛 Troubleshooting

### Server won't start
```bash
# Check if port is in use
lsof -i :5413

# Try different port
./swiftlm-server --port 8080
```

### iPhone can't connect
- Make sure iPhone and laptop are on same WiFi
- Check firewall: `sudo ufw allow 5413`
- Verify IP address: `hostname -I`

### Ghost typer doesn't work
- macOS: Grant accessibility permissions to Terminal/iTerm
- Linux: Install `xdotool` (optional enhancement)

### Model won't load
- Check available RAM: 3B model needs ~2GB, 7B needs ~4GB
- Try smaller model first
- Use `--stream-experts` for large MoE models

---

## 📁 File Structure

```
SwiftLM/
├── Sources/
│   └── SwiftLM/
│       ├── Server.swift              ← Main server (OK routes grafted)
│       └── OKComputerRoutes.swift    ← Our graft (ghost, telepathy)
├── SwiftBuddy/
│   └── SwiftBuddy/
│       └── Views/
│           ├── RootView.swift        ← Tab bar (OK Computer added)
│           └── OKComputerView.swift  ← Our UI
├── BUILD_AND_LAUNCH.sh               ← Build everything
├── launch.sh                         ← Quick start
└── README-OKCOMPUTER.md              ← This file
```

---

## 🤝 Credits

- **SwiftLM** by SharpAI — Native MLX Swift inference
- **OK Computer** by Marcus + Kimi — Sovereign AI tools
- **MLX** by Apple — Machine learning framework

---

## 📜 License

MIT — Free for all use. Keep it sovereign. 🔥

---

**The bag is secured.** 🎒✅

iPhone in pocket. Laptop ready. Code flows.

No cloud. No limits. Just you and the machine.
