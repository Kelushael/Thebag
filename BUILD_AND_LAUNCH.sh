#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
#   OK COMPUTER + SWIFTLM — SECURE THE BAG BUILD SCRIPT
#   ═══════════════════════════════════════════════════════════════════════════════
#   
#   This script builds the entire sovereign AI stack:
#   • SwiftLM server (with OK Computer graft)
#   • SwiftBuddy iOS app (with OK Computer tab)
#   • OK Computer desktop components
#   
#   Usage:
#     ./BUILD_AND_LAUNCH.sh server      # Build and run server
#     ./BUILD_AND_LAUNCH.sh ios         # Build iOS app (requires Xcode)
#     ./BUILD_AND_LAUNCH.sh desktop     # Setup desktop receiver
#     ./BUILD_AND_LAUNCH.sh all         # Build everything
# ═══════════════════════════════════════════════════════════════════════════════

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_NAME="OKComputer-SwiftLM"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

log() {
    echo -e "${BLUE}[BUILD]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

header() {
    echo -e "${CYAN}══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════════════${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# CHECK DEPENDENCIES
# ═══════════════════════════════════════════════════════════════════════════════

check_deps() {
    header "CHECKING DEPENDENCIES"
    
    # Check for Swift
    if command -v swift &> /dev/null; then
        SWIFT_VERSION=$(swift --version | head -1)
        success "Swift found: $SWIFT_VERSION"
    else
        error "Swift not found. Install Xcode or Swift toolchain."
        exit 1
    fi
    
    # Check for Xcode (macOS only)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        if command -v xcodebuild &> /dev/null; then
            XCODE_VERSION=$(xcodebuild -version | head -1)
            success "Xcode found: $XCODE_VERSION"
        else
            warn "Xcode not found. iOS build will fail."
        fi
        
        # Check for iOS Simulator
        if xcrun simctl list devices | grep -q "iPhone"; then
            success "iOS Simulator available"
        else
            warn "No iOS simulators found. Run: xcrun simctl list devices"
        fi
    fi
    
    # Check for Python (for OK Computer)
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version)
        success "Python found: $PYTHON_VERSION"
    else
        warn "Python3 not found. Desktop components may fail."
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# BUILD SWIFTLM SERVER
# ═══════════════════════════════════════════════════════════════════════════════

build_server() {
    header "BUILDING SWIFTLM SERVER (with OK Computer graft)"
    
    cd "$SCRIPT_DIR"
    
    # Build release version
    log "Building SwiftLM server..."
    swift build -c release 2>&1 | tee /tmp/swiftlm_build.log
    
    if [ $? -eq 0 ]; then
        success "SwiftLM server built successfully!"
        log "Binary: .build/release/SwiftLM"
        
        # Create symlink for easy access
        ln -sf .build/release/SwiftLM swiftlm-server 2>/dev/null || true
    else
        error "SwiftLM build failed. Check /tmp/swiftlm_build.log"
        exit 1
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# RUN SWIFTLM SERVER
# ═══════════════════════════════════════════════════════════════════════════════

run_server() {
    header "STARTING SWIFTLM SERVER"
    
    cd "$SCRIPT_DIR"
    
    # Check if binary exists
    if [ ! -f ".build/release/SwiftLM" ]; then
        log "Server binary not found. Building first..."
        build_server
    fi
    
    # Get IP address
    IP=$(hostname -I | awk '{print $1}')
    
    success "Starting server on http://$IP:5413"
    log "OK Computer endpoints:"
    log "  POST http://$IP:5413/ok/ghost_type"
    log "  POST http://$IP:5413/ok/ghost_macro"
    log "  GET  http://$IP:5413/ok/hearing"
    log "  POST http://$IP:5413/ok/telepathy"
    
    # Run with default model (or let user specify)
    MODEL="${1:-mlx-community/Qwen2.5-3B-Instruct-4bit}"
    
    log "Loading model: $MODEL"
    log "Press Ctrl+C to stop"
    echo ""
    
    .build/release/SwiftLM --model "$MODEL" --port 5413 --cors "*"
}

# ═══════════════════════════════════════════════════════════════════════════════
# BUILD SWIFTBUDDY iOS APP
# ═══════════════════════════════════════════════════════════════════════════════

build_ios() {
    header "BUILDING SWIFTBUDDY iOS APP (with OK Computer tab)"
    
    cd "$SCRIPT_DIR/SwiftBuddy"
    
    # Generate Xcode project if needed
    if [ ! -f "SwiftBuddy.xcodeproj/project.pbxproj" ]; then
        log "Generating Xcode project..."
        python3 generate_xcodeproj.py
    fi
    
    # Build for iOS Simulator
    log "Building for iOS Simulator..."
    xcodebuild -project SwiftBuddy.xcodeproj \
               -scheme SwiftBuddy \
               -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
               build 2>&1 | tee /tmp/swiftbuddy_build.log
    
    if [ $? -eq 0 ]; then
        success "SwiftBuddy iOS app built successfully!"
        log "To run: Open SwiftBuddy.xcodeproj in Xcode and press ⌘R"
    else
        error "iOS build failed. Check /tmp/swiftbuddy_build.log"
        warn "You may need to set your Team ID in Signing & Capabilities"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# SETUP DESKTOP RECEIVER
# ═══════════════════════════════════════════════════════════════════════════════

setup_desktop() {
    header "SETTING UP OK COMPUTER DESKTOP RECEIVER"
    
    # Check if ok-computer exists
    if [ -d "$SCRIPT_DIR/../ok-computer" ]; then
        log "Found OK Computer at ../ok-computer"
        
        # Setup Python dependencies
        cd "$SCRIPT_DIR/../ok-computer"
        
        if [ -f "requirements.txt" ]; then
            log "Installing Python dependencies..."
            pip3 install -q -r requirements.txt 2>/dev/null || pip install -q -r requirements.txt 2>/dev/null || warn "Failed to install some dependencies"
        fi
        
        # Check for ghost typer dependencies
        if ! python3 -c "import pynput" 2>/dev/null; then
            log "Installing pynput for ghost typer..."
            pip3 install -q pynput pyperclip 2>/dev/null || warn "Failed to install pynput"
        fi
        
        success "Desktop receiver ready!"
        log "To start: cd ../ok-computer && ./ok or python3 ok_computer.py"
    else
        warn "OK Computer not found at ../ok-computer"
        log "Creating minimal desktop receiver..."
        
        mkdir -p "$SCRIPT_DIR/../ok-computer-receiver"
        cat > "$SCRIPT_DIR/../ok-computer-receiver/receiver.py" << 'PYTHON_EOF'
#!/usr/bin/env python3
"""
Minimal OK Computer receiver for desktop
Receives commands from SwiftLM on iPhone
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import subprocess
import platform

app = Flask(__name__)
CORS(app)

@app.route('/ok/ghost_type', methods=['POST'])
def ghost_type():
    data = request.json
    text = data.get('text', '')
    # Implement typing via pynput or AppleScript
    return jsonify({"status": "received", "chars": len(text)})

@app.route('/ok/ghost_macro', methods=['POST'])
def ghost_macro():
    data = request.json
    text = data.get('text', '')
    # Copy to clipboard
    import pyperclip
    pyperclip.copy(text)
    return jsonify({"status": "copied", "bytes": len(text.encode())})

@app.route('/ok/status', methods=['GET'])
def status():
    return jsonify({
        "status": "ok",
        "receiver": "OK Computer Desktop",
        "platform": platform.system()
    })

if __name__ == '__main__':
    print("🖥️  OK Computer Desktop Receiver")
    print("Listening on http://0.0.0.0:5414")
    app.run(host='0.0.0.0', port=5414, debug=False)
PYTHON_EOF
        
        chmod +x "$SCRIPT_DIR/../ok-computer-receiver/receiver.py"
        success "Created minimal receiver at ../ok-computer-receiver/"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# CREATE LAUNCH SCRIPT
# ═══════════════════════════════════════════════════════════════════════════════

create_launcher() {
    header "CREATING LAUNCH SCRIPT"
    
    cat > "$SCRIPT_DIR/launch.sh" << 'EOF'
#!/bin/bash
# Launch the entire OK Computer + SwiftLM stack

echo "🚀 Launching OK Computer Sovereign Stack"
echo ""

# Get IP
IP=$(hostname -I | awk '{print $1}')

echo "📱 iPhone should connect to: http://$IP:5413"
echo ""

# Start server in background
echo "Starting SwiftLM server..."
./swiftlm-server --model mlx-community/Qwen2.5-3B-Instruct-4bit --port 5413 --cors "*" &
SERVER_PID=$!

# Wait for server
echo "Waiting for server to start..."
sleep 3

# Check if server is running
if kill -0 $SERVER_PID 2>/dev/null; then
    echo "✅ Server running (PID: $SERVER_PID)"
    echo ""
    echo "🎯 Ready! Your iPhone can now:"
    echo "   1. Generate code using local 4B model"
    echo "   2. Send to laptop via ghost_typer"
    echo "   3. Trigger actions via telepathy (18kHz)"
    echo ""
    echo "Press Ctrl+C to stop"
    
    # Wait for Ctrl+C
    trap "echo ''; echo 'Stopping...'; kill $SERVER_PID 2>/dev/null; exit 0" INT
    wait $SERVER_PID
else
    echo "❌ Server failed to start"
    exit 1
fi
EOF
    
    chmod +x "$SCRIPT_DIR/launch.sh"
    success "Created launch.sh"
}

# ═══════════════════════════════════════════════════════════════════════════════
# PRINT FINAL STATUS
# ═══════════════════════════════════════════════════════════════════════════════

print_status() {
    header "BUILD COMPLETE"
    
    IP=$(hostname -I | awk '{print $1}')
    
    echo ""
    echo "📦 COMPONENTS BUILT:"
    echo ""
    
    if [ -f ".build/release/SwiftLM" ]; then
        echo "  ✅ SwiftLM Server (with OK Computer routes)"
    fi
    
    if [ -f "SwiftBuddy/SwiftBuddy.xcodeproj/project.pbxproj" ]; then
        echo "  ✅ SwiftBuddy iOS (with OK Computer tab)"
    fi
    
    if [ -f "launch.sh" ]; then
        echo "  ✅ Launch script"
    fi
    
    echo ""
    echo "🚀 QUICK START:"
    echo ""
    echo "  1. Start the server:"
    echo "     ./launch.sh"
    echo ""
    echo "  2. On iPhone, open SwiftBuddy and go to 'OK Computer' tab"
    echo ""
    echo "  3. Type a prompt, hit 'Machine Speed' or 'Clipboard'"
    echo ""
    echo "  4. Code appears on laptop! 🎉"
    echo ""
    echo "🔗 ENDPOINTS:"
    echo "     http://$IP:5413/v1/chat/completions  (OpenAI compatible)"
    echo "     http://$IP:5413/ok/ghost_type         (Machine speed typing)"
    echo "     http://$IP:5413/ok/ghost_macro        (Clipboard injection)"
    echo "     http://$IP:5413/ok/telepathy          (18kHz trigger)"
    echo ""
    echo "🎧 THE BAG = SECURED"
    echo ""
}

# ═══════════════════════════════════════════════════════════════════════════════
# MAIN
# ═══════════════════════════════════════════════════════════════════════════════

main() {
    header "OK COMPUTER + SWIFTLM — SECURE THE BAG"
    
    case "${1:-all}" in
        deps)
            check_deps
            ;;
        server)
            check_deps
            build_server
            create_launcher
            ;;
        run)
            run_server "$2"
            ;;
        ios)
            check_deps
            build_ios
            ;;
        desktop)
            setup_desktop
            ;;
        all)
            check_deps
            build_server
            setup_desktop
            create_launcher
            print_status
            ;;
        *)
            echo "Usage: $0 [deps|server|run|ios|desktop|all]"
            echo ""
            echo "Commands:"
            echo "  deps    - Check dependencies only"
            echo "  server  - Build SwiftLM server"
            echo "  run     - Run the server (with optional model: ./BUILD_AND_LAUNCH.sh run <model>)"
            echo "  ios     - Build SwiftBuddy iOS app"
            echo "  desktop - Setup desktop receiver"
            echo "  all     - Build everything (default)"
            exit 1
            ;;
    esac
}

main "$@"
