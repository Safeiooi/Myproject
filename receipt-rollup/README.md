# W06 Receipt Rollup / สรุปใบเสร็จรายเดือน

## ไทย
- ดับเบิลคลิก `ReceiptRollup.bat`
- เลือก CSV ตามคอลัมน์ `date,category,amount` (ยอดทศนิยมสองตำแหน่ง)
- เลือกเดือน แสดงแถวที่ใช้/แถวอ่านไม่ได้ และยอดรวมต่อหมวด
- ส่งออก HTML ใหม่พร้อมกราฟแท่งแนวนอน เลือกปลายทางเองและเปิดออฟไลน์ได้
- ไฟล์ CSV ต้นฉบับไม่ถูกแก้ไข ข้อมูลตัวอย่างใน `sample-data/receipts.csv`
- ทดสอบการอ่าน/สรุป: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1`

## English
- Double-click `ReceiptRollup.bat`.
- Select a CSV with `date,category,amount` columns.
- Choose a month; totals use `decimal` and include negative refunds.
- Export a new self-contained HTML report with horizontal category bars.
- The source CSV is unchanged. Sample: `sample-data/receipts.csv`.
- Run core tests with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Run-Tests.ps1`.

GUI screenshot not produced or verified in this environment.
