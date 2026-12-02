# Photo Contact Sheet · แผ่นรวมภาพพร้อมชื่อไฟล์

## ภาษาไทย

เครื่องมือ Windows สำหรับทำแผ่นตัวอย่างภาพ JPEG/PNG เพื่อให้ลูกค้าเลือกภาพ ใช้ PowerShell 5.1 และ System.Drawing ที่มากับ Windows ไม่ต้องติดตั้งโปรแกรมหรือส่งภาพออกนอกเครื่อง

### วิธีใช้

1. ดับเบิลคลิก `ContactSheet.bat`
2. เลือกโฟลเดอร์ภาพ
3. เลือกชื่อและตำแหน่งไฟล์ PNG ใหม่
4. เปิดแผ่นภาพที่สร้างขึ้นอัตโนมัติ

ภาพเรียงตามชื่อไฟล์ 4 คอลัมน์ รักษาสัดส่วนภาพและรองรับ EXIF orientation ของ JPEG หากไฟล์ภาพอ่านไม่ได้ ชื่อไฟล์จะแสดงในส่วนแยกด้านล่าง ผลลัพธ์ต้องเป็นชื่อไฟล์ใหม่ เครื่องมือไม่แก้ไข ย้าย เปลี่ยนชื่อ หรือลบภาพต้นฉบับ

## English

Photo Contact Sheet creates a four-column PNG preview of JPEG and PNG photos for clients to review. It uses Windows PowerShell 5.1 and System.Drawing, preserves image proportions, applies JPEG EXIF orientation, and lists unreadable filenames separately. Choose a new output filename; source images are only read and never changed, moved, renamed, or deleted.
