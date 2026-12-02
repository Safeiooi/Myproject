const storageKey = "community-reports-state-v1";
const seedReports = [
  {
    id: "C-08",
    title: "ไฟถนนดับ",
    area: "สวนเหนือ",
    type: "ไฟส่องสว่าง",
    status: "reported",
    history: [{ status: "reported", at: new Date(Date.now() - 3600000).toISOString() }],
  },
  {
    id: "M-03",
    title: "ขยะล้นถัง",
    area: "ตลาดใต้",
    type: "ขยะและความสะอาด",
    status: "reported",
    history: [{ status: "reported", at: new Date(Date.now() - 7200000).toISOString() }],
  },
];

const areaFilter = document.querySelector("#area-filter");
const reportList = document.querySelector("#report-list");
const emptyState = document.querySelector("#empty-state");
const reportCount = document.querySelector("#report-count");
const reportedCount = document.querySelector("#reported-count");
const progressCount = document.querySelector("#progress-count");
const visibleCount = document.querySelector("#visible-count");
const dialog = document.querySelector("#history-dialog");
const historyReport = document.querySelector("#history-report");
const historyTimeline = document.querySelector("#history-timeline");
const toast = document.querySelector("#toast");
let toastTimer;

function isValidReport(report) {
  return report
    && typeof report.id === "string"
    && typeof report.title === "string"
    && typeof report.area === "string"
    && typeof report.type === "string"
    && ["reported", "in_progress"].includes(report.status)
    && Array.isArray(report.history)
    && report.history.every((event) => ["reported", "in_progress"].includes(event.status) && typeof event.at === "string");
}

function loadReports() {
  const saved = localStorage.getItem(storageKey);
  if (!saved) return structuredClone(seedReports);
  const parsed = JSON.parse(saved);
  if (!Array.isArray(parsed) || parsed.length !== seedReports.length || parsed.some((report) => !isValidReport(report))) {
    localStorage.removeItem(storageKey);
    return structuredClone(seedReports);
  }
  return parsed;
}

let reports = loadReports();

function statusLabel(status) {
  return status === "in_progress" ? "กำลังแก้ไข" : "รับแจ้ง";
}

function showToast(message) {
  toast.textContent = message;
  toast.hidden = false;
  window.clearTimeout(toastTimer);
  toastTimer = window.setTimeout(() => { toast.hidden = true; }, 2500);
}

function render() {
  const reported = reports.filter((report) => report.status === "reported").length;
  const inProgress = reports.length - reported;
  const filtered = reports.filter((report) => areaFilter.value === "all" || report.area === areaFilter.value);
  reportCount.textContent = String(reports.length);
  reportedCount.textContent = String(reported);
  progressCount.textContent = String(inProgress);
  visibleCount.textContent = `${filtered.length} รายการ`;
  emptyState.hidden = filtered.length > 0;
  reportList.innerHTML = filtered.map((report) => `
    <article class="report-card" data-report-id="${report.id}">
      <div class="report-main">
        <button type="button" class="report-title" data-history-id="${report.id}">${report.title}</button>
        <span class="report-id">${report.id}</span>
      </div>
      <div class="report-meta"><strong>พื้นที่</strong>${report.area}</div>
      <div class="report-meta"><strong>ประเภท</strong>${report.type}</div>
      <span class="status-badge ${report.status === "in_progress" ? "status-progress" : "status-reported"}">${statusLabel(report.status)}</span>
      <button type="button" class="action-button" data-accept-id="${report.id}" ${report.status !== "reported" ? "disabled" : ""}>
        ${report.status === "reported" ? "รับเรื่อง" : "กำลังดำเนินการ"}
      </button>
    </article>
  `).join("");
}

function openHistory(reportId) {
  const report = reports.find((item) => item.id === reportId);
  if (!report) return;
  historyReport.innerHTML = `<strong>${report.title} · ${report.id}</strong><span>${report.area} · ${report.type} · ${statusLabel(report.status)}</span>`;
  historyTimeline.innerHTML = report.history.map((event) => `
    <li>
      <strong>${statusLabel(event.status)}</strong>
      <time datetime="${event.at}">${new Intl.DateTimeFormat("th-TH", { dateStyle: "medium", timeStyle: "short" }).format(new Date(event.at))}</time>
    </li>
  `).join("");
  dialog.showModal();
}

reportList.addEventListener("click", (event) => {
  const historyButton = event.target.closest("[data-history-id]");
  if (historyButton) {
    openHistory(historyButton.dataset.historyId);
    return;
  }

  const acceptButton = event.target.closest("[data-accept-id]");
  if (!acceptButton) return;
  const reportId = acceptButton.dataset.acceptId;
  const nextReports = reports.map((report) => report.id === reportId && report.status === "reported"
    ? {
      ...report,
      status: "in_progress",
      history: [...report.history, { status: "in_progress", at: new Date().toISOString() }],
    }
    : report);
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextReports));
  } catch (error) {
    showToast("บันทึกสถานะไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์");
    return;
  }
  reports = nextReports;
  render();
  showToast(`อัปเดต ${reportId} เป็น “กำลังแก้ไข” แล้ว`);
});

document.querySelector("#close-history").addEventListener("click", () => dialog.close());
dialog.addEventListener("click", (event) => {
  if (event.target === dialog) dialog.close();
});
areaFilter.addEventListener("change", render);
render();
