#!/usr/bin/env python3
import os
from PIL import Image, ImageDraw, ImageFont
import subprocess

def create_textmind_icon():
    # Create a 1024x1024 image for high resolution
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Define colors based on the provided design
    blue_gradient_start = (74, 144, 226)  # Light blue
    blue_gradient_end = (59, 130, 246)    # Darker blue
    white_color = (255, 255, 255)         # White
    dark_gray = (55, 65, 81)              # Dark gray for text/icons
    brain_blue = (59, 130, 246)           # Blue for brain outline
    
    center = size // 2
    
    # Create rounded square background with gradient
    corner_radius = int(size * 0.22)  # 22% corner radius for iOS-style rounded square
    margin = int(size * 0.05)  # 5% margin
    
    # Draw gradient background using multiple rectangles
    for i in range(50):
        ratio = i / 49.0
        color = (
            int(blue_gradient_start[0] * (1 - ratio) + blue_gradient_end[0] * ratio),
            int(blue_gradient_start[1] * (1 - ratio) + blue_gradient_end[1] * ratio),
            int(blue_gradient_start[2] * (1 - ratio) + blue_gradient_end[2] * ratio)
        )
        
        # Calculate current rectangle size
        current_margin = margin + i * 2
        current_radius = max(corner_radius - i, 10)
        
        # Draw rounded rectangle (approximated with rectangle and circles)
        rect_size = size - 2 * current_margin
        rect_x = current_margin
        rect_y = current_margin
        
        # Main rectangle
        draw.rectangle([
            rect_x + current_radius, rect_y,
            rect_x + rect_size - current_radius, rect_y + rect_size
        ], fill=color)
        
        draw.rectangle([
            rect_x, rect_y + current_radius,
            rect_x + rect_size, rect_y + rect_size - current_radius
        ], fill=color)
        
        # Corner circles
        draw.ellipse([rect_x, rect_y, rect_x + current_radius * 2, rect_y + current_radius * 2], fill=color)
        draw.ellipse([rect_x + rect_size - current_radius * 2, rect_y, rect_x + rect_size, rect_y + current_radius * 2], fill=color)
        draw.ellipse([rect_x, rect_y + rect_size - current_radius * 2, rect_x + current_radius * 2, rect_y + rect_size], fill=color)
        draw.ellipse([rect_x + rect_size - current_radius * 2, rect_y + rect_size - current_radius * 2, rect_x + rect_size, rect_y + rect_size], fill=color)
    
    # Draw the white document/text area
    doc_size = int(size * 0.35)
    doc_x = center - doc_size // 2 - int(size * 0.08)  # Offset left for brain space
    doc_y = center - doc_size // 2
    doc_corner_radius = int(doc_size * 0.15)
    
    # White document background with rounded corners
    draw.rectangle([
        doc_x + doc_corner_radius, doc_y,
        doc_x + doc_size - doc_corner_radius, doc_y + doc_size
    ], fill=white_color)
    
    draw.rectangle([
        doc_x, doc_y + doc_corner_radius,
        doc_x + doc_size, doc_y + doc_size - doc_corner_radius
    ], fill=white_color)
    
    # Corner circles for document
    draw.ellipse([doc_x, doc_y, doc_x + doc_corner_radius * 2, doc_y + doc_corner_radius * 2], fill=white_color)
    draw.ellipse([doc_x + doc_size - doc_corner_radius * 2, doc_y, doc_x + doc_size, doc_y + doc_corner_radius * 2], fill=white_color)
    draw.ellipse([doc_x, doc_y + doc_size - doc_corner_radius * 2, doc_x + doc_corner_radius * 2, doc_y + doc_size], fill=white_color)
    draw.ellipse([doc_x + doc_size - doc_corner_radius * 2, doc_y + doc_size - doc_corner_radius * 2, doc_x + doc_size, doc_y + doc_size], fill=white_color)
    
    # Draw the "T" in the document
    t_size = int(doc_size * 0.4)
    t_x = doc_x + (doc_size - t_size) // 2
    t_y = doc_y + int(doc_size * 0.15)
    t_thickness = int(t_size * 0.15)
    
    # Horizontal bar of T
    draw.rectangle([
        t_x, t_y,
        t_x + t_size, t_y + t_thickness
    ], fill=dark_gray)
    
    # Vertical bar of T
    t_vertical_x = t_x + (t_size - t_thickness) // 2
    draw.rectangle([
        t_vertical_x, t_y,
        t_vertical_x + t_thickness, t_y + int(t_size * 0.8)
    ], fill=dark_gray)
    
    # Draw text lines below the T
    line_width = int(doc_size * 0.6)
    line_height = int(doc_size * 0.04)
    line_x = doc_x + (doc_size - line_width) // 2
    
    # First line
    line1_y = t_y + int(t_size * 0.9)
    draw.rectangle([line_x, line1_y, line_x + line_width, line1_y + line_height], fill=dark_gray)
    
    # Second line (shorter)
    line2_y = line1_y + int(line_height * 2)
    line2_width = int(line_width * 0.7)
    draw.rectangle([line_x, line2_y, line_x + line2_width, line2_y + line_height], fill=dark_gray)
    
    # Draw the brain with neural connections
    brain_size = int(size * 0.25)
    brain_x = center + int(size * 0.05)  # Offset right
    brain_y = center - brain_size // 2 + int(size * 0.02)  # Slightly up
    
    # Brain outline (cloud-like shape)
    brain_thickness = 8
    
    # Main brain shape using overlapping circles
    brain_circles = [
        (brain_x + brain_size * 0.2, brain_y + brain_size * 0.3, brain_size * 0.25),
        (brain_x + brain_size * 0.5, brain_y + brain_size * 0.2, brain_size * 0.3),
        (brain_x + brain_size * 0.8, brain_y + brain_size * 0.35, brain_size * 0.25),
        (brain_x + brain_size * 0.15, brain_y + brain_size * 0.6, brain_size * 0.28),
        (brain_x + brain_size * 0.5, brain_y + brain_size * 0.65, brain_size * 0.3),
        (brain_x + brain_size * 0.85, brain_y + brain_size * 0.6, brain_size * 0.25),
    ]
    
    # Draw brain outline
    for circle in brain_circles:
        x, y, radius = circle
        draw.ellipse([
            x - radius, y - radius,
            x + radius, y + radius
        ], outline=white_color, width=brain_thickness, fill=None)
    
    # Draw neural network nodes and connections
    nodes = [
        (brain_x + brain_size * 0.3, brain_y + brain_size * 0.4),
        (brain_x + brain_size * 0.5, brain_y + brain_size * 0.35),
        (brain_x + brain_size * 0.7, brain_y + brain_size * 0.45),
        (brain_x + brain_size * 0.4, brain_y + brain_size * 0.6),
        (brain_x + brain_size * 0.6, brain_y + brain_size * 0.65)
    ]
    
    # Draw connections between nodes
    connections = [
        (0, 1), (1, 2), (0, 3), (1, 4), (2, 4), (3, 4)
    ]
    
    for start_idx, end_idx in connections:
        start = nodes[start_idx]
        end = nodes[end_idx]
        draw.line([start, end], fill=dark_gray, width=4)
    
    # Draw nodes
    node_radius = 8
    for node in nodes:
        draw.ellipse([
            node[0] - node_radius, node[1] - node_radius,
            node[0] + node_radius, node[1] + node_radius
        ], fill=dark_gray)
    
    return img

