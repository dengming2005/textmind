#!/usr/bin/env python3
"""
Simple icon customizer for the Text Editor app
You can modify the colors and design here
"""

import os
import subprocess
from PIL import Image, ImageDraw

def create_custom_icon(bg_color=(70, 130, 180), text_color=(50, 50, 50), doc_color=(255, 255, 255)):
    """
    Create a custom icon with specified colors
    
    Args:
        bg_color: Background circle color (R, G, B)
        text_color: Text lines color (R, G, B) 
        doc_color: Document background color (R, G, B)
    """
    size = 1024
    img = Image.new('RGBA', (size, size), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)
    
    # Background circle
    margin = size // 10
    outline_color = tuple(max(0, c - 30) for c in bg_color)
    draw.ellipse([margin, margin, size-margin, size-margin], 
                fill=bg_color + (255,), outline=outline_color + (255,), width=8)
    
    # Document shape
    doc_margin = size // 4
    doc_width = size - 2 * doc_margin
    doc_height = int(doc_width * 1.3)
    doc_y = (size - doc_height) // 2
    
    # Document background
    doc_outline = tuple(max(0, c - 55) for c in doc_color)
    draw.rectangle([doc_margin, doc_y, doc_margin + doc_width, doc_y + doc_height],
                  fill=doc_color + (255,), outline=doc_outline + (255,), width=4)
    
    # Text lines
    line_margin = doc_margin + doc_width // 8
    line_width = doc_width - doc_width // 4
    line_height = doc_height // 20
    
    for i in range(8):
        y = doc_y + doc_height // 4 + i * (line_height + 8)
        if i == 0:  # Title line - thicker
            draw.rectangle([line_margin, y, line_margin + line_width, y + line_height + 4],
                          fill=text_color + (255,))
        else:  # Regular lines
            line_w = line_width if i % 3 != 0 else line_width * 0.7
            lighter_text = tuple(min(255, c + 50) for c in text_color)
            draw.rectangle([line_margin, y, line_margin + line_w, y + line_height],
                          fill=lighter_text + (255,))
    
    return img

def build_icon(img):
    """Convert PIL image to macOS .icns format"""
    # Create iconset directory
    iconset_dir = 'AppIcon.iconset'
    os.makedirs(iconset_dir, exist_ok=True)
    
    # Generate all required sizes
    icon_files = [
        ('icon_16x16.png', 16),
        ('icon_16x16@2x.png', 32),
        ('icon_32x32.png', 32),
        ('icon_32x32@2x.png', 64),
        ('icon_128x128.png', 128),
        ('icon_128x128@2x.png', 256),
        ('icon_256x256.png', 256),
        ('icon_256x256@2x.png', 512),
        ('icon_512x512.png', 512),
        ('icon_512x512@2x.png', 1024),
    ]
    
    for filename, size in icon_files:
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(os.path.join(iconset_dir, filename))
    
    # Convert to .icns
    try:
        subprocess.run(['iconutil', '-c', 'icns', iconset_dir, '-o', 'AppIcon.icns'], check=True)
        return True
    except (subprocess.CalledProcessError, FileNotFoundError):
        return False

if __name__ == "__main__":
    print("🎨 Creating custom icon...")
    
    # You can customize these colors:
    THEMES = {
        'blue': {'bg_color': (70, 130, 180), 'text_color': (50, 50, 50), 'doc_color': (255, 255, 255)},
        'green': {'bg_color': (60, 150, 90), 'text_color': (40, 40, 40), 'doc_color': (255, 255, 255)},
        'purple': {'bg_color': (120, 80, 160), 'text_color': (50, 50, 50), 'doc_color': (255, 255, 255)},
        'orange': {'bg_color': (220, 140, 60), 'text_color': (60, 40, 20), 'doc_color': (255, 255, 255)},
        'dark': {'bg_color': (60, 60, 60), 'text_color': (200, 200, 200), 'doc_color': (40, 40, 40)},
    }
    
    print("Available themes:")
    for theme_name in THEMES.keys():
        print(f"  - {theme_name}")
    
    theme = input("Choose a theme (or press Enter for blue): ").strip().lower()
    if not theme or theme not in THEMES:
        theme = 'blue'
    
    try:
        img = create_custom_icon(**THEMES[theme])
        if build_icon(img):
            print(f"✅ Custom {theme} icon created!")
            print("🔨 Rebuilding app with new icon...")
            subprocess.run(['./build.sh'], check=True)
        else:
            print("❌ Failed to create .icns file")
    except ImportError:
        print("❌ PIL (Pillow) required: pip install Pillow")
    except Exception as e:
        print(f"❌ Error: {e}")