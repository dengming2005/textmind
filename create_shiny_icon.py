#!/usr/bin/env python3

from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math
import os

def create_shiny_icon():
    # Create multiple sizes for the icon set
    sizes = [16, 32, 64, 128, 256, 512, 1024]
    
    for size in sizes:
        # Create image with alpha channel
        img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        
        # Calculate proportional measurements
        margin = size * 0.1
        radius = size * 0.4
        center = size // 2
        
        # Create vibrant gradient background circle
        create_gradient_circle(draw, center, center, radius, size)
        
        # Add glossy highlight effect
        add_glossy_highlight(draw, center, center, radius, size)
        
        # Add text/document symbol
        add_document_symbol(draw, center, size)
        
        # Add sparkle effects
        add_sparkles(draw, center, radius, size)
        
        # Apply subtle glow effect
        img = add_glow_effect(img, size)
        
        # Save the icon
        filename = f"AppIcon_{size}x{size}.png"
        img.save(filename, "PNG")
        print(f"✨ Created shiny icon: {filename}")
    
    print("🎨 All icon sizes created!")
    return sizes

def create_gradient_circle(draw, cx, cy, radius, size):
    """Create a vibrant gradient circle background"""
    # Create multiple concentric circles for gradient effect
    steps = 50
    
    for i in range(steps):
        # Calculate current radius and color
        current_radius = radius * (1 - i / steps)
        
        # Vibrant blue to purple gradient
        r = int(50 + (255 - 50) * (i / steps))  # 50 -> 255
        g = int(100 + (50 - 100) * (i / steps))  # 100 -> 50
        b = int(255 - (100 * i / steps))  # 255 -> 155
        a = 255
        
        color = (r, g, b, a)
        
        # Draw circle (ensure positive coordinates)
        if current_radius > 0:
            draw.ellipse([
                cx - current_radius, cy - current_radius,
                cx + current_radius, cy + current_radius
            ], fill=color)

def add_glossy_highlight(draw, cx, cy, radius, size):
    """Add glossy highlight effect"""
    # Top highlight
    highlight_radius = radius * 0.6
    highlight_center_y = cy - radius * 0.3
    
    # Create white highlight with gradient
    steps = 20
    for i in range(steps):
        current_radius = highlight_radius * (1 - i / steps)
        alpha = int(150 * (1 - i / steps))
        
        color = (255, 255, 255, alpha)
        
        if current_radius > 0:
            draw.ellipse([
                cx - current_radius, highlight_center_y - current_radius * 0.5,
                cx + current_radius, highlight_center_y + current_radius * 0.5
            ], fill=color)

def add_document_symbol(draw, center, size):
    """Add a stylized document/text symbol"""
    # Document rectangle
    doc_width = size * 0.3
    doc_height = size * 0.4
    doc_x = center - doc_width // 2
    doc_y = center - doc_height // 2
    
    # Main document body with gradient
    for i in range(10):
        alpha = 255 - i * 10
        offset = i
        color = (255, 255, 255, alpha)
        
        if doc_width - 2*offset > 0 and doc_height - 2*offset > 0:
            draw.rectangle([
                doc_x + offset, doc_y + offset,
                doc_x + doc_width - offset, doc_y + doc_height - offset
            ], fill=color)
    
    # Add text lines
    line_width = doc_width * 0.6
    line_height = size * 0.02
    line_x = doc_x + doc_width * 0.2
    
    for i in range(4):
        line_y = doc_y + doc_height * 0.3 + i * (line_height + size * 0.03)
        
        # Gradient text lines
        for j in range(5):
            alpha = 200 - j * 20
            color = (100, 200, 255, alpha)
            
            if line_width - 2*j > 0 and line_height - 2*j > 0:
                draw.rectangle([
                    line_x + j, line_y + j,
                    line_x + line_width - j, line_y + line_height - j
                ], fill=color)

