import Foundation

// Simple test to verify file reading works
let testFilePath = "./test_file.txt"

if FileManager.default.fileExists(atPath: testFilePath) {
    do {
        let content = try String(contentsOfFile: testFilePath, encoding: .utf8)
        print("✅ File reading test successful!")
        print("📄 Content preview: \(content.prefix(50))...")
    } catch {
        print("❌ File reading test failed: \(error)")
    }
} else {
    print("❌ Test file does not exist at: \(testFilePath)")
}