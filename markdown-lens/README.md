# Markdown Lens · เปิดตัวอย่างบันทึก Markdown

## ภาษาไทย

เครื่องมือแปลง Markdown เป็นหน้า HTML สำหรับอ่านแบบออฟไลน์ ใช้ PowerShell 5.1 ที่มีใน Windows ไม่โหลดรูป แบบอักษร สคริปต์ หรือทรัพยากรจากอินเทอร์เน็ต

### วิธีใช้

1. ดับเบิลคลิก `MarkdownLens.bat`
2. เลือกไฟล์ Markdown ที่เข้ารหัส UTF-8
3. เลือกชื่อและตำแหน่งไฟล์ HTML ผลลัพธ์
4. เปิด HTML ในเบราว์เซอร์บน Windows

รองรับหัวข้อระดับ 1–3, ย่อหน้า, รายการหัวข้อย่อยซ้อนระดับ และบล็อกโค้ดแบบรั้วสามแบ็กทิก สารบัญคลิกไปยังหัวข้อได้ และหัวข้อชื่อซ้ำจะได้ ID ไม่ซ้ำกัน HTML ดิบจะแสดงเป็นข้อความปกติ ไม่ถูกประมวลผลเป็นแท็ก

ไฟล์ `samples/reading-sample.md` มีหัวข้อภาษาไทยซ้ำ บล็อกโค้ดหลายบรรทัด รายการซ้อน และแท็ก `<strong>` สำหรับลองแปลง

## English

Markdown Lens converts a UTF-8 Markdown note into a small offline HTML reading page using Windows PowerShell 5.1. It supports H1–H3 headings, paragraphs, nested unordered lists, and triple-backtick code fences. The clickable contents list uses unique IDs for duplicate headings. Raw HTML is escaped and shown as text; the output loads no external images, fonts, scripts, or network resources.
