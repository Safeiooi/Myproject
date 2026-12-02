const storageKey = "pocket-kanban-cards-v1";
const labels = { todo: "รอทำ", doing: "กำลังทำ", done: "เสร็จแล้ว" };
let cards = loadCards();
const dialog = document.querySelector("#card-dialog");

function loadCards() {
  try {
    const value = JSON.parse(localStorage.getItem(storageKey));
    return Array.isArray(value) ? value.filter(c => c && c.id && labels[c.column]) : [];
  } catch { return []; }
}
function save() {
  try { localStorage.setItem(storageKey, JSON.stringify(cards)); document.querySelector("#board-status").textContent = "บันทึกในเครื่องแล้ว"; }
  catch { document.querySelector("#board-status").textContent = "ไม่สามารถบันทึกในเครื่องได้"; }
}
function escapeHtml(value) {
  const span = document.createElement("span"); span.textContent = value; return span.innerHTML;
}
function render() {
  ["todo","doing","done"].forEach(column => {
    const items = cards.filter(card => card.column === column);
    document.querySelector(`[data-count="${column}"]`).textContent = items.length;
    document.querySelector(`[data-list="${column}"]`).innerHTML = items.map(card => `
      <article class="card" tabindex="0" role="button" data-id="${escapeHtml(card.id)}" aria-label="แก้ไข ${escapeHtml(card.title)}">
        <h3>${escapeHtml(card.title)}</h3><p>${escapeHtml(card.note || "ไม่มีโน้ต")}</p>
        <small>คลิกเพื่อแก้ไขหรือย้าย</small>
      </article>`).join("");
  });
  save();
}
function openEditor(card) {
  document.querySelector("#dialog-title").textContent = card ? "แก้ไขงาน" : "เพิ่มงานใหม่";
  document.querySelector("#card-id").value = card?.id || "";
  document.querySelector("#card-title").value = card?.title || "";
  document.querySelector("#card-note").value = card?.note || "";
  document.querySelector("#card-column").value = card?.column || "todo";
  document.querySelector("#delete-card").hidden = !card;
  dialog.showModal();
  document.querySelector("#card-title").focus();
}
document.querySelector("#open-add").addEventListener("click", () => openEditor());
document.querySelector("#close-dialog").addEventListener("click", () => dialog.close());
document.querySelector("#board").addEventListener("click", event => {
  const cardElement = event.target.closest(".card");
  if (cardElement) openEditor(cards.find(card => card.id === cardElement.dataset.id));
});
document.querySelector("#board").addEventListener("keydown", event => {
  if ((event.key === "Enter" || event.key === " ") && event.target.closest(".card")) {
    event.preventDefault();
    event.target.closest(".card").click();
  }
});
document.querySelector("#card-form").addEventListener("submit", event => {
  event.preventDefault();
  const id = document.querySelector("#card-id").value;
  const title = document.querySelector("#card-title").value.trim();
  if (!title) return;
  const record = { id: id || `card-${Date.now()}-${Math.random().toString(16).slice(2)}`, title, note: document.querySelector("#card-note").value.trim(), column: document.querySelector("#card-column").value };
  if (id) cards = cards.map(card => card.id === id ? record : card); else cards.push(record);
  render(); dialog.close();
});
document.querySelector("#delete-card").addEventListener("click", () => {
  const id = document.querySelector("#card-id").value;
  cards = cards.filter(card => card.id !== id); render(); dialog.close();
});
render();
