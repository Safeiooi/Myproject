# โต๊ะยืมของ · Lending Desk

![ภาพปกโต๊ะยืมของ](docs/portfolio-cover.png)

**โต๊ะยืมของ** คือแดชบอร์ดสำหรับผู้ดูแลอุปกรณ์ส่วนกลาง ให้ทีมรู้ว่าอะไรพร้อมยืม ใครกำลังใช้อยู่ และของชิ้นไหนหมดจนต้องเติม โดยไม่ต้องไล่เช็กสมุดหรือถามกันในแชต สถานะและประวัติจะบันทึกไว้ในเบราว์เซอร์เครื่องนี้ ใช้ HTML, CSS และ JavaScript ธรรมดา ทำงานออฟไลน์และไม่ต้องติดตั้งแพ็กเกจ

## เริ่มใช้งาน

เปิด `index.html` ในเว็บเบราว์เซอร์ หรือดับเบิลคลิก `start-dashboard.bat` บน Windows ครั้งแรกมีตัวอย่างกล้อง 2 ตัว ขาตั้งกล้อง 3 ชุด และไมค์ไร้สาย 1 ตัว

## ทดลองใช้ 3 ขั้น

1. กด **ยืม 1 ชิ้น** บนการ์ดไมค์ แล้วกรอกชื่อผู้ยืมและกำหนดคืน
2. คงเหลือไมค์จะลดจาก **1 เหลือ 0** สถานะจะเปลี่ยนเป็น **ต้องเติม** และปุ่มยืมจะปิดใช้งานเพื่อกันยืมเกิน
3. กด **คืนของ** ในรายการกำลังยืม ยอดไมค์จะกลับเป็น **1** และมีบันทึกทั้งการยืมและคืนในประวัติ แม้ปิดแล้วเปิดหน้าใหม่

> เก็บข้อมูลใน `localStorage` ของเบราว์เซอร์และเครื่องที่เปิดหน้าแอป ข้อมูลไม่ซิงก์หรือแชร์กับสมาชิกคนอื่นโดยอัตโนมัติ

## ภาพหน้าจอ

คลิกภาพเพื่อเปิดดูไฟล์ขนาดเต็ม:

<a href="docs/images/desktop-home.png"><img src="docs/images/desktop-home.png" alt="ภาพหน้าหลักเดสก์ท็อป แสดงตัวอย่างอุปกรณ์และยอดก่อนยืม" width="48%"></a>
<a href="docs/images/after-borrow.png"><img src="docs/images/after-borrow.png" alt="ภาพหลังยืมไมค์ แสดงยอดคงเหลือศูนย์ ป้ายต้องเติม และชื่อผู้ยืม" width="48%"></a>
<a href="docs/images/after-return.png"><img src="docs/images/after-return.png" alt="ภาพหลังคืนไมค์ แสดงยอดคงเหลือกลับเป็นหนึ่งและประวัติยืมคืน" width="48%"></a>
<a href="docs/images/mobile.png"><img src="docs/images/mobile.png" alt="ภาพมุมมองมือถือของโต๊ะยืมของ แสดงการ์ดอุปกรณ์และปุ่มยืม" width="48%"></a>

ภาพปกขนาด 1200 × 630 ใช้ภาพแอปที่รันจริงร่วมกับภาพวาดกล่องอุปกรณ์ต้นฉบับ ไฟล์ SVG ที่แก้ไขต่อได้อยู่ที่ [`docs/portfolio-cover.svg`](docs/portfolio-cover.svg); favicon และไอคอน Windows ที่วาดจากรูปกล่องเดียวกันอยู่ที่ [`assets/toolbox.svg`](assets/toolbox.svg) และ [`assets/toolbox.ico`](assets/toolbox.ico)

รายละเอียดปัญหา วิธีแก้ ผลทดสอบ สถานะ และรายการไฟล์ภาพอยู่ใน [เอกสารพอร์ต](docs/portfolio.md).

## English

**Lending Desk** is a small team's shared-equipment dashboard. See what's available, who has borrowed each item, and what needs restocking—without chasing a paper log or chat messages. The app uses plain HTML, CSS, and JavaScript, works offline, and saves its inventory and loan history in this browser on this device.

### Getting started

Open `index.html` in a browser, or double-click `start-dashboard.bat` on Windows. The starter inventory includes two cameras, three tripods, and one wireless microphone.

### Try the three-step demo

1. Select **ยืม 1 ชิ้น** on the microphone card, then enter a borrower and due date.
2. The microphone count drops from **1 to 0**, its status changes to **ต้องเติม** (Restock), and borrowing is disabled until a unit is returned.
3. Select **คืนของ** in the active-loans list. The count returns to **1**, both actions appear in the history, and the data remains after reopening the page.

> Data stays in `localStorage` in this browser on this device; it is not automatically synced or shared with other team members.

### Screenshots

Click any screenshot to open its full-size file. Each image includes descriptive alt text:

<a href="docs/images/desktop-home.png"><img src="docs/images/desktop-home.png" alt="Desktop home screen with the sample inventory and initial stock counts" width="48%"></a>
<a href="docs/images/after-borrow.png"><img src="docs/images/after-borrow.png" alt="After borrowing the microphone: zero available, restock status, and borrower details" width="48%"></a>
<a href="docs/images/after-return.png"><img src="docs/images/after-return.png" alt="After returning the microphone: one available and both actions in the history" width="48%"></a>
<a href="docs/images/mobile.png"><img src="docs/images/mobile.png" alt="Mobile view of the Lending Desk inventory and borrow controls" width="48%"></a>

The **1200 × 630** portfolio cover combines a screenshot of the running app with original toolbox artwork. Edit the source at [`docs/portfolio-cover.svg`](docs/portfolio-cover.svg). The matching browser favicon and Windows icon are [`assets/toolbox.svg`](assets/toolbox.svg) and [`assets/toolbox.ico`](assets/toolbox.ico). See the [portfolio notes](docs/portfolio.md) for the problem, implementation, verification, limitations, and image files.
