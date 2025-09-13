#!/usr/bin/env python3

def create_chinese_html():
    html_content = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body {
            font-family: "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", sans-serif;
            background-color: white;
            padding: 50px;
            line-height: 1.8;
        }
        .title {
            font-size: 36px;
            font-weight: bold;
            margin-bottom: 30px;
        }
        .large {
            font-size: 24px;
            margin-bottom: 20px;
        }
        .medium {
            font-size: 18px;
            margin-bottom: 15px;
        }
        .english {
            color: blue;
        }
    </style>
</head>
<body>
    <div class="title">中文文字识别测试</div>
    
    <div class="large">这是一个测试文档 (This is a test document)</div>
    
    <div class="large">繁體中文測試：視覺框架應該能夠識別這些文字</div>
    
    <div class="large">简体中文测试：苹果的视觉框架支持多种语言</div>
    
    <div class="medium">• 你好世界 (Hello World)</div>
    <div class="medium">• 人工智能 (Artificial Intelligence)</div>
    <div class="medium">• 机器学习 (Machine Learning)</div>
    
    <div class="large">数字测试: 一二三四五 12345</div>
    <div class="large">日期: 2024年1月1日</div>
    
    <div class="large english">English text for comparison: OCR Test</div>
</body>
</html>
'''
    
    with open('chinese_test.html', 'w', encoding='utf-8') as f:
        f.write(html_content)
    
    print("✅ Chinese test HTML created: chinese_test.html")
    print("📝 Instructions:")
    print("1. Open chinese_test.html in Safari")
    print("2. Take a screenshot (Cmd+Shift+4)")
    print("3. Use the screenshot for OCR testing")
    print("4. Or use Safari's 'Export as PDF' then screenshot the PDF")

if __name__ == "__main__":
    create_chinese_html()