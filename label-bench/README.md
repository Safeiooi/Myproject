# Label Bench · จัดหน้าฉลากสำหรับพิมพ์ A4

## ภาษาไทย

เครื่องมือออฟไลน์สำหรับสร้างหน้าตัวอย่างฉลาก HTML จาก CSV ใช้ PowerShell 5.1 ที่มีใน Windows และเปิด/พิมพ์จาก Microsoft Edge ได้ ไม่ต้องสมัครบริการออนไลน์หรือแก้ไข CSV ต้นฉบับ

### วิธีใช้

1. เตรียม CSV แบบ UTF-8 ที่มีหัวคอลัมน์ `Name,Code,Quantity`
2. ดับเบิลคลิก `LabelBench.bat` แล้วเลือกไฟล์ CSV
3. เลือกไฟล์ HTML ปลายทาง จากนั้นเปิดหน้าตัวอย่างใน Microsoft Edge
4. ตรวจจำนวนสินค้า แล้วสั่งพิมพ์เองเมื่อพร้อม

ฉลากเรียง 2 คอลัมน์ × 5 แถวต่อหน้า A4 แนวตั้ง ชื่อสินค้าแสดงตัวใหญ่และรหัสคงข้อความเดิมรวมเลขศูนย์นำหน้า จำนวนที่ไม่ใช่จำนวนเต็มบวกจะแจ้งหมายเลขบรรทัดและข้ามแถวนั้น โดยไม่เปลี่ยนไฟล์ต้นทาง

### การตั้งค่าพิมพ์

ใช้กระดาษ A4 แนวตั้ง, สเกล 100%, ปิดหัวกระดาษ/ท้ายกระดาษของเบราว์เซอร์ และคงระยะขอบตามหน้าตัวอย่าง (10 มม.) หน้า HTML จะมีเฉพาะหน้าที่มีฉลาก ไม่มีหน้าว่างท้ายงาน

ตัวอย่าง `samples/labels.csv` สร้างฉลากสินค้า A รหัส `001` จำนวน 6 และสินค้า B รหัส `002` จำนวน 5 รวม 11 ฉลากใน 2 หน้า

## English

Label Bench turns a UTF-8 CSV (`Name,Code,Quantity`) into a local HTML print preview with 2 columns × 5 rows on each portrait A4 sheet. It preserves codes as text (including leading zeroes), reports invalid/non-positive integer quantities by CSV line, and skips those rows without changing the source. Save the output HTML, open it in Microsoft Edge, verify the preview, and print manually at A4 portrait, 100% scale, with browser headers and footers disabled.
