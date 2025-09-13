import SwiftUI
import AppKit
import UniformTypeIdentifiers
import Vision
import Foundation

@main
struct TextMind: App {
    var body: some Scene {
        WindowGroup {
            EnhancedTextEditor()
        }
        .windowToolbarStyle(.unified(showsTitle: false))
        .windowStyle(.hiddenTitleBar)
    }
}

// LLM Configuration
struct LLMConfig {
    static var apiBaseURL = "https://api.openai.com/v1"  // Your custom endpoint
    static var apiToken = ""  // Your API token
    static var model = "gpt-4o"  // Default to gpt-4o like your Python code
}

// Kiro-style Button Component
struct KiroButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(isHovered ? .white : Color(red: 0.8, green: 0.8, blue: 0.8))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isHovered ? Color(red: 0.3, green: 0.3, blue: 0.3) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(red: 0.4, green: 0.4, blue: 0.4), lineWidth: 0.5)
                    .opacity(isHovered ? 1 : 0.3)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
        .help(title)
    }
}

struct EnhancedTextEditor: View {
    @State private var text = ""
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showingOpenPanel = false
    @State private var showingSavePanel = false
    @State private var showingImagePicker = false
    @State private var showingConfigPanel = false
    @State private var showingTranslatePanel = false
    @State private var isProcessingAI = false
    @State private var isProcessingOCR = false
    @State private var currentFileURL: URL?
    @State private var fontSize: CGFloat = 14
    
    // Search functionality
    @State private var searchText = ""
    @State private var searchResults: [NSRange] = []
    @State private var currentSearchIndex = 0
    @State private var isSearching = false
    
    // LLM Configuration states
    @State private var apiBaseURL = LLMConfig.apiBaseURL
    @State private var apiToken = LLMConfig.apiToken
    @State private var model = LLMConfig.model
    
