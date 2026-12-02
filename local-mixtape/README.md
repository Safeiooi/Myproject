# Local Mixtape · เพลย์ลิสต์จากเพลงในเครื่อง

## ภาษาไทย

เครื่องมือออฟไลน์สำหรับจัดลำดับเพลง MP3, WAV และ FLAC แล้วบันทึกเป็น M3U8 ใช้ Windows PowerShell 5.1 และ Windows Forms ที่มีใน Windows ไม่ติดตั้งเครื่องเล่นเพิ่ม และไม่แก้แท็ก ย้าย เปลี่ยนชื่อ หรือลบไฟล์ต้นฉบับ

### วิธีใช้

1. ดับเบิลคลิก `LocalMixtape.bat`
2. เลือก **เพิ่มเพลง** แล้วเลือกไฟล์เสียงหนึ่งไฟล์หรือหลายไฟล์
3. เลือกเพลงในรายการแล้วใช้ปุ่มขึ้น/ลงเพื่อจัดลำดับ เพลงที่อ้างพาธเดิมซ้ำจะถูกข้าม
4. เลือก **บันทึก M3U8** แล้วระบุตำแหน่งเพลย์ลิสต์
5. เปิดไฟล์ M3U8 ด้วยโปรแกรมเล่นเพลงที่ติดตั้งอยู่แล้ว

รายการใน M3U8 เรียงตามที่แสดงในหน้าต่าง ใช้พาธสัมพัทธ์เมื่อเพลงกับเพลย์ลิสต์อยู่ในไดรฟ์เดียวกัน และใช้พาธเต็มเมื่ออยู่คนละไดรฟ์ ชื่อภาษาไทยบันทึกเป็น UTF-8

## English

Local Mixtape is an offline Windows Forms playlist organizer for MP3, WAV, and FLAC files. Double-click `LocalMixtape.bat`, add tracks, select a track and move it up or down, then save an M3U8 playlist. Duplicate paths are skipped. Same-drive tracks use relative paths; tracks on another drive use full paths. The source audio files and tags are never changed. Open the saved playlist in a player already installed on your PC.
