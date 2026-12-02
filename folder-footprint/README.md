# Folder Footprint · แผนที่พื้นที่โฟลเดอร์

## ภาษาไทย

เครื่องมือ Windows แบบออฟไลน์สำหรับดูว่าโฟลเดอร์ลูกชั้นแรกส่วนใดใช้พื้นที่มากที่สุด ใช้ PowerShell 5.1 และหน้าต่างเลือกโฟลเดอร์ที่มีมากับ Windows ไม่ต้องติดตั้งแพ็กเกจหรือใช้สิทธิ์ผู้ดูแลระบบ

### วิธีใช้

1. ดับเบิลคลิก `FolderFootprint.bat`
2. เลือกโฟลเดอร์ที่ต้องการตรวจ
3. เลือกชื่อและตำแหน่งบันทึกรายงาน HTML
4. เปิดรายงานที่สร้างขึ้นอัตโนมัติ

รายงานแสดงขนาดรวม จำนวนไฟล์ จำนวนรายการที่อ่านไม่ได้ และแถบสัดส่วนของแต่ละโฟลเดอร์ลูกชั้นแรก เรียงจากใช้พื้นที่มากไปน้อย ไฟล์ที่อยู่ตรงโฟลเดอร์ที่เลือกจะอยู่ในกลุ่ม **Files at selected folder root · ไฟล์ระดับบนสุด** เครื่องมือข้าม junction และ symlink เพื่อไม่ตามลิงก์วน และอ่านเฉพาะข้อมูลไฟล์โดยไม่แก้ไข ย้าย เปลี่ยนชื่อ หรือลบไฟล์ต้นฉบับ

ถ้าบางรายการอ่านไม่ได้ รายงานจะแสดงจำนวนที่พบปัญหาและยังสรุปไฟล์ส่วนที่อ่านได้

### ตัวอย่างผล

ชุดตัวอย่างมีไฟล์ใน Art รวม 3 MiB, Notes รวม 1 MiB และไฟล์ระดับบนสุด 1 MiB:

| กลุ่ม | ขนาด | สัดส่วน |
| --- | ---: | ---: |
| Art | 3.00 MiB | 60% |
| Notes | 1.00 MiB | 20% |
| ไฟล์ระดับบนสุด | 1.00 MiB | 20% |
| **รวม** | **5.00 MiB** | **100%** |

[![รายงาน Folder Footprint จากชุดข้อมูลตัวอย่าง](docs/images/sample-report.png)](docs/images/sample-report.png)

## English

Folder Footprint is an offline Windows utility for finding which first-level folders use the most disk space. It uses PowerShell 5.1 and the Windows folder picker; no installation or administrator rights are needed.

Double-click `FolderFootprint.bat`, choose a folder, choose where to save the HTML report, and the report opens automatically. It shows total size, scanned file count, unreadable-entry count, and labeled proportional bars sorted largest first. Files directly inside the selected folder have their own group. Junctions and symbolic links are skipped to avoid loops. Source files are only read, never changed, moved, renamed, or deleted.
