# Helpdesk Dashboard

![ภาพประกอบแดชบอร์ด Helpdesk](assets/helpdesk-illustration.svg)

## ภาษาไทย

### โปรเจกต์นี้ทำอะไร และช่วยอย่างไร

Helpdesk Dashboard เป็นหน้าเว็บสำหรับทีมซัพพอร์ตขนาดเล็ก ใช้รวบรวมคำขอหรือปัญหาจากผู้ใช้ไว้ในรายการเดียว แทนการไล่ดูหลายที่ ช่วยให้ทีมเห็นจำนวนเคสที่ยังต้องจัดการและเคสที่ปิดแล้ว ค้นหาเรื่องที่ต้องการ กรองตามสถานะ และดูจำนวนงานแยกตามหมวดหมู่ได้ทันที จึงช่วยลดโอกาสลืมติดตามคำขอและทำให้เห็นภาพรวมงานของทีมง่ายขึ้น

### ความสามารถ

- แสดงเคสตัวอย่าง 8 รายการเมื่อเปิดใช้ครั้งแรก พร้อมสรุปเคสทั้งหมด เคสที่ยังเปิด และเคสที่ปิดแล้ว
- เพิ่มเคสด้วยชื่อเรื่องและหมวดหมู่ ค้นหาจากชื่อเรื่อง กรองตามสถานะ และปิดหรือเปิดเคสกลับมาอีกครั้งได้
- แสดงกราฟจำนวนเคสแยกตามหมวดหมู่ และแจ้งเมื่อไม่พบรายการที่ค้นหา
- บันทึกข้อมูลใน `localStorage` ของเบราว์เซอร์ เปิดหน้าเดิมใหม่แล้วยังเห็นข้อมูล และไม่เพิ่มเคสตัวอย่างซ้ำ
- ใช้งานออฟไลน์ได้ ไม่ต้องติดตั้งแพ็กเกจหรือเชื่อมต่อบริการภายนอก

> ข้อมูลเก็บอยู่ในเบราว์เซอร์และเครื่องที่เปิดใช้งานนี้ ไม่ได้ซิงก์หรือแชร์กับสมาชิกทีมคนอื่นโดยอัตโนมัติ

### วิธีเปิดใช้งาน

1. เปิด `index.html` ด้วยเว็บเบราว์เซอร์ หรือดับเบิลคลิก `start-dashboard.bat` บน Windows
2. กด **เพิ่มเคส** เพื่อสร้างคำขอใหม่ แล้วค้นหา กรอง หรือกด **ปิดเคส** เมื่องานเสร็จ
3. ข้อมูลจะถูกเก็บไว้ในเบราว์เซอร์เครื่องเดิมโดยอัตโนมัติ

ครั้งแรกที่เปิดจะมีเคสตัวอย่าง 8 รายการให้ทดลองใช้งาน

## English

### What it does and how it helps

Helpdesk Dashboard is a simple ticket tracker for small support teams. It brings user requests into one list instead of spreading them across multiple places. The team can see open and closed workloads, find requests, filter by status, and view tickets by category—making it easier to follow up and less likely that a request gets overlooked.

### Features

- Starts with eight sample tickets and live counts for all, open, and closed tickets
- Add tickets with a title and category, search by title, filter by status, and close or reopen tickets from the list
- View a category chart and a clear message when no tickets match a search
- Persists data in the browser's `localStorage` without re-adding sample tickets on later visits
- Works offline with no package installation or external service

> Data stays in the browser on the device where the dashboard is opened. It is not automatically synced or shared with other team members.

### Getting started

1. Open `index.html` in a web browser, or double-click `start-dashboard.bat` on Windows.
2. Select **เพิ่มเคส** to add a request, then search, filter, or close it when resolved.
3. Your data is saved automatically in that browser on that device.

The first launch includes eight sample tickets to explore.
