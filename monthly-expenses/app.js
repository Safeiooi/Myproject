const expenses = [
  { date: "2027-01-08", category: "อาหาร", description: "มื้อกลางวัน", amount: 120 },
  { date: "2027-01-12", category: "เดินทาง", description: "รถไฟฟ้า", amount: 50 },
  { date: "2027-01-18", category: "อาหาร", description: "อาหารเย็น", amount: 80 },
  { date: "2027-01-22", category: "บ้าน", description: "น้ำยาทำความสะอาด", amount: 145 },
  { date: "2027-02-02", category: "อาหาร", description: "มื้อกลางวัน", amount: 135 },
  { date: "2027-02-06", category: "เดินทาง", description: "รถโดยสาร", amount: 35 },
  { date: "2027-02-14", category: "สาธารณูปโภค", description: "ค่าอินเทอร์เน็ต", amount: 490 },
  { date: "2027-03-03", category: "อาหาร", description: "ซื้อของเข้าครัว", amount: 210 },
  { date: "2027-03-10", category: "เดินทาง", description: "รถไฟฟ้า", amount: 50 },
];

const monthNames = ["มกราคม", "กุมภาพันธ์", "มีนาคม", "เมษายน", "พฤษภาคม", "มิถุนายน", "กรกฎาคม", "สิงหาคม", "กันยายน", "ตุลาคม", "พฤศจิกายน", "ธันวาคม"];
const monthFilter = document.querySelector("#month-filter");
const categoryFilter = document.querySelector("#category-filter");
const rows = document.querySelector("#expense-rows");
const emptyState = document.querySelector("#empty-state");
const totalAmount = document.querySelector("#total-amount");
const tableTotal = document.querySelector("#table-total");
const entryCount = document.querySelector("#entry-count");
const selectedCategory = document.querySelector("#selected-category");
const summaryPeriod = document.querySelector("#summary-period");
const visibleCount = document.querySelector("#visible-count");
const baht = new Intl.NumberFormat("th-TH");

function monthKey(date) {
  return date.slice(0, 7);
}

function monthLabel(key) {
  const [year, month] = key.split("-").map(Number);
  return `${monthNames[month - 1]} ${year}`;
}

function formatDate(value) {
  const [year, month, day] = value.split("-").map(Number);
  return new Intl.DateTimeFormat("th-TH", { day: "numeric", month: "short", year: "numeric" })
    .format(new Date(year, month - 1, day));
}

function formatBaht(amount) {
  return `${baht.format(amount)} บาท`;
}

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;",
  })[character]);
}

function renderMonthOptions() {
  const months = [...new Set(expenses.map((expense) => monthKey(expense.date)))].sort().reverse();
  monthFilter.innerHTML = months
    .map((month) => `<option value="${month}">${monthLabel(month)}</option>`)
    .join("");
  monthFilter.value = "2027-01";
}

function renderExpenses() {
  const month = monthFilter.value;
  const category = categoryFilter.value;
  const filtered = expenses
    .filter((expense) => monthKey(expense.date) === month)
    .filter((expense) => category === "all" || expense.category === category)
    .sort((first, second) => second.date.localeCompare(first.date));
  const total = filtered.reduce((sum, expense) => sum + expense.amount, 0);

  rows.innerHTML = filtered.map((expense) => `
    <tr>
      <td>${formatDate(expense.date)}</td>
      <td><span class="category-tag">${escapeHtml(expense.category)}</span></td>
      <td>${escapeHtml(expense.description)}</td>
      <td class="amount-cell">${baht.format(expense.amount)}<span>บาท</span></td>
    </tr>
  `).join("");
  emptyState.hidden = filtered.length !== 0;
  totalAmount.textContent = formatBaht(total);
  tableTotal.textContent = formatBaht(total);
  entryCount.textContent = baht.format(filtered.length);
  selectedCategory.textContent = category === "all" ? "ทุกหมวด" : category;
  summaryPeriod.textContent = monthLabel(month);
  visibleCount.textContent = `${baht.format(filtered.length)} รายการ`;
}

renderMonthOptions();
monthFilter.addEventListener("change", renderExpenses);
categoryFilter.addEventListener("change", renderExpenses);
renderExpenses();
