# Helpdesk Dashboard

![ภาพประกอบแดชบอร์ด Helpdesk](assets/helpdesk-illustration.svg)

## ภาษาไทย

### ตัวอย่างโปรเจกต์ในรีโพนี้

- [Helpdesk Dashboard](index.html) — ติดตาม ค้นหา และปิดเคสซัพพอร์ตแบบออฟไลน์
- [คิวช่วยเหลือ · Support Desk](support-desk/README.md) — กรองและปิดเคส พร้อมติดตามทีมและความเร่งด่วน
- [ตารางจองห้อง · Room Bookings](room-bookings/README.md) — ตรวจเวลาชนกันและจองช่วงว่าง
- [วันลาของทีม · Team Leave](team-leave/README.md) — ตรวจสิทธิ์คงเหลือและอนุมัติคำขอลา
- [Folder Footprint](folder-footprint/README.md) — ดูโฟลเดอร์ที่ใช้พื้นที่มากที่สุดและส่งออกรายงาน
- [Photo Contact Sheet](photo-contact-sheet/README.md) — รวมภาพ JPEG/PNG สี่คอลัมน์พร้อมชื่อไฟล์
- [โต๊ะยืมของ · Lending Desk](lending-desk/README.md) — ดูสต็อกอุปกรณ์ส่วนกลาง ยืม/คืน และเปิดดูประวัติ
- [ชั้นเก็บอะไหล่ · Parts Inventory](parts-inventory/README.md) — เบิกอะไหล่และกรองของที่ถึงจุดสั่งซื้อ
- [สมุดรายจ่าย · Monthly Expenses](monthly-expenses/README.md) — เลือกเดือนและหมวดเพื่อดูรายการกับยอดรวม
- [มิเตอร์พลังงาน · Energy Meter](energy-meter/README.md) — เทียบการใช้ไฟสองสัปดาห์และดูเปอร์เซ็นต์เปลี่ยนแปลง
- [โหวตหัวข้อเวิร์กช็อป · Workshop Poll](workshop-poll/README.md) — โหวตครั้งเดียว ดูคะแนนเสมอ และจำผลหลังรีเฟรช
- [ทบทวนคำศัพท์ · Vocabulary Review](vocabulary-review/README.md) — พลิกบัตรศัพท์ญี่ปุ่นและติดตามคำที่จำได้
- [แจ้งเรื่องชุมชน · Community Reports](community-reports/README.md) — กรองพื้นที่ รับเรื่อง และดูประวัติสถานะ
- [วาระประชุม · Meeting Agenda](meeting-agenda/README.md) — เลื่อนวาระและคำนวณเวลาเริ่ม–จบใหม่
- [โต๊ะปรับเวลาคำบรรยาย · Subtitle Offset Desk](subtitle-offset-desk/README.md) — เลื่อนเวลาคำบรรยาย SRT พร้อมตรวจตัวอย่างก่อนส่งออก
- [เลื่อนคีย์คอร์ด · Chord Transposer](chord-transposer/README.md) — เปลี่ยนคีย์คอร์ดพร้อมคงรูปแบบเมเจอร์และไมเนอร์
- [โต๊ะวาดตราพิกเซล · Pixel Stamp Studio](pixel-stamp-studio/README.md) — วาดตรา 8×8 และส่งออก PNG โปร่งใส
- [คู่สีอ่านง่าย · Contrast Checker](contrast-checker/README.md) — ตรวจอัตราส่วนคอนทราสต์ตามเกณฑ์ WCAG
- [ผังที่นั่งงานเล็ก · Seating Planner](seating-planner/README.md) — จัดที่นั่งและสลับรายชื่อแขก
- [เกมแยกขยะ · Recycling Sorter](recycling-sorter/README.md) — ฝึกแยกขยะพร้อมสรุปคำตอบที่ควรทบทวน
- [ผู้ช่วยเขียนบันทึกรุ่น · Changelog Composer](changelog-composer/README.md) — เรียบเรียงและดาวน์โหลด release notes ภาษาไทย
- [ปรับสูตรอาหาร · Recipe Scaler](recipe-scaler/README.md) — คำนวณวัตถุดิบตามจำนวนคน
- [บอร์ดงาน · Pocket Kanban](pocket-kanban/README.md) — จัดการ์ดงานสามสถานะและบันทึกในเครื่อง
- [การ์ดเส้นทาง · Pocket Route Cards](pocket-route-cards/README.md) — ทำแผนที่เส้นทางพร้อมระยะทางรวม
- [Folder Report สำหรับ Windows](#เครื่องมือ-windows-folder-report) — สรุปขนาดไฟล์ในโฟลเดอร์ด้วย PowerShell

### โปรเจกต์นี้ทำอะไร และช่วยอย่างไร

Helpdesk Dashboard เป็นหน้าเว็บสำหรับทีมซัพพอร์ตขนาดเล็ก ใช้รวบรวมคำขอหรือปัญหาจากผู้ใช้ไว้ในรายการเดียว แทนการไล่ดูหลายที่ ช่วยให้ทีมเห็นจำนวนเคสที่ยังต้องจัดการและเคสที่ปิดแล้ว ค้นหาเรื่องที่ต้องการ กรองตามสถานะ และดูจำนวนงานแยกตามหมวดหมู่ได้ทันที จึงช่วยลดโอกาสลืมติดตามคำขอและทำให้เห็นภาพรวมงานของทีมง่ายขึ้น

### ความสามารถ

- แสดงเคสตัวอย่าง 8 รายการเมื่อเปิดใช้ครั้งแรก พร้อมสรุปเคสทั้งหมด เคสที่ยังเปิด และเคสที่ปิดแล้ว
- เพิ่มเคสด้วยชื่อเรื่องและหมวดหมู่ ค้นหาจากชื่อเรื่อง กรองตามสถานะ และปิดเคสจากรายการ
- แสดงกราฟจำนวนเคสแยกตามหมวดหมู่ และแจ้งเมื่อไม่พบรายการที่ค้นหา
- บันทึกข้อมูลใน `localStorage` ของเบราว์เซอร์ เปิดหน้าเดิมใหม่แล้วยังเห็นข้อมูล และไม่เพิ่มเคสตัวอย่างซ้ำ
- ใช้งานออฟไลน์ได้ ไม่ต้องติดตั้งแพ็กเกจหรือเชื่อมต่อบริการภายนอก

> ข้อมูลเก็บอยู่ในเบราว์เซอร์และเครื่องที่เปิดใช้งานนี้ ไม่ได้ซิงก์หรือแชร์กับสมาชิกทีมคนอื่นโดยอัตโนมัติ

### วิธีเปิดใช้งาน

1. เปิด `index.html` ด้วยเว็บเบราว์เซอร์ หรือดับเบิลคลิก `start-dashboard.bat` บน Windows
2. กด **เพิ่มเคส** เพื่อสร้างคำขอใหม่ แล้วค้นหา กรอง หรือกด **ปิดเคส** เมื่องานเสร็จ
3. ข้อมูลจะถูกเก็บไว้ในเบราว์เซอร์เครื่องเดิมโดยอัตโนมัติ

ครั้งแรกที่เปิดจะมีเคสตัวอย่าง 8 รายการให้ทดลองใช้งาน

### เครื่องมือ Windows: Folder Report

`folder-report.bat` สร้างรายงานพื้นที่ของโฟลเดอร์ที่เลือก โดยใช้ PowerShell ที่มีมากับ Windows รองรับการลากโฟลเดอร์มาวางบนไฟล์ `.bat` หรือดับเบิลคลิกแล้วกรอกพาธเอง รวมถึงพาธภาษาไทยและชื่อที่มีช่องว่าง

รายงาน `.txt` จะถูกบันทึกไว้ข้างไฟล์เครื่องมือ โดยมีวันและเวลาในชื่อไฟล์ แล้วเปิดให้อัตโนมัติ รายงานเรียงนามสกุลตามขนาดรวมจากมากไปน้อย แสดงจำนวนไฟล์และขนาดของแต่ละกลุ่ม พร้อมรายชื่อไฟล์ที่ใหญ่ที่สุดไม่เกิน 5 ไฟล์ เครื่องมืออ่านไฟล์ต้นฉบับเท่านั้น ไม่ย้าย เปลี่ยนชื่อ หรือลบไฟล์

**ตัวอย่างรายงาน**

```text
FOLDER REPORT
=============
Folder: C:\Users\Nok\Documents\งาน ลูกค้า
Generated: 2026-12-02 18:00:00
Files found: 4
Total size: 1.32 MB (1,385,267 bytes)

BY EXTENSION (largest total size first)
---------------------------------------
  Extension                 Files      Total bytes
  .jpg                          2        1,258,291 (1.20 MB)
  .pdf                          1          122,880 (120.00 KB)
  [no extension]                1            4,096 (4.00 KB)

LARGEST FILES (up to 5)
-----------------------
1. C:\Users\Nok\Documents\งาน ลูกค้า\ภาพปก.jpg - 1,200,000 bytes (1.14 MB)
2. C:\Users\Nok\Documents\งาน ลูกค้า\สัญญา.pdf - 122,880 bytes (120.00 KB)
3. C:\Users\Nok\Documents\งาน ลูกค้า\รูปย่อ.jpg - 58,291 bytes (56.92 KB)
4. C:\Users\Nok\Documents\งาน ลูกค้า\NOTES - 4,096 bytes (4.00 KB)
```

โฟลเดอร์ว่างจะแสดง `Files found: 0`, `Total size: 0 B`, และข้อความว่าไม่มีไฟล์ในทั้งสองส่วนของรายงาน

### เครื่องมือ Windows เพิ่มเติม

- [Thai CSV Desk](thai-csv-desk/docs/README.md) — ตรวจ CSV ภาษาไทยและส่งออก UTF-8 พร้อม BOM
- [Focus Dial](focus-dial/docs/README.md) — จับเวลาทำงานและพักด้วย Stopwatch
- [Pack Check](pack-check/README.md) — เช็กรายการของจำเป็นและบันทึกแยกตามทริป
- [Receipt Rollup](receipt-rollup/README.md) — รวมยอดใบเสร็จรายเดือนและส่งออกรายงาน HTML
- [Copy Check](copy-check/README.md) — เทียบไฟล์สองโฟลเดอร์ด้วย SHA-256 แบบอ่านอย่างเดียว
- [Local Mixtape](local-mixtape/README.md) — จัดลำดับเพลงและส่งออก M3U8
- [Markdown Lens](markdown-lens/README.md) — แปลง Markdown เป็น HTML สำหรับอ่านออฟไลน์
- [Label Bench](label-bench/README.md) — จัดหน้าฉลาก CSV สำหรับพิมพ์ A4

## English

### What it does and how it helps

Helpdesk Dashboard is a simple ticket tracker for small support teams. It brings user requests into one list instead of spreading them across multiple places. The team can see open and closed workloads, find requests, filter by status, and view tickets by category—making it easier to follow up and less likely that a request gets overlooked.

The separate [Support Desk queue](support-desk/README.md) demonstrates the D01 flow with assigned teams, urgency labels, and keyboard-friendly case closing.

The [Room Bookings dashboard](room-bookings/README.md) checks room and time-slot conflicts before a booking is saved.

The [Team Leave dashboard](team-leave/README.md) tracks sample leave balances and requests, with an approval flow that persists without deducting days twice.

The [Folder Footprint utility](folder-footprint/README.md) scans folder sizes offline and exports a standalone HTML report, skipping junctions and symbolic links.

The [Photo Contact Sheet utility](photo-contact-sheet/README.md) arranges JPEG/PNG previews in a four-column PNG while preserving image proportions.

### Offline mini apps

- [Subtitle Offset Desk](subtitle-offset-desk/README.md) previews and shifts SRT cue times before UTF-8 export.
- [Chord Transposer](chord-transposer/README.md) transposes supported major/minor chords.
- [Pixel Stamp Studio](pixel-stamp-studio/README.md) draws 8×8 pixel stamps and exports transparent PNGs.
- [Contrast Checker](contrast-checker/README.md) checks WCAG text contrast thresholds.
- [Seating Planner](seating-planner/README.md) arranges guests and swaps assigned seats.
- [Recycling Sorter](recycling-sorter/README.md) teaches sorting and reviews incorrect answers.
- [Changelog Composer](changelog-composer/README.md) drafts and exports release notes in Markdown.
- [Recipe Scaler](recipe-scaler/README.md) scales ingredient quantities by serving count.
- [Pocket Kanban](pocket-kanban/README.md) organizes and persists cards across three workflow columns.
- [Pocket Route Cards](pocket-route-cards/README.md) creates ordered route steps with a total distance.

### Additional Windows utilities

- [Thai CSV Desk](thai-csv-desk/docs/README.md) previews Thai CSV encodings and exports UTF-8 with BOM.
- [Focus Dial](focus-dial/docs/README.md) provides a desktop focus timer with pause and resume.
- [Pack Check](pack-check/README.md) saves trip-specific packing checklists.
- [Receipt Rollup](receipt-rollup/README.md) totals monthly receipts and exports a standalone HTML report.
- [Copy Check](copy-check/README.md) compares two folders by SHA-256 without modifying either.
- [Local Mixtape](local-mixtape/README.md) orders local audio paths and exports M3U8 playlists.
- [Markdown Lens](markdown-lens/README.md) turns Markdown notes into offline HTML.
- [Label Bench](label-bench/README.md) lays CSV labels out for A4 printing.

### Features

- Starts with eight sample tickets and live counts for all, open, and closed tickets
- Add tickets with a title and category, search by title, filter by status, and close tickets from the list
- View a category chart and a clear message when no tickets match a search
- Persists data in the browser's `localStorage` without re-adding sample tickets on later visits
- Works offline with no package installation or external service

> Data stays in the browser on the device where the dashboard is opened. It is not automatically synced or shared with other team members.

### Getting started

1. Open `index.html` in a web browser, or double-click `start-dashboard.bat` on Windows.
2. Select **เพิ่มเคส** to add a request, then search, filter, or close it when resolved.
3. Your data is saved automatically in that browser on that device.

The first launch includes eight sample tickets to explore.

### Parts Inventory

The [Parts Inventory dashboard](parts-inventory/README.md) tracks stock codes, shelf locations, on-hand quantities, and reorder points. Try withdrawing four USB-C cables from `CB-12`, then filter to **ต้องเติม** to see its remaining stock and reorder threshold.

### Monthly Expenses

The [Monthly Expenses dashboard](monthly-expenses/README.md) shows sample spending by month and category. Select January 2027 and **อาหาร** to see two food purchases totaling 200 baht.

### Energy Meter

The [Energy Meter dashboard](energy-meter/README.md) compares office electricity use by zone. Zone A shows 120 kWh in week one and 90 kWh in week two—a 30 kWh or 25% decrease.

### Workshop Poll

The [Workshop Poll](workshop-poll/README.md) lets club members vote once per browser, shows live vote bars, and remembers the vote after a refresh.

### Vocabulary Review

The [Vocabulary Review deck](vocabulary-review/README.md) provides six Japanese flashcards with Thai meanings. Mark **猫（ねこ）** and **水（みず）** as known to see two remembered cards and four still to review.

### Community Reports

The [Community Reports dashboard](community-reports/README.md) filters sample neighborhood issues by area, updates their status, and shows each report's ordered history.

### Meeting Agenda

The [Meeting Agenda dashboard](meeting-agenda/README.md) recalculates times when topics move. Moving **งานถัดไป** up makes it start at 09:10, moves **ตัดสินใจ** to 09:15, and keeps the meeting end at 09:35.

### Windows utility: Folder Report

`folder-report.bat` creates a disk-usage report for a selected folder using the PowerShell included with Windows. Drag a folder onto the `.bat` file, or double-click it and enter a path. Paths with spaces and Thai names are supported.

The timestamped `.txt` report is saved beside the tool and opened automatically. It lists extensions in descending order by total size, with file counts and sizes, followed by up to five largest files. Source files are read only; the tool never moves, renames, or deletes them.

The example report above shows the output format. For an empty folder, the report shows zero files, `0 B` total size, and a no-files message in both sections.