def add_sparkles(draw, center, radius, size):
    """Add sparkle effects around the icon"""
    import random
    
    # Set seed for consistent sparkles
    random.seed(42)
    
    sparkle_positions = [
        (center + radius * 0.8, center - radius * 0.6),
        (center - radius * 0.7, center - radius * 0.8),
        (center + radius * 0.9, center + radius * 0.4),
        (center - radius * 0.6, center + radius * 0.7),
        (center + radius * 0.3, center - radius * 0.9),
    ]
    
    for x, y in sparkle_positions:
        # Create 4-pointed star sparkle
        sparkle_size = size * 0.08
        
        # Horizontal line
        draw.line([
            x - sparkle_size, y,
            x + sparkle_size, y
        ], fill=(255, 255, 255, 200), width=max(1, size // 200))
        
        # Vertical line
        draw.line([
            x, y - sparkle_size,
            x, y + sparkle_size
        ], fill=(255, 255, 255, 200), width=max(1, size // 200))
        
        # Diagonal lines for extra shine
        draw.line([
            x - sparkle_size * 0.7, y - sparkle_size * 0.7,
            x + sparkle_size * 0.7, y + sparkle_size * 0.7
        ], fill=(255, 255, 255, 150), width=max(1, size // 300))
        
        draw.line([
            x - sparkle_size * 0.7, y + sparkle_size * 0.7,
            x + sparkle_size * 0.7, y - sparkle_size * 0.7
        ], fill=(255, 255, 255, 150), width=max(1, size // 300))

def add_glow_effect(img, size):
    """Add outer glow effect"""
    # Create glow layer
    glow = Image.new('RGBA', (size + 20, size + 20), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    
    center = (size + 20) // 2
    
    # Create multiple glow rings
    for i in range(10):
        radius = size * 0.5 + i * 2
        alpha = max(0, 50 - i * 5)
        color = (100, 150, 255, alpha)
        
        glow_draw.ellipse([
            center - radius, center - radius,
            center + radius, center + radius
        ], fill=color)
    
    # Apply blur to glow
    glow = glow.filter(ImageFilter.GaussianBlur(radius=3))
    
    # Composite original image on top of glow
    result = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    glow_cropped = glow.crop((10, 10, size + 10, size + 10))
    result = Image.alpha_composite(glow_cropped, img)
    
    return result

def create_icns_file(sizes):
    """Create .icns file from PNG images"""
    try:
        # Try to use iconutil (macOS built-in tool)
        os.makedirs("AppIcon.iconset", exist_ok=True)
        
        # Copy files with proper naming for iconset
        size_mappings = {
            16: ["icon_16x16.png"],
            32: ["icon_16x16@2x.png", "icon_32x32.png"],
            64: ["icon_32x32@2x.png"],
            128: ["icon_128x128.png"],
            256: ["icon_128x128@2x.png", "icon_256x256.png"],
            512: ["icon_256x256@2x.png", "icon_512x512.png"],
            1024: ["icon_512x512@2x.png"]
        }
        
        for size in sizes:
            if size in size_mappings:
                source_file = f"AppIcon_{size}x{size}.png"
                if os.path.exists(source_file):
                    for target_name in size_mappings[size]:
                        target_path = os.path.join("AppIcon.iconset", target_name)
                        os.system(f"cp '{source_file}' '{target_path}'")
        
        # Create .icns file
        result = os.system("iconutil -c icns AppIcon.iconset")
        
        if result == 0:
            print("🎯 Created AppIcon.icns successfully!")
            # Clean up
            os.system("rm -rf AppIcon.iconset")
            os.system("rm AppIcon_*.png")
            return True
        else:
            print("⚠️  iconutil failed, keeping PNG files")
            return False
            
    except Exception as e:
        print(f"⚠️  Could not create .icns file: {e}")
        return False

if __name__ == "__main__":
    print("🎨 Creating shiny, vibrant app icon...")
    
    try:
        sizes = create_shiny_icon()
        
        # Try to create .icns file
        if create_icns_file(sizes):
            print("✨ Shiny icon creation complete!")
        else:
            print("✨ PNG icons created (manual .icns creation needed)")
            
    except ImportError:
        print("❌ PIL (Pillow) not found. Installing...")
        os.system("pip3 install Pillow")
        print("🔄 Please run the script again after installation.")
    except Exception as e:
        print(f"❌ Error creating icon: {e}")
        print("💡 Make sure you have Python 3 and Pillow installed:")