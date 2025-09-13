#!/usr/bin/env python3

from PIL import Image, ImageDraw, ImageFont
import os

def create_test_image():
    # Create a white background image
    width, height = 800, 400
    image = Image.new('RGB', (width, height), 'white')
    draw = ImageDraw.Draw(image)
    
    # Try to use a system font, fallback to default
    try:
        font_large = ImageFont.truetype('/System/Library/Fonts/Arial.ttf', 36)
        font_medium = ImageFont.truetype('/System/Library/Fonts/Arial.ttf', 24)
        font_small = ImageFont.truetype('/System/Library/Fonts/Arial.ttf', 18)
    except:
        font_large = ImageFont.load_default()
        font_medium = ImageFont.load_default()
        font_small = ImageFont.load_default()
    
    # Add various text samples
    y_pos = 50
    
    # Title
    draw.text((50, y_pos), "OCR Test Document", fill='black', font=font_large)
    y_pos += 60
    
    # Sample paragraph
    draw.text((50, y_pos), "This is a sample text document for testing OCR functionality.", fill='black', font=font_medium)
    y_pos += 40
    
    draw.text((50, y_pos), "The Vision framework should be able to extract this text", fill='black', font=font_medium)
    y_pos += 40
    
    draw.text((50, y_pos), "with high accuracy and proper formatting.", fill='black', font=font_medium)
    y_pos += 50
    
    # Different formatting
    draw.text((50, y_pos), "• Bullet point one", fill='black', font=font_small)
    y_pos += 30
    draw.text((50, y_pos), "• Bullet point two", fill='black', font=font_small)
    y_pos += 30
    draw.text((50, y_pos), "• Bullet point three", fill='black', font=font_small)
    y_pos += 40
    
    # Numbers and special characters
    draw.text((50, y_pos), "Numbers: 123456789", fill='black', font=font_medium)
    y_pos += 30
    draw.text((50, y_pos), "Special chars: @#$%^&*()", fill='black', font=font_medium)
    
    # Save the image
    image.save('test_ocr_image.png')
    print("✅ Test image created: test_ocr_image.png")

if __name__ == "__main__":
    create_test_image()