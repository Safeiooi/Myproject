# Focus Dial

Offline Windows 10/11 desktop timer using PowerShell 5.1 and Windows Forms. No web connection, administrator rights, or system configuration changes.

## Run / วิธีเปิด

Double-click `FocusDial.bat`. Set minutes and seconds, then choose **Start**, **Pause**, **Resume**, or **Reset**. **Always on top** pins the window above others. The optional system sound is off by default. The ring and large digits are accompanied by explicit Ready/Running/Paused/Time is up text.

ดับเบิลคลิก `FocusDial.bat` ตั้งนาทีและวินาที แล้วใช้ปุ่มเริ่ม พัก ทำต่อ หรือเริ่มใหม่ เลือกวางหน้าต่างไว้ด้านบนได้ และเสียงเมื่อครบเวลาปิดไว้เป็นค่าเริ่มต้น วงแหวน ตัวเลข และข้อความสถานะแสดงผลร่วมกัน

## Test

Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-FocusDial.ps1` from this folder. Its deterministic clock test simulates the requested 10-second timer: run three seconds, pause for three seconds (the display value stays at seven), then resume for the remaining seven seconds. It also checks one completion transition and reset.

Manual Windows UI check: set 0 minutes, 10 seconds; start; pause at about 7 seconds remaining; wait 3 seconds and confirm the displayed time is unchanged; resume and confirm completion in the remaining time (within 1 second). A real UI screenshot/interaction has not been captured in this run.
