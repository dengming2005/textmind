#!/usr/bin/env python3

from PIL import Image, ImageDraw, ImageFont
import os

def create_chinese_test_image():
    # Create a white background image
    width, height = 800, 600
    image = Image.new('RGB', (width, height), 'white')
    draw = ImageDraw.Draw(image)
    
    # Try to use system fonts that support Chinese
    font_paths = [
        '/System/Library/Fonts/PingFang.ttc',  # macOS default Chinese font
        '/System/Library/Fonts/STHeiti Light.ttc',
        '/System/Library/Fonts/Hiragino Sans GB.ttc',
        '/Library/Fonts/Arial Unicode MS.ttf'
    ]
    
    font_large = None
    font_medium = None
    font_small = None
    
    for font_path in font_paths:
        if os.path.exists(font_path):
            try:
                font_large = ImageFont.truetype(font_path, 36)
                font_medium = ImageFont.truetype(font_path, 24)
                font_small = ImageFont.truetype(font_path, 18)
                print(f"Using font: {font_path}")
                break
            except:
                continue
    
    # Fallback to default font
    if not font_large:
        font_large = ImageFont.load_default()
        font_medium = ImageFont.load_default()
        font_small = ImageFont.load_default()
        print("Using default font (Chinese characters may not display properly)")
    
    # Add Chinese text samples
    y_pos = 50
    
    # Title in Chinese
    draw.text((50, y_pos), "中文文字识别测试", fill='black', font=font_large)
    y_pos += 60
    
    # Mixed Chinese and English
    draw.text((50, y_pos), "这是一个测试文档 (This is a test document)", fill='black', font=font_medium)
    y_pos += 40
    
    # Traditional Chinese
    draw.text((50, y_pos), "繁體中文測試：視覺框架應該能夠識別這些文字", fill='black', font=font_medium)
    y_pos += 40
    
    # Simplified Chinese
    draw.text((50, y_pos), "简体中文测试：苹果的视觉框架支持多种语言", fill='black', font=font_medium)
    y_pos += 50
    
    # Common Chinese phrases
    draw.text((50, y_pos), "• 你好世界 (Hello World)", fill='black', font=font_small)
    y_pos += 30
    draw.text((50, y_pos), "• 人工智能 (Artificial Intelligence)", fill='black', font=font_small)
    y_pos += 30
    draw.text((50, y_pos), "• 机器学习 (Machine Learning)", fill='black', font=font_small)
    y_pos += 40
    
    # Numbers and mixed content
    draw.text((50, y_pos), "数字测试: 一二三四五 12345", fill='black', font=font_medium)
    y_pos += 30
    draw.text((50, y_pos), "日期: 2024年1月1日", fill='black', font=font_medium)
    y_pos += 40
    
    # Add some English for comparison
    draw.text((50, y_pos), "English text for comparison: OCR Test", fill='blue', font=font_medium)
    
    # Save the image
    image.save('chinese_ocr_test.png')
    print("✅ Chinese test image created: chinese_ocr_test.png")

if __name__ == "__main__":
    create_chinese_test_image()