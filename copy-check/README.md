# W07 Copy Check / เทียบสำเนาสองโฟลเดอร์

## ไทย
- ดับเบิลคลิก `CopyCheck.bat`
- เลือกโฟลเดอร์ต้นทางและสำเนา
- เปรียบเทียบพาธสัมพัทธ์และ SHA-256 แบบอ่านอย่างเดียว
- ข้าม junction/symlink และแสดงไฟล์ที่อ่านไม่ได้แยก
- เลือกบันทึกรายงาน HTML ใหม่ นอกโฟลเดอร์ทั้งสอง
- ตัวอย่างทดสอบอยู่ใน `sample-data/source` และ `sample-data/copy`
- ทดสอบการเทียบและยืนยันว่าไฟล์ไม่เปลี่ยน: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1`

## English
- Double-click `CopyCheck.bat`.
- Select source and copy folders.
- Compare relative paths and SHA-256 in read-only mode.
- Junctions/symlinks are skipped; unreadable paths are reported.
- Save a new HTML report outside both compared folders.
- Samples: `sample-data/source` and `sample-data/copy`.
- Run core tests with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1`.

GUI screenshot not produced or verified in this environment.
