# เลื่อนคีย์คอร์ด · Chord Transposer

## ภาษาไทย

เครื่องมือออฟไลน์สำหรับนักกีตาร์ พิมพ์คอร์ดคั่นด้วยช่องว่าง เช่น `C Am F G` แล้วเลื่อนแถบตั้งแต่ −12 ถึง +12 ครึ่งเสียง แอปคำนวณจากชุดต้นฉบับทุกครั้ง คง `m` สำหรับคอร์ดไมเนอร์ และแสดงโน้ตผลลัพธ์เป็นชาร์ป รองรับโน้ต A–G พร้อม `#` หรือ `b` และคอร์ดเมเจอร์/ไมเนอร์ หากมีคอร์ดที่ไม่รองรับ เช่น `G7` จะแจ้งชื่อและปิดปุ่มคัดลอกจนกว่าจะแก้ชุดคอร์ด

เปิด `index.html` ด้วยเว็บเบราว์เซอร์ได้ทันที ไม่ต้องติดตั้งหรือเชื่อมต่ออินเทอร์เน็ต

### ตรวจสอบ

ต้องมี Node.js 18 ขึ้นไป จากโฟลเดอร์นี้รัน `node --test tests/core.test.js` เพื่อทดสอบตัวอย่าง +2/−1, คอร์ดแฟลต, คอร์ดที่ไม่รองรับ และขอบเขตการเลื่อนหนึ่ง octave

## English

An offline guitar chord transposer. Enter space-separated chords such as `C Am F G`, then move the slider from −12 to +12 semitones. Every result is calculated from the original input; minor `m` suffixes are preserved, and output note names use sharps. A–G roots with `#` or `b`, major chords, and minor chords are supported. Unsupported names such as `G7` are identified and copying is disabled until the input is corrected.

Open `index.html` directly in a modern browser. No installation or network connection is required. Run `node --test tests/core.test.js` for focused checks.
