const storageKey = "room-bookings-state-v1";
const initialBookings = [
  { id: "B-01", room: "บัว", date: "2027-01-12", start: "10:00", end: "11:00", title: "วางแผนงานทีม" },
  { id: "P-01", room: "ไผ่", date: "2027-01-12", start: "09:00", end: "10:00", title: "ประชุมโครงการ" },
];

const form = document.querySelector("#booking-form");
const roomSelect = document.querySelector("#room-select");
const dateInput = document.querySelector("#booking-date");
const startInput = document.querySelector("#start-time");
const endInput = document.querySelector("#end-time");
const titleInput = document.querySelector("#meeting-title");
const availability = document.querySelector("#availability");
const bookButton = document.querySelector("#book-button");
const bookingRows = document.querySelector("#booking-rows");
const emptyState = document.querySelector("#empty-state");
const scheduleRoom = document.querySelector("#schedule-room");

function isValidBooking(booking) {
  return booking
    && typeof booking.id === "string"
    && ["บัว", "ไผ่"].includes(booking.room)
    && /^\d{4}-\d{2}-\d{2}$/.test(booking.date)
    && /^\d{2}:\d{2}$/.test(booking.start)
    && /^\d{2}:\d{2}$/.test(booking.end)
    && booking.start < booking.end
    && typeof booking.title === "string";
}

function loadBookings() {
  const saved = localStorage.getItem(storageKey);
  if (!saved) return [...initialBookings];
  const parsed = JSON.parse(saved);
  if (!Array.isArray(parsed) || parsed.some((booking) => !isValidBooking(booking))) {
    localStorage.removeItem(storageKey);
    return [...initialBookings];
  }
  return parsed;
}

let bookings = loadBookings();

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;",
  })[character]);
}

function formatDate(value) {
  const [year, month, day] = value.split("-").map(Number);
  return new Intl.DateTimeFormat("th-TH", { day: "numeric", month: "short", year: "numeric" })
    .format(new Date(year, month - 1, day));
}

function findConflict() {
  return bookings.find((booking) => (
    booking.room === roomSelect.value
    && booking.date === dateInput.value
    && startInput.value < booking.end
    && endInput.value > booking.start
  ));
}

function updateAvailability() {
  const start = startInput.value;
  const end = endInput.value;
  availability.className = "availability";
  bookButton.disabled = true;

  if (!roomSelect.value || !dateInput.value || !start || !end || !titleInput.value.trim()) {
    availability.textContent = "กรอกห้อง วันที่ เวลา และหัวข้อให้ครบ";
    availability.classList.add("is-error");
    return;
  }
  if (end <= start) {
    availability.textContent = "เวลาไม่ถูกต้อง · เวลาจบต้องอยู่หลังเวลาเริ่ม";
    availability.classList.add("is-error");
    return;
  }

  const conflict = findConflict();
  if (conflict) {
    availability.textContent = `ชนกับนัดเดิม · ${conflict.title} (${conflict.start}–${conflict.end})`;
    availability.classList.add("is-conflict");
    return;
  }

  availability.textContent = "ว่าง · สามารถจองช่วงเวลานี้";
  bookButton.disabled = false;
}

function renderBookings() {
  const visible = bookings
    .filter((booking) => booking.room === roomSelect.value && booking.date === dateInput.value)
    .sort((first, second) => first.start.localeCompare(second.start));
  scheduleRoom.textContent = `ห้อง${roomSelect.value}`;
  emptyState.hidden = visible.length > 0;
  bookingRows.innerHTML = visible.map((booking) => `
    <tr data-booking-id="${booking.id}">
      <td>${formatDate(booking.date)}</td>
      <td>${booking.start}–${booking.end}</td>
      <td>${escapeHtml(booking.title)}</td>
      <td><span class="booking-status">จองแล้ว</span></td>
    </tr>
  `).join("");
}

function refreshView() {
  renderBookings();
  updateAvailability();
}

form.addEventListener("submit", (event) => {
  event.preventDefault();
  updateAvailability();
  if (bookButton.disabled) return;

  const booking = {
    id: `R-${Date.now()}`,
    room: roomSelect.value,
    date: dateInput.value,
    start: startInput.value,
    end: endInput.value,
    title: titleInput.value.trim(),
  };
  const nextBookings = [...bookings, booking];
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextBookings));
  } catch (error) {
    availability.textContent = "บันทึกการจองไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์";
    availability.className = "availability is-error";
    return;
  }

  bookings = nextBookings;
  renderBookings();
  availability.textContent = "จองแล้ว · ช่วงเวลานี้ถูกเพิ่มในตาราง";
  availability.className = "availability is-booked";
  bookButton.disabled = true;
});

for (const control of [roomSelect, dateInput, startInput, endInput, titleInput]) {
  control.addEventListener("input", refreshView);
  control.addEventListener("change", refreshView);
}

dateInput.value = "2027-01-12";
startInput.value = "10:30";
endInput.value = "11:30";
titleInput.value = "ประชุมทีม";
refreshView();
