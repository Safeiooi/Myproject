# โต๊ะปรับเวลาคำบรรยาย · Subtitle Offset Desk

## ภาษาไทย

เครื่องมือออฟไลน์สำหรับเลื่อนเวลาในไฟล์ `.srt` พร้อมดูเวลาเดิมและเวลาใหม่ของทุกคิวเคียงกัน เปิดไฟล์ UTF-8 หรือวาง/แก้ข้อความ SRT แล้วใส่ค่ามิลลิวินาทีที่ต้องการ: ค่าบวกทำให้คำบรรยายช้าลง ค่าลบทำให้เร็วขึ้น

หากคิวใดเริ่มก่อน `00:00:00,000` แอปจะแจ้งหมายเลขคิวและปิดการดาวน์โหลดไว้จนกว่าจะแก้ค่าได้ ดาวน์โหลดเป็น UTF-8 ชื่อ `retimed.srt`; หมายเลขคิว เนื้อหา การขึ้นบรรทัด และรูปแบบบรรทัดต้นฉบับจะคงเดิม

เปิด `index.html` ด้วยเบราว์เซอร์สมัยใหม่ได้เลย ไม่ต้องติดตั้งแพ็กเกจหรือเชื่อมต่ออินเทอร์เน็ต

### ตรวจสอบ

ต้องมี Node.js 18 ขึ้นไป จากโฟลเดอร์นี้รัน `node --test tests/core.test.js` เพื่อทดสอบตัวอย่าง 2 คิว, ภาษาไทย, บรรทัด CRLF, ข้ามนาที, คิวติดลบ และข้อความที่ไม่มีคิว

## English

An offline `.srt` timing tool. Load a UTF-8 subtitle file or paste its text, enter a signed millisecond offset, and compare original and shifted cue times. Positive values delay subtitles; negative values move them earlier. If any cue would start before zero, export is blocked and the offending cue is identified. Download the result as UTF-8 `retimed.srt` while preserving cue numbers, text, line breaks, and original file line endings.

Open `index.html` directly in a modern browser. No installation or network connection is required. Run `node --test tests/core.test.js` to execute the focused checks.
