class SimpleTextEditor {
    constructor() {
        this.textEditor = document.getElementById('textEditor');
        this.saveBtn = document.getElementById('saveBtn');
        this.fontSizeValue = document.getElementById('fontSizeValue');
        
        this.currentFontSize = 16;
        this.minFontSize = 8;
        this.maxFontSize = 72;
        
        this.initializeEventListeners();
    }
    
    initializeEventListeners() {
        // Save button functionality
        this.saveBtn.addEventListener('click', () => this.saveAsTextFile());
        
        // Trackpad zoom functionality for font size adjustment
        this.textEditor.addEventListener('wheel', (e) => this.handleFontSizeAdjustment(e));
        
        // Keyboard shortcuts
        document.addEventListener('keydown', (e) => this.handleKeyboardShortcuts(e));
    }
    
    handleFontSizeAdjustment(e) {
        // Check if Cmd key is pressed (for macOS trackpad zoom gesture)
        if (e.metaKey || e.ctrlKey) {
            e.preventDefault();
            
            const delta = e.deltaY;
            const step = 1;
            
            if (delta < 0) {
                // Zoom in (increase font size)
                this.increaseFontSize(step);
            } else {
                // Zoom out (decrease font size)
                this.decreaseFontSize(step);
            }
        }
    }
    
    increaseFontSize(step = 1) {
        if (this.currentFontSize < this.maxFontSize) {
            this.currentFontSize += step;
            this.updateFontSize();
        }
    }
    
    decreaseFontSize(step = 1) {
        if (this.currentFontSize > this.minFontSize) {
            this.currentFontSize -= step;
            this.updateFontSize();
        }
    }
    
    updateFontSize() {
        this.textEditor.style.fontSize = `${this.currentFontSize}px`;
        this.fontSizeValue.textContent = this.currentFontSize;
    }
    
    handleKeyboardShortcuts(e) {
        // Cmd+S to save (macOS)
        if ((e.metaKey || e.ctrlKey) && e.key === 's') {
            e.preventDefault();
            this.saveAsTextFile();
        }
        
        // Cmd+Plus to increase font size
        if ((e.metaKey || e.ctrlKey) && (e.key === '=' || e.key === '+')) {
            e.preventDefault();
            this.increaseFontSize();
        }
        
        // Cmd+Minus to decrease font size
        if ((e.metaKey || e.ctrlKey) && e.key === '-') {
            e.preventDefault();
            this.decreaseFontSize();
        }
    }
    
    saveAsTextFile() {
        const text = this.textEditor.value;
        const filename = this.generateFilename();
        
        // Create blob with text content
        const blob = new Blob([text], { type: 'text/plain' });
        
        // Create download link
        const link = document.createElement('a');
        link.href = URL.createObjectURL(blob);
        link.download = filename;
        
        // Trigger download
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        
        // Clean up
        URL.revokeObjectURL(link.href);
    }
    
    generateFilename() {
        const now = new Date();
        const timestamp = now.toISOString().slice(0, 19).replace(/[:.]/g, '-');
        return `text-${timestamp}.txt`;
    }
}

// Initialize the text editor when the page loads
document.addEventListener('DOMContentLoaded', () => {
    new SimpleTextEditor();
});