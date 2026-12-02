# Thai CSV Desk

Offline Windows 10/11 utility for previewing and cleaning a local CSV file. No Excel, administrator rights, or network access required.

## Run / วิธีเปิด

Double-click `ThaiCsvDesk.bat` (or run it from Explorer). Choose **UTF-8** or **Windows-874**, then open a CSV. Select only the columns whose surrounding whitespace should be removed. The before/after tables refresh immediately; changed cells in the after table are underlined. **Save new UTF-8 CSV** writes a separate file with a BOM for Excel and refuses to overwrite the input.

ดับเบิลคลิก `ThaiCsvDesk.bat` เลือก UTF-8 หรือ Windows-874 แล้วเปิดไฟล์ CSV ในเครื่อง เลือกเฉพาะคอลัมน์ที่ต้องการตัดช่องว่าง ตรวจตารางก่อน/หลัง และบันทึกเป็นไฟล์ใหม่ UTF-8 พร้อม BOM โปรแกรมไม่แก้ไฟล์ต้นฉบับ

## Test

Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-ThaiCsvDesk.ps1` from this folder. The test verifies the Windows-874 example, quoted comma handling, `0012`, selective trimming, UTF-8 BOM output, round-trip values, and source-file immutability.

The sample in `samples\retail-sample.csv` uses Windows-874.
