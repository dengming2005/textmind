#!/bin/bash

echo "🔨 Building TextMind..."

# Clean up
rm -rf TextMind.app

# Create app bundle
mkdir -p TextMind.app/Contents/MacOS
mkdir -p TextMind.app/Contents/Resources

# Create Info.plist
cat > TextMind.app/Contents/Info.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>TextMind</string>
    <key>CFBundleIdentifier</key>
    <string>com.example.textmind</string>
    <key>CFBundleName</key>
    <string>TextMind</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>10.15</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
EOF

# Compile the Swift app
echo "Compiling TextMind..."
swiftc -parse-as-library -framework SwiftUI -framework AppKit -framework UniformTypeIdentifiers -framework Vision \
    -target arm64-apple-macosx12.0 \
    -o TextMind.app/Contents/MacOS/TextMind \
    SimpleApp.swift

if [ $? -eq 0 ]; then
    echo "✅ TextMind built successfully!"
    echo "📱 App created: TextMind.app"
    
    # Make executable
    chmod +x TextMind.app/Contents/MacOS/TextMind
    
    # Copy icon if it exists
    if [ -f "AppIcon.icns" ]; then
        cp AppIcon.icns TextMind.app/Contents/Resources/
        echo "📱 Icon added to app bundle"
    else
        echo "⚠️  AppIcon.icns not found - app will have default icon"
    fi
    
    echo ""
    echo "🎯 TextMind features:"
    echo "   - AI-powered text enhancement"
    echo "   - 🤖 AI Improve button (blue)"
    echo "   - 📋 Summarize button"
    echo "   - ✏️ Fix Grammar button"
    echo "   - 📷 OCR Image button"
    echo "   - Advanced file operations"
    echo ""
    echo "🚀 Opening TextMind..."
    open TextMind.app
    
else
    echo "❌ Build failed!"
    exit 1
fi