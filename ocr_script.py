#!/usr/bin/env python3
"""
Simple OCR script for Simple Text Editor
Uses available OCR libraries or provides fallback
"""

import sys
import os

def try_tesseract_ocr(image_path):
    """Try using pytesseract for OCR"""
    try:
        from PIL import Image
        import pytesseract
        
        # Open and process image
        image = Image.open(image_path)
        
        # Extract text
        text = pytesseract.image_to_string(image, lang='eng')
        
        if text.strip():
            return text.strip()
        else:
            return None
            
    except ImportError:
        return None
    except Exception as e:
        return None

def try_easyocr(image_path):
    """Try using easyocr for OCR"""
    try:
        import easyocr
        
        # Initialize reader
        reader = easyocr.Reader(['en'])
        
        # Extract text
        results = reader.readtext(image_path)
        
        # Combine all text
        text_parts = []
        for (bbox, text, confidence) in results:
            if confidence > 0.5:  # Only include confident results
                text_parts.append(text)
        
        if text_parts:
            return '\n'.join(text_parts)
        else:
            return None
            
    except ImportError:
        return None
    except Exception as e:
        return None

def main():
    if len(sys.argv) != 2:
        print("Usage: python3 ocr_script.py <image_path>")
        sys.exit(1)
    
    image_path = sys.argv[1]
    
    if not os.path.exists(image_path):
        print(f"Error: Image file not found: {image_path}")
        sys.exit(1)
    
    # Try different OCR methods
    result = None
    
    # Method 1: Try tesseract
    result = try_tesseract_ocr(image_path)
    if result:
        print(result)
        sys.exit(0)
    
    # Method 2: Try easyocr
    result = try_easyocr(image_path)
    if result:
        print(result)
        sys.exit(0)
    
    # No OCR libraries available
    print("OCR_LIBRARIES_NOT_AVAILABLE")
    sys.exit(1)

if __name__ == "__main__":
    main()