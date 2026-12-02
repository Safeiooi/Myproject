# W05 Pack Check / เช็กลิสต์จัดกระเป๋า

## ไทย
- ดับเบิลคลิก `PackCheck.bat`
- เพิ่มรายการ ปรับหมวด/จำเป็น และติ๊กที่เก็บใส่กระเป๋าแล้ว
- รายการถูกเก็บที่ `%LOCALAPPDATA%\PackCheck` และโหลดกลับอัตโนมัติ
- `รายการทริปใหม่` แยกชุดข้อมูลเดิม `ส่งออก HTML` สำหรับพิมพ์
- ข้อมูลตัวอย่างอยู่ใน `sample-data/pack-check.json`
- ทดสอบแกนการบันทึก/นับรายการ: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1`

## English
- Double-click `PackCheck.bat`.
- Add, categorize, mark required items, and tick packed items.
- Lists are stored under `%LOCALAPPDATA%\PackCheck` and restore automatically.
- **New Trip** creates a separate list; **Export HTML** prints a report.
- Sample: `sample-data/pack-check.json`.
- Run core tests with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1`.

GUI screenshot not produced or verified in this environment.
