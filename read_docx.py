import zipfile
import re
import sys

def read_docx(file_path):
    try:
        with zipfile.ZipFile(file_path) as docx:
            xml_content = docx.read('word/document.xml').decode('utf-8')
            paragraphs = xml_content.split('<w:p')
            result = []
            for p in paragraphs:
                texts = re.findall(r'<w:t(?:[^>]*)>(.*?)<\/w:t>', p)
                if texts:
                    result.append("".join(texts))
            return "\n".join(result)
    except Exception as e:
        return str(e)

if __name__ == "__main__":
    content = read_docx(r"D:\桌面\project1\计算机科学与技术20221836040马晓洋.docx")
    print(content)