    var body: some View {
        VStack(spacing: 0) {
            // Dark toolbar with rounded buttons
            VStack(spacing: 0) {
                HStack(spacing: 4) {
                    KiroButton(icon: "doc.badge.plus", title: "New") {
                        text = ""
                        currentFileURL = nil
                        clearSearch()
                    }
                    
                    KiroButton(icon: "folder", title: "Open") {
                        openFileWithNativePanel()
                    }
                    
                    KiroButton(icon: "arrow.down.doc", title: "Save") {
                        showingSavePanel = true
                    }
                    
                    KiroButton(icon: "gearshape", title: "Settings") {
                        showingConfigPanel = true
                    }
                    
                    // Separator
                    Rectangle()
                        .fill(Color(red: 0.4, green: 0.4, blue: 0.4))
                        .frame(width: 1, height: 16)
                        .opacity(0.3)
                        .padding(.horizontal, 6)
                    
                    KiroButton(icon: "sparkles", title: "AI Enhance") {
                        performAIImprovement()
                    }
                    .disabled(isProcessingAI || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    
                    KiroButton(icon: "list.bullet.rectangle", title: "Summarize") {
                        performSummary()
                    }
                    .disabled(isProcessingAI || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    
                    KiroButton(icon: "text.badge.checkmark", title: "Grammar") {
                        performGrammarFix()
                    }
                    .disabled(isProcessingAI || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    
                    KiroButton(icon: "globe", title: "Translate") {
                        showingTranslatePanel = true
                    }
                    .disabled(isProcessingAI || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    
                    KiroButton(icon: "camera.viewfinder", title: "OCR") {
                        showingImagePicker = true
                    }
                    .disabled(isProcessingOCR)
                    
                    Spacer()
                    
                    // Processing indicators
                    if isProcessingAI {
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            Text("AI Connected")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    if isProcessingOCR {
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                                .progressViewStyle(CircularProgressViewStyle(tint: .orange))
                            Text("Processing...")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color(red: 0.12, green: 0.12, blue: 0.12))
            }
            
            // Dark text editor
            ZStack {
                Color(red: 0.1, green: 0.1, blue: 0.1)
                
                TextEditor(text: $text)
                    .font(.system(size: fontSize, design: .default))
                    .foregroundColor(.white)
                    .padding(16)
                    .background(Color.clear)
            }
            
            // Bottom status bar
            HStack {
                // Document info
                if let url = currentFileURL {
                    Text(url.lastPathComponent)
                        .font(.caption)
                        .foregroundColor(.gray)
                } else {
                    Text("Untitled")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Font controls
                HStack(spacing: 8) {
                    Button("−") {
                        if fontSize > 8 { fontSize -= 1 }
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.gray)
                    
                    Text("\(Int(fontSize))px")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(width: 35)
                    
                    Button("+") {
                        if fontSize < 72 { fontSize += 1 }
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Word count
                let wordCount = text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.count
                Text("\(wordCount) words")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(Color(red: 0.08, green: 0.08, blue: 0.08))
        }
        .frame(minWidth: 800, minHeight: 600)
        .navigationTitle("")
        .background(Color(red: 0.1, green: 0.1, blue: 0.1))
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                        .font(.system(size: 14))
                    
                    TextField("Search", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 14))
                        .frame(width: 220, height: 28)
                        .controlSize(.regular)
                        .onChange(of: searchText) { _ in
                            performSearch()
                        }
                        .onSubmit {
                            if !searchResults.isEmpty {
                                nextSearchResult()
                            }
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            clearSearch()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                    }
                    
                    if !searchResults.isEmpty {
                        Text("\(currentSearchIndex + 1)/\(searchResults.count)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        
                        Button(action: previousSearchResult) {
                            Image(systemName: "chevron.up")
                                .foregroundColor(.secondary)
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        .disabled(searchResults.isEmpty)
                        
                        Button(action: nextSearchResult) {
                            Image(systemName: "chevron.down")
                                .foregroundColor(.secondary)
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        .disabled(searchResults.isEmpty)
                    }
                }
                .frame(height: 32)
            }
        }

        .fileExporter(
            isPresented: $showingSavePanel,
            document: TextDocument(content: text),
            contentType: .plainText,
            defaultFilename: generateFileName()
        ) { result in
            handleFileSave(result)
        }
        .fileImporter(
            isPresented: $showingImagePicker,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            handleImageImport(result)
        }
        .sheet(isPresented: $showingConfigPanel) {
            ConfigurationView(
                apiBaseURL: $apiBaseURL,
                apiToken: $apiToken,
                model: $model,
                onSave: {
                    LLMConfig.apiBaseURL = apiBaseURL
                    LLMConfig.apiToken = apiToken
                    LLMConfig.model = model
                    showingConfigPanel = false
                    showAlert("✅ Configuration Saved", "LLM settings have been updated!")
                },
                onCancel: {
                    showingConfigPanel = false
                }
            )
        }
        .sheet(isPresented: $showingTranslatePanel) {
            TranslateView(
                text: $text,
                onTranslate: { fromLang, toLang in
                    performTranslation(from: fromLang, to: toLang)
                },
                onCancel: {
                    showingTranslatePanel = false
                }
            )
        }
        .alert(alertTitle, isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var windowTitle: String {
        if let url = currentFileURL {
            return "TextMind - \(url.lastPathComponent)"
        }
        return "TextMind"
    }
    
    // MARK: - File Operations
    
    private func openFileWithNativePanel() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        
        // Show hidden files (like .bashrc, .zshrc, etc.)
        panel.showsHiddenFiles = true
        
        // Allow all file types - don't restrict by content type
        panel.allowedContentTypes = []
        
        // Set initial directory to user's home folder to easily find dotfiles
        panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                print("📂 Selected file: \(url.path)")
                self.loadFile(from: url)
            } else {
                print("❌ File selection cancelled or failed")
            }
        }
    }
    
    private func loadFile(from url: URL) {
        let fileName = url.lastPathComponent.isEmpty ? url.path : url.lastPathComponent
        print("📖 Attempting to load file: \(fileName)")
        
        // Special handling for hidden files
        if fileName.hasPrefix(".") {
            print("🔍 Loading hidden file: \(fileName)")
        }
        
        guard FileManager.default.fileExists(atPath: url.path) else {
            showAlert("Error", "File does not exist: \(fileName)")
            return
        }
        
        // Check if it's a directory
        var isDirectory: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
        if isDirectory.boolValue {
            showAlert("Error", "Cannot open directory: \(fileName)")
            return
        }
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            text = content
            currentFileURL = url
            print("✅ Successfully loaded file with UTF-8 encoding")
            
            // Special success message for hidden files
            if fileName.hasPrefix(".") {
                showAlert("Success", "Hidden file '\(fileName)' opened successfully! 🔍")
            } else {
                showAlert("Success", "File '\(fileName)' opened successfully!")
            }
        } catch {
            print("⚠️ UTF-8 failed, trying other encodings...")
            
            // Try other encodings - expanded list for various file types
            let encodings: [String.Encoding] = [
                .ascii, 
                .utf16, 
                .utf16BigEndian,
                .utf16LittleEndian,
                .utf32,
                .isoLatin1, 
                .macOSRoman,
                .windowsCP1252
            ]
            var loaded = false
            
            for encoding in encodings {
                do {
                    let content = try String(contentsOf: url, encoding: encoding)
                    text = content
                    currentFileURL = url
                    loaded = true
                    print("✅ Successfully loaded file with encoding: \(encoding)")
                    
                    if fileName.hasPrefix(".") {
                        showAlert("Success", "Hidden file '\(fileName)' opened successfully! 🔍")
                    } else {
                        showAlert("Success", "File '\(fileName)' opened successfully!")
                    }
                    break
                } catch {
                    print("❌ Failed with encoding: \(encoding)")
                    continue
                }
            }
            
            if !loaded {
                print("❌ All encodings failed")
                showAlert("Error", "Could not read file '\(fileName)'. The file may be binary, empty, or use an unsupported encoding.")
            }
        }
    }
    
    private func handleFileOpen(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { 
                showAlert("Error", "No file selected")
                return 
            }
            
            print("📂 Attempting to open file: \(url.path)")
            
            // Check if file exists and is readable
            guard FileManager.default.fileExists(atPath: url.path) else {
                showAlert("Error", "File does not exist: \(url.lastPathComponent)")
                return
            }
            
            do {
                let content = try String(contentsOf: url, encoding: .utf8)
                text = content
                currentFileURL = url
                print("✅ Successfully opened file with UTF-8 encoding")
                showAlert("Success", "File '\(url.lastPathComponent)' opened successfully!")
            } catch {
                print("⚠️ UTF-8 failed, trying other encodings...")
                
                // Try other encodings
                let encodings: [String.Encoding] = [.ascii, .utf16, .isoLatin1, .macOSRoman]
                var loaded = false
                
                for encoding in encodings {
                    do {
                        let content = try String(contentsOf: url, encoding: encoding)
                        text = content
                        currentFileURL = url
                        loaded = true
                        print("✅ Successfully opened file with encoding: \(encoding)")
                        showAlert("Success", "File '\(url.lastPathComponent)' opened successfully!")
                        break
                    } catch {
                        print("❌ Failed with encoding: \(encoding)")
                        continue
                    }
                }
                
                if !loaded {
                    print("❌ All encodings failed")
                    showAlert("Error", "Could not read file '\(url.lastPathComponent)'. The file may be binary or use an unsupported encoding.")
                }
            }
            
        case .failure(let error):
            print("❌ File selection failed: \(error)")
            showAlert("Error", "Failed to open file: \(error.localizedDescription)")
        }
    }
    
    private func handleFileSave(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            currentFileURL = url
            showAlert("Success", "File saved successfully!")
        case .failure(let error):
            showAlert("Error", "Failed to save file: \(error.localizedDescription)")
        }
    }
    
    private func generateFileName() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HH-mm-ss"
        return "text-\(formatter.string(from: Date())).txt"
    }
    
    // MARK: - AI Operations
    
    private func performAIImprovement() {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard !LLMConfig.apiToken.isEmpty else {
            showAlert("⚙️ Configuration Required", "Please configure your LLM API settings first by clicking the Config button.")
            return
        }
        
        isProcessingAI = true
        
        Task {
            do {
                let improvedText = try await callLLMForImprovement(text)
                
                await MainActor.run {
                    text = improvedText
                    isProcessingAI = false
                    showAlert("✨ AI Complete", "Your text has been comprehensively improved by the LLM!")
                }
            } catch {
                await MainActor.run {
                    isProcessingAI = false
                    showAlert("❌ AI Error", "Failed to improve text: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func performSummary() {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard !LLMConfig.apiToken.isEmpty else {
            showAlert("⚙️ Configuration Required", "Please configure your LLM API settings first.")
            return
        }
        
        isProcessingAI = true
        
        Task {
            do {
                let summary = try await callLLMForSummary(text)
                
                await MainActor.run {
                    text = summary
                    isProcessingAI = false
                    showAlert("📋 Summary Complete", "Created an intelligent summary using LLM!")
                }
            } catch {
                await MainActor.run {
                    isProcessingAI = false
                    showAlert("❌ AI Error", "Failed to create summary: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func performGrammarFix() {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard !LLMConfig.apiToken.isEmpty else {
            showAlert("⚙️ Configuration Required", "Please configure your LLM API settings first.")
            return
        }
        
        isProcessingAI = true
        
        Task {
            do {
                let correctedText = try await callLLMForGrammarFix(text)
                
                await MainActor.run {
                    text = correctedText
                    isProcessingAI = false
                    showAlert("✏️ Grammar Fixed", "Grammar and style corrected by LLM!")
                }
            } catch {
                await MainActor.run {
                    isProcessingAI = false
                    showAlert("❌ AI Error", "Failed to fix grammar: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func performTranslation(from: String, to: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard !LLMConfig.apiToken.isEmpty else {
            showAlert("⚙️ Configuration Required", "Please configure your LLM API settings first.")
            return
        }
        
        isProcessingAI = true
        showingTranslatePanel = false
        
        Task {
            do {
                let translatedText = try await callLLMForTranslation(text, from: from, to: to)
                
                await MainActor.run {
                    text = translatedText
                    isProcessingAI = false
                    showAlert("🌍 Translation Complete", "Text translated from \(from) to \(to)!")
                }
            } catch {
                await MainActor.run {
                    isProcessingAI = false
                    showAlert("❌ Translation Error", "Failed to translate text: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - LLM API Calls
    
    private func callLLMForImprovement(_ inputText: String) async throws -> String {
        let prompt = """
        Please comprehensively improve the following text. Focus on:
        1. Grammar and spelling corrections
        2. Clarity and readability improvements
        3. Better word choices and vocabulary
        4. Improved sentence structure and flow
        5. Professional tone and style
        6. Logical organization and coherence
        
        Provide only the improved text without explanations or comments.
        
        Original text:
        \(inputText)
        """
        
        return try await callLLMAPI(prompt: prompt)
    }
    
    private func callLLMForSummary(_ inputText: String) async throws -> String {
        let prompt = """
        Please create a comprehensive summary of the following text. Include:
        1. Main key points and themes
        2. Important details and facts
        3. Conclusions or outcomes
        4. Structure it with clear headings and bullet points
        
        Make it concise but comprehensive. Format it professionally.
        
        Text to summarize:
        \(inputText)
        """
        
        return try await callLLMAPI(prompt: prompt)
    }
    
    private func callLLMForGrammarFix(_ inputText: String) async throws -> String {
        let prompt = """
        Please fix all grammar, spelling, and punctuation errors in the following text. Also improve:
        1. Sentence structure
        2. Word usage and vocabulary
        3. Consistency in tense and style
        4. Clarity and readability
        
        Keep the original meaning and tone. Provide only the corrected text.
        
        Text to fix:
        \(inputText)
        """
        
        return try await callLLMAPI(prompt: prompt)
    }
    
    private func callLLMForTranslation(_ inputText: String, from: String, to: String) async throws -> String {
        let prompt = """
        Please translate the following text from \(from) to \(to). 
        
        Requirements:
        1. Maintain the original meaning and context
        2. Use natural, fluent language in the target language
        3. Preserve formatting and structure
        4. Keep proper nouns and technical terms appropriate for the target language
        5. Provide only the translated text without explanations
        
        Text to translate:
        \(inputText)
        """
        
        return try await callLLMAPI(prompt: prompt)
    }
    
    private func callLLMAPI(prompt: String) async throws -> String {
        // Determine API endpoint and format based on provider
        let isAnthropic = LLMConfig.apiBaseURL.contains("anthropic")
        let endpoint = isAnthropic ? "/messages" : "/chat/completions"
        
        guard let url = URL(string: "\(LLMConfig.apiBaseURL)\(endpoint)") else {
            print("❌ Invalid URL: \(LLMConfig.apiBaseURL)\(endpoint)")
            throw LLMError.invalidURL
        }
        
        print("🔗 Calling API: \(url)")
        print("🤖 Model: \(LLMConfig.model)")
        print("🔑 Token: \(LLMConfig.apiToken.prefix(10))...")
        
        // Create request body based on provider
        let requestBody: [String: Any]
        
        if isAnthropic {
            // Claude/Anthropic format
            requestBody = [
                "model": LLMConfig.model,
                "max_tokens": 4000,
                "messages": [
                    [
                        "role": "user",
                        "content": prompt
                    ]
                ]
            ]
        } else {
            // OpenAI format (default)
            requestBody = [
                "model": LLMConfig.model,
                "messages": [
                    [
                        "role": "user",
                        "content": prompt
                    ]
                ],
                "max_tokens": 4000,
                "temperature": 0.3
            ]
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(LLMConfig.apiToken)", forHTTPHeaderField: "Authorization")
        
        // Add provider-specific headers
        if isAnthropic {
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        }
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: requestBody, options: .prettyPrinted)
            request.httpBody = jsonData
            print("📤 Request body: \(String(data: jsonData, encoding: .utf8) ?? "nil")")
        } catch {
            print("❌ Failed to encode request body")
            throw LLMError.encodingError
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Invalid HTTP response")
            throw LLMError.invalidResponse
        }
        
        print("📡 Response status: \(httpResponse.statusCode)")
        print("📥 Response body: \(String(data: data, encoding: .utf8) ?? "nil")")
        
        guard httpResponse.statusCode == 200 else {
            // Try to get error details from response
            if let errorData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                print("❌ Error response: \(errorData)")
                
                // Handle different error formats
                var errorMessage = "Unknown error"
                
                if let error = errorData["error"] as? [String: Any],
                   let message = error["message"] as? String {
                    errorMessage = message
                } else if let message = errorData["message"] as? String {
                    errorMessage = message
                } else if let detail = errorData["detail"] as? String {
                    errorMessage = detail
                }
                
                throw LLMError.apiErrorWithMessage(httpResponse.statusCode, errorMessage)
            }
            throw LLMError.apiError(httpResponse.statusCode)
        }
        
        // Parse response based on provider
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            print("❌ Failed to parse JSON response")
            throw LLMError.parsingError
        }
        
        let content: String
        
        if isAnthropic {
            // Claude response format
            guard let contentArray = json["content"] as? [[String: Any]],
                  let firstContent = contentArray.first,
                  let text = firstContent["text"] as? String else {
                print("❌ Failed to parse Claude response format")
                throw LLMError.parsingError
            }
            content = text
        } else {
            // OpenAI response format
            guard let choices = json["choices"] as? [[String: Any]],
                  let firstChoice = choices.first,
                  let message = firstChoice["message"] as? [String: Any],
                  let messageContent = message["content"] as? String else {
                print("❌ Failed to parse OpenAI response format")
                throw LLMError.parsingError
            }
            content = messageContent
        }
        
        print("✅ Successfully got response from LLM")
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - AI Processing Functions (Fallback)
    
    private func improveText(_ input: String) -> String {
        let header = """
        ✨ AI-Enhanced Text
        ═══════════════════════════════════════
        📝 Original length: \(input.count) characters
        🤖 Improvements: Grammar, clarity, style, professionalism
        ⏰ Processed: \(DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium))
        
        """
        
        var improved = input
        
        // Basic improvements
        improved = improved.replacingOccurrences(of: "very good", with: "excellent")
        improved = improved.replacingOccurrences(of: "very bad", with: "terrible")
        improved = improved.replacingOccurrences(of: "a lot of", with: "numerous")
        improved = improved.replacingOccurrences(of: "can't", with: "cannot")
        improved = improved.replacingOccurrences(of: "won't", with: "will not")
        improved = improved.replacingOccurrences(of: "don't", with: "do not")
        
        // Fix multiple spaces
        improved = improved.replacingOccurrences(of: "  +", with: " ", options: .regularExpression)
        
        return header + improved + "\n\n📊 Enhancement Summary:\n• Improved professional tone\n• Enhanced clarity and readability\n• Fixed common grammar issues"
    }
    
    private func createSummary(_ input: String) -> String {
        let sentences = input.components(separatedBy: CharacterSet(charactersIn: ".!?"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0.count > 10 }
        
        let wordCount = input.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.count
        
        let header = """
        📋 AI Summary
        ═══════════════════════════════════════
        📊 Original: \(wordCount) words, \(sentences.count) sentences
        🎯 Summary created: \(DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium))
        
        """
        
        var summary = "🔑 Key Points:\n\n"
        
        let keyPoints = Array(sentences.prefix(3))
        for (index, point) in keyPoints.enumerated() {
            summary += "\(index + 1). \(point)\n\n"
        }
        
        summary += "💡 This summary captures the main ideas from the original text."
        
        return header + summary
    }
    
    private func fixGrammar(_ input: String) -> String {
        let header = """
        ✏️ Grammar & Spelling Corrections
        ═══════════════════════════════════════
        📝 Original length: \(input.count) characters
        🔍 Corrections applied: Grammar, spelling, punctuation
        ⏰ Processed: \(DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium))
        
        """
        
        var corrected = input
        
        // Common grammar fixes
        corrected = corrected.replacingOccurrences(of: "it's own", with: "its own")
        corrected = corrected.replacingOccurrences(of: "your welcome", with: "you're welcome")
        corrected = corrected.replacingOccurrences(of: "there own", with: "their own")
        corrected = corrected.replacingOccurrences(of: "could of", with: "could have")
        corrected = corrected.replacingOccurrences(of: "would of", with: "would have")
        corrected = corrected.replacingOccurrences(of: "should of", with: "should have")
        
        // Fix spacing around punctuation
        corrected = corrected.replacingOccurrences(of: " ,", with: ",")
        corrected = corrected.replacingOccurrences(of: " .", with: ".")
        corrected = corrected.replacingOccurrences(of: " !", with: "!")
        corrected = corrected.replacingOccurrences(of: " ?", with: "?")
        
        return header + corrected
    }
    
    // MARK: - OCR Operations
    
    private func handleImageImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            performOCR(on: url)
        case .failure(let error):
            showAlert("OCR Error", "Failed to select image: \(error.localizedDescription)")
        }
    }
    
    private func performOCR(on imageURL: URL) {
        isProcessingOCR = true
        
        Task {
            do {
                let extractedText = try await extractTextFromImage(imageURL)
                
                await MainActor.run {
                    isProcessingOCR = false
                    text = extractedText
                    currentFileURL = nil
                    showAlert("📷 OCR Complete", "Successfully extracted text from image!")
                }
            } catch {
                await MainActor.run {
                    isProcessingOCR = false
                    showAlert("OCR Error", error.localizedDescription)
                }
            }
        }
    }
    
    @available(macOS 10.15, *)
    private func extractTextFromImage(_ imageURL: URL) async throws -> String {
        guard let image = NSImage(contentsOf: imageURL) else {
            throw OCRError.invalidImage
        }
        
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            throw OCRError.imageConversionFailed
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation],
                      !observations.isEmpty else {
                    continuation.resume(throwing: OCRError.noTextFound)
                    return
                }
                
                let extractedText = processVisionResults(observations, imageName: imageURL.lastPathComponent)
                continuation.resume(returning: extractedText)
            }
            
            // Configure for best results
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            
            // Support multiple languages including Chinese
            request.recognitionLanguages = [
                "en-US", "en-GB",
                "zh-CN", "zh-TW", "zh-HK", "zh-SG",
                "ja-JP", "ko-KR",
                "es-ES", "fr-FR", "de-DE", "it-IT", "pt-BR", "ru-RU"
            ]
            
            // Enable automatic language detection on macOS 13+
            if #available(macOS 13.0, *) {
                request.automaticallyDetectsLanguage = true
            }
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    private func processVisionResults(_ observations: [VNRecognizedTextObservation], imageName: String) -> String {
        var textBlocks: [(text: String, boundingBox: CGRect, confidence: Float)] = []
        
        // Extract text from observations
        for observation in observations {
            guard let candidate = observation.topCandidates(1).first else { continue }
            
            textBlocks.append((
                text: candidate.string,
                boundingBox: observation.boundingBox,
                confidence: candidate.confidence
            ))
        }
        
        // Sort text blocks by vertical position (top to bottom)
        textBlocks.sort { block1, block2 in
            // Vision uses normalized coordinates with origin at bottom-left
            if abs(block1.boundingBox.origin.y - block2.boundingBox.origin.y) > 0.02 {
                return block1.boundingBox.origin.y > block2.boundingBox.origin.y
            } else {
                // Same line, sort by X coordinate (left to right)
                return block1.boundingBox.origin.x < block2.boundingBox.origin.x
            }
        }
        
        // Combine sorted text blocks
        var combinedText = ""
        var lastY: CGFloat = -1
        
        for block in textBlocks {
            // Add line break if this is a new line
            if lastY >= 0 && abs(block.boundingBox.origin.y - lastY) > 0.02 {
                combinedText += "\n"
            }
            
            // Add space if same line but different block
            if !combinedText.isEmpty && !combinedText.hasSuffix("\n") && !combinedText.hasSuffix(" ") {
                combinedText += " "
            }
            
            combinedText += block.text
            lastY = block.boundingBox.origin.y
        }
        
        // Calculate average confidence
        let averageConfidence = textBlocks.reduce(0) { $0 + $1.confidence } / Float(textBlocks.count)
        
        // Create formatted result with metadata
        let header = """
        📷 OCR Text Extraction
        ═══════════════════════════════════════
        📸 Image: \(imageName)
        🔍 Recognition confidence: \(String(format: "%.1f", averageConfidence * 100))% average
        📝 Text blocks found: \(textBlocks.count)
        ⏰ Extracted: \(DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium))
        
        """
        
        return header + combinedText
    }
    
    private func showAlert(_ title: String, _ message: String) {
        alertTitle = title
        alertMessage = message
        showingAlert = true
    }
    
    // MARK: - Search Functions
    
    private func performSearch() {
        guard !searchText.isEmpty else {
            clearSearch()
            return
        }
        
        searchResults.removeAll()
        currentSearchIndex = 0
        
        let searchString = searchText.lowercased()
        let textString = text.lowercased()
        
        var searchRange = NSRange(location: 0, length: textString.count)
        
        while searchRange.location < textString.count {
            let foundRange = (textString as NSString).range(of: searchString, options: [], range: searchRange)
            
            if foundRange.location == NSNotFound {
                break
            }
            
            searchResults.append(foundRange)
            searchRange.location = foundRange.location + foundRange.length
            searchRange.length = textString.count - searchRange.location
        }
    }
    
    private func nextSearchResult() {
        guard !searchResults.isEmpty else { return }
        currentSearchIndex = (currentSearchIndex + 1) % searchResults.count
    }
    
    private func previousSearchResult() {
        guard !searchResults.isEmpty else { return }
        currentSearchIndex = currentSearchIndex > 0 ? currentSearchIndex - 1 : searchResults.count - 1
    }
    
    private func clearSearch() {
        searchText = ""
        searchResults.removeAll()
        currentSearchIndex = 0
    }
}

// Helper view for separators
struct Separator: View {
    var body: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: 1, height: 20)
            .padding(.horizontal, 4)
    }
}

// LLM Error types
enum LLMError: LocalizedError {
    case invalidURL
    case encodingError
    case invalidResponse
    case apiError(Int)
    case apiErrorWithMessage(Int, String)
    case parsingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .encodingError:
            return "Failed to encode request"
        case .invalidResponse:
            return "Invalid response from API"
        case .apiError(let code):
            return "API error with status code: \(code)\n\n" + getErrorHelp(for: code)
        case .apiErrorWithMessage(let code, let message):
            return "API error (\(code)): \(message)\n\n" + getErrorHelp(for: code)
        case .parsingError:
            return "Failed to parse API response"
        }
    }
    
    private func getErrorHelp(for statusCode: Int) -> String {
        switch statusCode {
        case 401:
            return """
            🔑 Authentication Error:
            • Check your API token is correct
            • Ensure token has proper permissions
            • For OpenAI: Use format 'sk-...'
            • For Claude: Use format 'sk-ant-...'
            """
        case 403:
            return """
            🚫 Permission Error:
            • API token doesn't have required permissions
            • Check your account has access to the model
            """
        case 400:
            return """
            📝 Bad Request Error:
            • Check your model name is correct
            • Verify request format for your API provider
            • Some APIs have different parameter requirements
            • Try a different model (e.g., gpt-3.5-turbo for OpenAI)
            """
        case 429:
            return """
            ⏱️ Rate Limit Error:
            • Too many requests, please wait
            • Consider upgrading your API plan
            """
        case 500, 502, 503:
            return """
            🔧 Server Error:
            • API service is temporarily unavailable
            • Please try again in a few moments
            """
        default:
            return "Please check your API configuration and try again."
        }
    }
}

// Configuration View
struct ConfigurationView: View {
    @Binding var apiBaseURL: String
    @Binding var apiToken: String
    @Binding var model: String
    let onSave: () -> Void
    let onCancel: () -> Void
    @State private var selectedProvider = "OpenAI"
    @State private var showingTestAlert = false
    @State private var testAlertTitle = ""
    @State private var testAlertMessage = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("🤖 LLM Configuration")
                .font(.title2)
                .fontWeight(.bold)
            
            // Provider Selection
            VStack(alignment: .leading, spacing: 10) {
                Text("Provider:")
                    .fontWeight(.medium)
                
                Picker("Provider", selection: $selectedProvider) {
                    Text("OpenAI").tag("OpenAI")
                    Text("Claude (Anthropic)").tag("Claude")
                    Text("Custom").tag("Custom")
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedProvider) { provider in
                    updateConfigForProvider(provider)
                }
            }
            
            VStack(alignment: .leading, spacing: 10) {
                Text("API Base URL:")
                    .fontWeight(.medium)
                TextField("API endpoint", text: $apiBaseURL)
                    .textFieldStyle(.roundedBorder)
                
                Text("API Token:")
                    .fontWeight(.medium)
                SecureField("Your API token", text: $apiToken)
                    .textFieldStyle(.roundedBorder)
                
                Text("Model:")
                    .fontWeight(.medium)
                TextField("Model name", text: $model)
                    .textFieldStyle(.roundedBorder)
            }
            
            // Validation feedback
            if let validationMessage = getValidationMessage() {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(validationMessage)
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(5)
            }
            
            // Configuration Examples
            VStack(alignment: .leading, spacing: 5) {
                Text("📝 Configuration Examples:")
                    .font(.caption)
                    .fontWeight(.medium)
                
                Text(getConfigExample())
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(5)
            }
            
            HStack {
                Button("Test Connection") {
                    testConnection()
                }
                .buttonStyle(.bordered)
                .disabled(getValidationMessage() != nil)
                
                Spacer()
                
                Button("Cancel") {
                    onCancel()
                }
                .buttonStyle(.bordered)
                
                Button("Save Configuration") {
                    onSave()
                }
                .buttonStyle(.borderedProminent)
                .disabled(getValidationMessage() != nil)
            }
        }
        .padding(30)
        .frame(width: 600, height: 500)
        .alert(testAlertTitle, isPresented: $showingTestAlert) {
            Button("OK") { }
        } message: {
            Text(testAlertMessage)
        }
        .onAppear {
            // Initialize provider selection based on current URL
            if apiBaseURL.contains("anthropic") {
                selectedProvider = "Claude"
            } else if apiBaseURL.contains("openai") {
                selectedProvider = "OpenAI"
            } else {
                selectedProvider = "Custom"
            }
        }
    }
    
    private func updateConfigForProvider(_ provider: String) {
        switch provider {
        case "OpenAI":
            apiBaseURL = "https://api.openai.com/v1"
            model = "gpt-4o"
        case "Claude":
            apiBaseURL = "https://api.anthropic.com/v1"
            model = "claude-3-sonnet-20240229"
        case "Custom":
            // Keep current values for custom provider
            break
        default:
            break
        }
    }
    
    private func isValidURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }
        return url.scheme == "http" || url.scheme == "https"
    }
    
    private func getValidationMessage() -> String? {
        if apiBaseURL.isEmpty {
            return "API Base URL is required"
        }
        if !isValidURL(apiBaseURL) {
            return "Please enter a valid HTTP/HTTPS URL"
        }
        if apiToken.isEmpty {
            return "API Token is required"
        }
        if model.isEmpty {
            return "Model name is required"
        }
        return nil
    }
    
    private func getConfigExample() -> String {
        switch selectedProvider {
        case "OpenAI":
            return """
            URL: https://api.openai.com/v1 (or your custom endpoint)
            Token: Your API key (any format)
            Model: gpt-4o, gpt-4, gpt-3.5-turbo
            """
        case "Claude":
            return """
            URL: https://api.anthropic.com/v1
            Token: sk-ant-... (starts with sk-ant-)
            Model: claude-3-sonnet-20240229, claude-3-opus-20240229
            """
        case "Custom":
            return """
            URL: Your custom API endpoint
            Token: Your API key format
            Model: Your model identifier
            """
        default:
            return ""
        }
    }
    
    private func testConnection() {
        print("🧪 Testing connection to \(apiBaseURL)")
        
        Task {
            do {
                // Test with a simple prompt using current form values
                let response = try await testLLMConnection(
                    baseURL: apiBaseURL,
                    token: apiToken,
                    model: model
                )
                
                await MainActor.run {
                    testAlertTitle = "✅ Connection Test"
                    testAlertMessage = "Success! Response: \(response.prefix(100))..."
                    showingTestAlert = true
                }
                
            } catch {
                await MainActor.run {
                    testAlertTitle = "❌ Connection Test Failed"
                    testAlertMessage = error.localizedDescription
                    showingTestAlert = true
                }
            }
        }
    }
    
    private func testLLMConnection(baseURL: String, token: String, model: String) async throws -> String {
        // Determine API endpoint and format based on provider
        let isAnthropic = baseURL.contains("anthropic")
        let endpoint = isAnthropic ? "/messages" : "/chat/completions"
        
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw LLMError.invalidURL
        }
        
        let testPrompt = "Say 'Hello, this is a test connection.' and nothing else."
        
        // Create request body based on provider
        let requestBody: [String: Any]
        
        if isAnthropic {
            // Claude/Anthropic format
            requestBody = [
                "model": model,
                "max_tokens": 100,
                "messages": [
                    [
                        "role": "user",
                        "content": testPrompt
                    ]
                ]
            ]
        } else {
            // OpenAI format (default)
            requestBody = [
                "model": model,
                "messages": [
                    [
                        "role": "user",
                        "content": testPrompt
                    ]
                ],
                "max_tokens": 100,
                "temperature": 0.3
            ]
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        // Add provider-specific headers
        if isAnthropic {
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        }
        
        let jsonData = try JSONSerialization.data(withJSONObject: requestBody)
        request.httpBody = jsonData
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLMError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            if let errorData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                if let error = errorData["error"] as? [String: Any],
                   let message = error["message"] as? String {
                    throw LLMError.apiErrorWithMessage(httpResponse.statusCode, message)
                }
            }
            throw LLMError.apiError(httpResponse.statusCode)
        }
        
        // Parse response based on provider
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw LLMError.parsingError
        }
        
        let content: String
        
        if isAnthropic {
            // Claude response format
            guard let contentArray = json["content"] as? [[String: Any]],
                  let firstContent = contentArray.first,
                  let text = firstContent["text"] as? String else {
                throw LLMError.parsingError
            }
            content = text
        } else {
            // OpenAI response format
            guard let choices = json["choices"] as? [[String: Any]],
                  let firstChoice = choices.first,
                  let message = firstChoice["message"] as? [String: Any],
                  let messageContent = message["content"] as? String else {
                throw LLMError.parsingError
            }
            content = messageContent
        }
        
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// OCR Error types
enum OCRError: LocalizedError {
    case invalidImage
    case imageConversionFailed
    case noTextFound
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image file"
        case .imageConversionFailed:
            return "Failed to convert image"
        case .noTextFound:
            return "No text found in image"
        }
    }
}

// Document wrapper for file export
struct TextDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    
    var content: String
    
    init(content: String = "") {
        self.content = content
    }
    
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let string = String(data: data, encoding: .utf8)
        else {
            throw CocoaError(.fileReadCorruptFile)
        }
        content = string
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = content.data(using: .utf8)!
        return .init(regularFileWithContents: data)
    }
}

