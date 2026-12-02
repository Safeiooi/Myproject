# วันลาของทีม · Team Leave

## ภาษาไทย

แดชบอร์ดตัวอย่างสำหรับทีมเล็ก ใช้เลือกพนักงาน ตรวจสิทธิ์วันลาคงเหลือ และพิจารณาคำขอลา โดยเก็บข้อมูลในเครื่อง ไม่ต้องติดตั้งหรือเชื่อมต่ออินเทอร์เน็ต

### วิธีเปิด

1. เปิด `index.html` ในเว็บเบราว์เซอร์ หรือดับเบิลคลิก `start-leave.bat` บน Windows
2. เลือกพนักงานเพื่อดูสิทธิ์คงเหลือและรายการคำขอ
3. กด **อนุมัติคำขอ** เพื่อบันทึกผล ระบบหักวันลาเฉพาะครั้งแรกและจำสถานะหลังรีเฟรช

ข้อมูลตั้งต้นมีพนักงานสามคน พิมมีสิทธิ์ 5 วันและคำขอ 2 วันทำงาน เมื่ออนุมัติยอดคงเหลือจะเป็น 3 วัน สถานะเปลี่ยนเป็น “อนุมัติแล้ว” และปุ่มจะไม่อนุมัติซ้ำ

ภาพด้านล่างแสดงผลหลังอนุมัติ:

[![พิมมีวันลาคงเหลือ 3 วันและคำขอได้รับอนุมัติ](docs/images/pim-approved.png)](docs/images/pim-approved.png)

ข้อมูลที่บันทึกอยู่ใน `localStorage` ของเบราว์เซอร์และเครื่องนี้ ไม่ได้แชร์หรือซิงก์กับสมาชิกทีมคนอื่น

## English

Team Leave is a small offline dashboard for selecting an employee, checking remaining leave, and reviewing requests. It uses plain HTML, CSS, and JavaScript with no installation or internet connection.

Open `index.html` in a browser or double-click `start-leave.bat` on Windows. Select an employee and approve a request. Pim starts with 5 days remaining and a 2-working-day request; approval changes the balance to 3, marks the request as approved, and cannot deduct the days twice. State persists in this browser's local storage.
