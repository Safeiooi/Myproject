const storageKey = "team-leave-state-v1";
const employees = [
  { id: "pim", name: "พิม", startingDays: 5 },
  { id: "nok", name: "นก", startingDays: 7 },
  { id: "mali", name: "มะลิ", startingDays: 4 },
];
const initialRequests = [
  { id: "LV-101", employeeId: "pim", reason: "ธุระส่วนตัว", startDate: "12 ม.ค. 2570", endDate: "13 ม.ค. 2570", days: 2 },
  { id: "LV-102", employeeId: "nok", reason: "พักผ่อนประจำปี", startDate: "15 ม.ค. 2570", endDate: "15 ม.ค. 2570", days: 1 },
  { id: "LV-103", employeeId: "mali", reason: "นัดพบแพทย์", startDate: "20 ม.ค. 2570", endDate: "20 ม.ค. 2570", days: 1 },
];
const initialRequestIds = initialRequests.map((request) => request.id);

const employeeSelect = document.querySelector("#employee-select");
const employeeName = document.querySelector("#employee-name");
const balanceCount = document.querySelector("#balance-count");
const requestList = document.querySelector("#request-list");
const emptyState = document.querySelector("#empty-state");
const visibleCount = document.querySelector("#visible-count");
const statusMessage = document.querySelector("#status-message");
const totalCount = document.querySelector("#total-count");
const pendingCount = document.querySelector("#pending-count");
const approvedCount = document.querySelector("#approved-count");

function createInitialState() {
  return {
    balances: Object.fromEntries(employees.map((employee) => [employee.id, employee.startingDays])),
    statuses: Object.fromEntries(initialRequests.map((request) => [request.id, "pending"])),
  };
}

function isValidState(value) {
  return value
    && typeof value === "object"
    && value.balances
    && value.statuses
    && Object.keys(value.balances).length === employees.length
    && employees.every((employee) => Number.isInteger(value.balances[employee.id])
      && value.balances[employee.id] >= 0
      && value.balances[employee.id] <= employee.startingDays)
    && Object.keys(value.statuses).length === initialRequests.length
    && initialRequests.every((request) => ["pending", "approved"].includes(value.statuses[request.id]));
}

function loadState() {
  try {
    const saved = localStorage.getItem(storageKey);
    if (!saved) return { state: createInitialState(), notice: "" };
    const parsed = JSON.parse(saved);
    if (isValidState(parsed)) return { state: parsed, notice: "" };
    return { state: createInitialState(), notice: "ข้อมูลที่บันทึกไม่ถูกต้อง กำลังแสดงข้อมูลตัวอย่าง" };
  } catch {
    return { state: createInitialState(), notice: "อ่านข้อมูลที่บันทึกไม่ได้ กำลังแสดงข้อมูลตัวอย่าง" };
  }
}

const loaded = loadState();
let state = loaded.state;
let selectedEmployeeId = employees[0].id;

function showMessage(message) {
  statusMessage.hidden = false;
  statusMessage.textContent = message;
}

function createRequestCard(request, employee) {
  const card = document.createElement("article");
  card.className = "request-card";

  const main = document.createElement("div");
  main.className = "request-main";
  const title = document.createElement("h3");
  title.className = "request-title";
  title.textContent = request.reason;
  const metadata = document.createElement("p");
  metadata.className = "request-meta";
  metadata.textContent = `${request.startDate} – ${request.endDate} · ${request.days} วันทำงาน`;
  const status = document.createElement("span");
  const isPending = state.statuses[request.id] === "pending";
  status.className = `request-status ${isPending ? "status-pending" : "status-approved"}`;
  status.textContent = isPending ? "รอพิจารณา" : "อนุมัติแล้ว";
  main.append(title, metadata, status);

  const button = document.createElement("button");
  button.type = "button";
  button.className = "approve-button";
  button.dataset.approveId = request.id;
  button.setAttribute("aria-label", `อนุมัติคำขอลาของ${employee.name} ${request.days} วันทำงาน`);
  button.disabled = !isPending || state.balances[employee.id] < request.days;
  button.textContent = isPending ? "อนุมัติคำขอ" : "อนุมัติแล้ว";
  card.append(main, button);
  return card;
}

function render() {
  const employee = employees.find((item) => item.id === selectedEmployeeId);
  const allStatuses = initialRequests.map((request) => state.statuses[request.id]);
  const pending = allStatuses.filter((status) => status === "pending").length;
  const approved = allStatuses.length - pending;
  const requests = initialRequests.filter((request) => request.employeeId === employee.id);

  employeeName.textContent = employee.name;
  balanceCount.textContent = String(state.balances[employee.id]);
  totalCount.textContent = String(initialRequests.length);
  pendingCount.textContent = String(pending);
  approvedCount.textContent = String(approved);
  visibleCount.textContent = `${requests.length} รายการ`;
  emptyState.hidden = requests.length > 0;
  requestList.replaceChildren(...requests.map((request) => createRequestCard(request, employee)));
}

employees.forEach((employee) => {
  const option = document.createElement("option");
  option.value = employee.id;
  option.textContent = employee.name;
  employeeSelect.append(option);
});

employeeSelect.addEventListener("change", () => {
  selectedEmployeeId = employeeSelect.value;
  statusMessage.hidden = true;
  render();
});

requestList.addEventListener("click", (event) => {
  const button = event.target.closest("[data-approve-id]");
  if (!button || button.disabled) return;
  const request = initialRequests.find((item) => item.id === button.dataset.approveId);
  if (!request || state.statuses[request.id] !== "pending") return;
  if (state.balances[request.employeeId] < request.days) {
    showMessage(`สิทธิ์วันลาของ${employees.find((item) => item.id === request.employeeId).name}ไม่เพียงพอสำหรับคำขอนี้`);
    return;
  }

  const nextState = {
    balances: { ...state.balances, [request.employeeId]: state.balances[request.employeeId] - request.days },
    statuses: { ...state.statuses, [request.id]: "approved" },
  };
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextState));
  } catch {
    showMessage("บันทึกการอนุมัติไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์");
    return;
  }

  state = nextState;
  render();
  showMessage(`อนุมัติคำขอลาของ${employees.find((item) => item.id === request.employeeId).name}แล้ว ใช้สิทธิ์ ${request.days} วันทำงาน`);
  const nextButton = requestList.querySelector("button:not(:disabled)");
  (nextButton || employeeSelect).focus();
});

if (loaded.notice) showMessage(loaded.notice);
render();