// Translation View
struct TranslateView: View {
    @Binding var text: String
    let onTranslate: (String, String) -> Void
    let onCancel: () -> Void
    
    @State private var fromLanguage = "Auto-detect"
    @State private var toLanguage = "English"
    
    let languages = [
        "Auto-detect", "English", "Spanish", "French", "German", "Italian", "Portuguese", 
        "Russian", "Chinese (Simplified)", "Chinese (Traditional)", "Japanese", "Korean", 
        "Arabic", "Hindi", "Dutch", "Swedish", "Norwegian", "Danish", "Finnish", 
        "Polish", "Czech", "Hungarian", "Romanian", "Bulgarian", "Croatian", "Serbian",
        "Ukrainian", "Greek", "Turkish", "Hebrew", "Thai", "Vietnamese", "Indonesian",
        "Malay", "Tagalog", "Swahili", "Afrikaans"
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("🌍 Translate Text")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("From Language:")
                    .font(.headline)
                
                Picker("From Language", selection: $fromLanguage) {
                    ForEach(languages, id: \.self) { language in
                        Text(language).tag(language)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("To Language:")
                    .font(.headline)
                
                Picker("To Language", selection: $toLanguage) {
                    ForEach(languages.filter { $0 != "Auto-detect" }, id: \.self) { language in
                        Text(language).tag(language)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Preview of text to translate
            VStack(alignment: .leading, spacing: 8) {
                Text("Text to translate:")
                    .font(.headline)
                
                ScrollView {
                    Text(text)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }
                .frame(maxHeight: 100)
            }
            
            HStack(spacing: 12) {
                Button("Cancel") {
                    onCancel()
                }
                .keyboardShortcut(.escape)
                
                Button("Translate") {
                    onTranslate(fromLanguage, toLanguage)
                }
                .keyboardShortcut(.return)
                .buttonStyle(.borderedProminent)
                .disabled(toLanguage.isEmpty)
            }
        }
        .padding(24)
        .frame(width: 400)
    }
}