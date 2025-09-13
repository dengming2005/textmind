# TextMind - AI-Enhanced Text Editor for macOS

A powerful, AI-enhanced text editor built with Swift and SwiftUI for macOS. Features include AI text improvement, OCR capabilities, and comprehensive file handling.

## Features

### 🤖 AI-Powered Text Enhancement
- **AI Improve**: Comprehensive text enhancement with professional tone and better organization
- **Fix Grammar**: Conservative grammar and spelling corrections while preserving your writing style
- **Summarize**: Create intelligent summaries of your text
- **LLM Integration**: Support for OpenAI, Claude (Anthropic), and custom API endpoints

### 📷 OCR (Optical Character Recognition)
- Extract text from images using Apple's Vision framework
- Multi-language support including English, Chinese, Japanese, Korean, and more
- Automatic language detection on macOS 13+
- High accuracy text recognition

### 📁 Advanced File Operations
- **Open Files**: Support for hidden files (like `.bashrc`, `.zshrc`) and various text formats
- **Save/Export**: Export to multiple formats with automatic filename generation
- **Encoding Support**: Multiple text encodings (UTF-8, ASCII, UTF-16, ISO Latin 1, etc.)
- **File Type Support**: `.txt`, `.md`, `.swift`, `.py`, `.js`, `.html`, `.css`, `.json`, `.xml`, and more

### ✨ User Interface
- Clean, modern SwiftUI interface
- Adjustable font sizes with multiple control methods
- Real-time processing indicators
- Comprehensive error handling and user feedback

## Screenshots

![Text Editor Interface](screenshots/main-interface.png)
![LLM Configuration](screenshots/llm-config.png)
![OCR Processing](screenshots/ocr-demo.png)

## Requirements

- macOS 12.0 or later
- Xcode 14.0 or later (for building from source)
- API keys for LLM services (OpenAI, Claude, or custom endpoints)

## Installation

### Option 1: Download Pre-built App
1. Download the latest release from the [Releases](https://github.com/dengming2005/textmind/releases) page
2. Unzip and drag `TextMind.app` to your Applications folder
3. Right-click and select "Open" to bypass Gatekeeper (first time only)

### Option 2: Build from Source
1. Clone this repository:
   ```bash
   git clone https://github.com/dengming2005/textmind.git
   cd textmind
   ```

2. Make the build script executable:
   ```bash
   chmod +x build_simple.sh
   ```

3. Build the app:
   ```bash
   ./build_simple.sh
   ```

4. The app will be created as `TextMind.app` in the project directory

## Configuration

### LLM Setup
1. Click the "⚙️ Config" button in the app
2. Select your provider (OpenAI, Claude, or Custom)
3. Enter your API credentials:
   - **OpenAI**: API key from OpenAI dashboard
   - **Claude**: API key from Anthropic console (starts with `sk-ant-`)
   - **Custom**: Your custom endpoint and credentials
4. Test the connection before saving

### Supported LLM Providers
- **OpenAI**: GPT-4, GPT-4o, GPT-3.5-turbo
- **Claude**: claude-3-sonnet, claude-3-opus, claude-3-haiku
- **Custom**: Any OpenAI-compatible API endpoint

## Usage

### Basic Text Editing
- Type or paste text into the editor
- Use font size controls (+/-) or trackpad gestures
- Open files including hidden configuration files

### AI Features
1. **AI Improve**: Select text and click "🤖 AI Improve" for comprehensive enhancement
2. **Fix Grammar**: Click "✏️ Fix Grammar" for conservative corrections
3. **Summarize**: Click "📋 Summarize" to create intelligent summaries

### OCR Processing
1. Click "📷 OCR Image"
2. Select an image file
3. The extracted text will replace the current content

### File Operations
- **New**: Clear the editor for a new document
- **Open**: Browse and open text files (including hidden files like `.bashrc`)
- **Save**: Export your text to a file

## Project Structure

```
textmind/
├── SimpleApp.swift          # Main application code
├── build_simple.sh          # Build script
├── create_icon.py           # Icon generation script
├── customize_icon.py        # Icon customization script
├── AppIcon.icns            # Application icon
├── README.md               # This file
├── LICENSE                 # License file
└── screenshots/            # App screenshots
```

## Development

### Building
The project uses a simple build script that compiles the Swift code directly:

```bash
./build_simple.sh
```

### Code Structure
- **EnhancedTextEditor**: Main SwiftUI view
- **ConfigurationView**: LLM configuration interface
- **LLM Integration**: API calls to various language models
- **OCR Processing**: Vision framework integration
- **File Operations**: Native macOS file handling

### Contributing
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Apple's Vision framework for OCR capabilities
- SwiftUI for the modern interface
- OpenAI and Anthropic for LLM APIs
- The Swift community for excellent documentation and examples

## Support

If you encounter issues or have questions:
1. Check the [Issues](https://github.com/dengming2005/textmind/issues) page
2. Create a new issue with detailed information
3. Include your macOS version and any error messages

## Roadmap

- [ ] Syntax highlighting for code files
- [ ] Plugin system for custom text processors
- [ ] Markdown preview mode
- [ ] Multiple document tabs
- [ ] Cloud storage integration
- [ ] Custom themes and appearance options

---

**Note**: This app requires API keys for AI features. The OCR functionality works offline using Apple's Vision framework.