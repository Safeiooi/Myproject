const storageKey = "support-desk-state-v1";
const initialCases = [
  { id: "HD-104", title: "พิมพ์ใบแจ้งหนี้ไม่ได้", team: "อุปกรณ์", urgency: "urgent", status: "open" },
  { id: "HD-102", title: "เข้าใช้งานระบบไม่ได้", team: "บัญชีผู้ใช้", urgency: "normal", status: "open" },
  { id: "HD-108", title: "ขอสิทธิ์เข้าถึงเอกสาร", team: "ระบบงาน", urgency: "normal", status: "open" },
];

const statusFilter = document.querySelector("#status-filter");
const caseList = document.querySelector("#case-list");
const emptyState = document.querySelector("#empty-state");
const statusMessage = document.querySelector("#status-message");
const totalCount = document.querySelector("#total-count");
const openCount = document.querySelector("#open-count");
const closedCount = document.querySelector("#closed-count");
const visibleCount = document.querySelector("#visible-count");

function isValidState(value) {
  return value
    && typeof value === "object"
    && Object.keys(value).length === initialCases.length
    && initialCases.every((item) => ["open", "closed"].includes(value[item.id]));
}

function loadState() {
  const saved = localStorage.getItem(storageKey);
  if (!saved) return Object.fromEntries(initialCases.map((item) => [item.id, "open"]));
  const parsed = JSON.parse(saved);
  if (!isValidState(parsed)) {
    localStorage.removeItem(storageKey);
    return Object.fromEntries(initialCases.map((item) => [item.id, "open"]));
  }
  return parsed;
}

let state = loadState();

function render() {
  const allCases = initialCases.map((item) => ({ ...item, status: state[item.id] }));
  const open = allCases.filter((item) => item.status === "open").length;
  const closed = allCases.length - open;
  const visible = allCases.filter((item) => statusFilter.value === "all" || item.status === statusFilter.value);
  totalCount.textContent = String(allCases.length);
  openCount.textContent = String(open);
  closedCount.textContent = String(closed);
  visibleCount.textContent = `${visible.length} เคส`;
  emptyState.hidden = visible.length > 0;
  caseList.innerHTML = visible.map((item) => `
    <article class="case-card" data-case-id="${item.id}">
      <div class="case-main"><h3 class="case-title">${item.title}</h3><span class="case-id">${item.id}</span></div>
      <div class="case-meta"><strong>ทีมรับผิดชอบ</strong>${item.team}</div>
      <span class="urgency-badge ${item.urgency === "urgent" ? "urgency-urgent" : "urgency-normal"}">${item.urgency === "urgent" ? "ด่วน" : "ปกติ"}</span>
      <span class="case-status ${item.status === "open" ? "status-open" : "status-closed"}">${item.status === "open" ? "เปิด" : "ปิดแล้ว"}</span>
      <button type="button" class="close-button" data-close-id="${item.id}" aria-label="ปิดเคส ${item.id} ${item.title}" ${item.status !== "open" ? "disabled" : ""}>
        ${item.status === "open" ? "ปิดเคส" : "ปิดแล้ว"}
      </button>
    </article>
  `).join("");
}

caseList.addEventListener("click", (event) => {
  const button = event.target.closest("[data-close-id]");
  if (!button || button.disabled) return;
  const caseId = button.dataset.closeId;
  const visibleBefore = [...caseList.querySelectorAll(".case-card")].map((card) => card.dataset.caseId);
  const currentIndex = visibleBefore.indexOf(caseId);
  const nextState = { ...state, [caseId]: "closed" };
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextState));
  } catch (error) {
    statusMessage.hidden = false;
    statusMessage.textContent = "บันทึกสถานะไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์";
    return;
  }

  state = nextState;
  render();
  statusMessage.hidden = false;
  statusMessage.textContent = `ปิดเคส ${caseId} แล้ว`;
  const nextCaseId = visibleBefore[currentIndex + 1] || visibleBefore[currentIndex - 1];
  const nextButton = nextCaseId && caseList.querySelector(`[data-close-id="${nextCaseId}"]`);
  (nextButton || statusFilter).focus();
});

statusFilter.addEventListener("change", render);
render();
