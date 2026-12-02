const icons = { walk: "↗", left: "↰", right: "↱", finish: "⚑" };
const initialStages = [
  { id: "a", start: "ประตู", end: "ลาน", icon: "walk", distance: 80, text: "เดินตรงผ่านซุ้มหน้าโรงและเลี้ยวเข้าลาน" },
  { id: "b", start: "ลาน", end: "สวน", icon: "right", distance: 120, text: "เลี้ยวขวาไปตามทางเดินใต้ร่มไม้" },
  { id: "c", start: "สวน", end: "โต๊ะลงทะเบียน", icon: "finish", distance: 40, text: "ถึงทางแยก ให้มุ่งไปที่ป้ายลงทะเบียน" }
];
let stages = initialStages.map(stage => ({ ...stage }));

function escapeHtml(value) {
  const span = document.createElement("span"); span.textContent = value; return span.innerHTML;
}
function render() {
  const total = stages.reduce((sum, stage) => sum + Number(stage.distance || 0), 0);
  document.querySelector("#stage-count").textContent = stages.length;
  document.querySelector("#total-distance").textContent = total;
  document.querySelector("#sheet-total").textContent = `${total} ม.`;
  document.querySelector("#route-start").textContent = stages[0]?.start || "";
  document.querySelector("#route-end").textContent = stages.at(-1)?.end || "";
  document.querySelector("#route-list").innerHTML = stages.map((stage, index) => `
    <li class="route-item" data-id="${escapeHtml(stage.id)}">
      <span class="route-number">${index + 1}</span>
      <span class="route-icon" aria-label="${stage.icon}">${icons[stage.icon]}</span>
      <div class="route-copy"><h3>${escapeHtml(stage.start)} → ${escapeHtml(stage.end)}</h3><p>${escapeHtml(stage.text)}</p></div>
      <div class="route-distance">${Number(stage.distance)} ม.</div>
      <div class="route-actions">
        <button type="button" data-move="up" aria-label="เลื่อนช่วง ${index + 1} ขึ้น" ${index === 0 ? "disabled" : ""}>↑</button>
        <button type="button" data-move="down" aria-label="เลื่อนช่วง ${index + 1} ลง" ${index === stages.length - 1 ? "disabled" : ""}>↓</button>
      </div>
    </li>`).join("");
}
document.querySelector("#route-form").addEventListener("submit", event => {
  event.preventDefault();
  const distance = Number(document.querySelector("#route-distance").value);
  const start = document.querySelector("#start-place").value.trim();
  const end = document.querySelector("#end-place").value.trim();
  if (!start || !end || !Number.isFinite(distance) || distance < 0) return;
  stages.push({ id: `stage-${Date.now()}`, start, end, icon: document.querySelector("#route-icon").value, distance, text: document.querySelector("#route-text").value.trim() || "เดินไปยังจุดถัดไป" });
  document.querySelector("#start-place").value = end;
  document.querySelector("#end-place").value = "";
  document.querySelector("#route-distance").value = "";
  document.querySelector("#route-text").value = "";
  render();
});
document.querySelector("#route-list").addEventListener("click", event => {
  const button = event.target.closest("[data-move]");
  if (!button || button.disabled) return;
  const item = button.closest(".route-item");
  const index = stages.findIndex(stage => stage.id === item.dataset.id);
  const nextIndex = index + (button.dataset.move === "up" ? -1 : 1);
  if (nextIndex < 0 || nextIndex >= stages.length) return;
  [stages[index], stages[nextIndex]] = [stages[nextIndex], stages[index]];
  render();
  document.querySelectorAll(`[data-move="${button.dataset.move}"]`)[nextIndex]?.focus();
});
document.querySelector("#print-route").addEventListener("click", () => window.print());
render();