def create_icon():
    """Main function to create the TextMind icon"""
    # Create the TextMind icon
    img = create_textmind_icon()
    
    # Save the base icon
    img.save('textmind_icon_1024.png')
    print("✅ Created textmind_icon_1024.png")
    
    # Create iconset directory
    iconset_dir = 'AppIcon.iconset'
    os.makedirs(iconset_dir, exist_ok=True)
    
    # Generate all required sizes for macOS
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
    
    for filename, icon_size in icon_files:
        resized = img.resize((icon_size, icon_size), Image.Resampling.LANCZOS)
        resized.save(os.path.join(iconset_dir, filename))
        print(f"✅ Created {filename}")
    
    # Convert to .icns using iconutil
    try:
        subprocess.run(['iconutil', '-c', 'icns', iconset_dir, '-o', 'AppIcon.icns'], check=True)
        print("✅ TextMind icon created successfully: AppIcon.icns")
        return True
    except subprocess.CalledProcessError:
        print("❌ Failed to create .icns file. Make sure iconutil is available.")
        print("💡 You can also convert manually using:")
        print("   sips -s format icns textmind_icon_1024.png --out AppIcon.icns")
        return False
    except FileNotFoundError:
        print("❌ iconutil not found. This tool is required on macOS.")
        print("💡 You can also convert manually using:")
        print("   sips -s format icns textmind_icon_1024.png --out AppIcon.icns")
        return False

if __name__ == "__main__":
    try:
        print("🧠 Creating TextMind icon...")
        create_icon()
        print("🎉 TextMind icon creation complete!")
        print("🎨 The icon features:")
        print("   - Blue gradient rounded square background")
        print("   - White document with 'T' symbol")
        print("   - Brain with neural network connections")
        print("   - Professional iOS-style design")
    except ImportError:
        print("❌ PIL (Pillow) is required. Install with: pip install Pillow")
        print("💡 Run: pip3 install Pillow")