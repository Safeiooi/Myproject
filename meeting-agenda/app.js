const storageKey = "meeting-agenda-order-v1";
const startMinutes = 9 * 60;
const initialAgenda = [
  { id: "team-news", title: "ข่าวทีม", duration: 10, description: "อัปเดตข่าวสารและความคืบหน้าสั้น ๆ" },
  { id: "decisions", title: "ตัดสินใจ", duration: 20, description: "หารือประเด็นและสรุปทางเลือกของทีม" },
  { id: "next-steps", title: "งานถัดไป", duration: 5, description: "ระบุเจ้าของงานและขั้นตอนต่อไป" },
];

const agendaList = document.querySelector("#agenda-list");
const meetingEnd = document.querySelector("#meeting-end");
const agendaCount = document.querySelector("#agenda-count");
const scheduleStatus = document.querySelector("#schedule-status");

function loadAgenda() {
  const saved = localStorage.getItem(storageKey);
  if (!saved) return [...initialAgenda];
  const order = JSON.parse(saved);
  if (!Array.isArray(order) || order.length !== initialAgenda.length || new Set(order).size !== initialAgenda.length || order.some((id) => !initialAgenda.some((item) => item.id === id))) {
    localStorage.removeItem(storageKey);
    return [...initialAgenda];
  }
  return order.map((id) => initialAgenda.find((item) => item.id === id));
}

let agenda = loadAgenda();

function formatTime(totalMinutes) {
  const hours = Math.floor(totalMinutes / 60);
  const minutes = totalMinutes % 60;
  return `${String(hours).padStart(2, "0")}:${String(minutes).padStart(2, "0")}`;
}

function render() {
  let currentTime = startMinutes;
  const schedule = agenda.map((item) => {
    const entry = { ...item, start: currentTime, end: currentTime + item.duration };
    currentTime = entry.end;
    return entry;
  });

  agendaCount.textContent = String(agenda.length);
  meetingEnd.textContent = formatTime(currentTime);
  agendaList.innerHTML = schedule.map((item, index) => `
    <li class="agenda-item" data-agenda-id="${item.id}">
      <div class="agenda-copy">
        <h3>${item.title}</h3>
        <p>${item.description} · ${item.duration} นาที</p>
      </div>
      <div class="agenda-time" aria-label="เวลา ${item.title}">
        <span>เริ่ม</span><strong>${formatTime(item.start)}</strong>
        <span>จบ</span><strong>${formatTime(item.end)}</strong>
      </div>
      <div class="agenda-actions">
        <button type="button" class="move-button" data-move="up" data-agenda-id="${item.id}" aria-label="เลื่อน ${item.title} ขึ้น" ${index === 0 ? "disabled" : ""}>↑</button>
        <button type="button" class="move-button" data-move="down" data-agenda-id="${item.id}" aria-label="เลื่อน ${item.title} ลง" ${index === agenda.length - 1 ? "disabled" : ""}>↓</button>
      </div>
    </li>
  `).join("");
}

agendaList.addEventListener("click", (event) => {
  const button = event.target.closest("[data-move]");
  if (!button || button.disabled) return;
  const index = agenda.findIndex((item) => item.id === button.dataset.agendaId);
  const nextIndex = index + (button.dataset.move === "up" ? -1 : 1);
  if (index < 0 || nextIndex < 0 || nextIndex >= agenda.length) return;

  const nextAgenda = [...agenda];
  [nextAgenda[index], nextAgenda[nextIndex]] = [nextAgenda[nextIndex], nextAgenda[index]];
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextAgenda.map((item) => item.id)));
  } catch (error) {
    scheduleStatus.textContent = "บันทึกลำดับไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์";
    return;
  }
  agenda = nextAgenda;
  render();
  scheduleStatus.textContent = `ย้าย “${agenda[nextIndex].title}” แล้ว`;
  agendaList.querySelector(`[data-agenda-id="${button.dataset.agendaId}"][data-move="${button.dataset.move}"]`)?.focus();
});

render();
