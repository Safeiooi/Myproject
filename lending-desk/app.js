(() => {
  "use strict";

  const STORAGE_KEY = "lending-desk-state-v1";
  const seedState = {
    items: [
      { id: "camera", name: "กล้องถ่ายรูป", category: "CAMERA", total: 2, available: 2, reorderAt: 0 },
      { id: "tripod", name: "ขาตั้งกล้อง", category: "TRIPOD", total: 3, available: 3, reorderAt: 0 },
      { id: "mic", name: "ไมค์ไร้สาย", category: "AUDIO", total: 1, available: 1, reorderAt: 0 }
    ],
    loans: [],
    history: []
  };
  const elements = {
    available: document.getElementById("available-count"),
    borrowed: document.getElementById("borrowed-count"),
    overdue: document.getElementById("overdue-count"),
    inventory: document.getElementById("equipment-grid"),
    activeLoans: document.getElementById("active-loans"),
    activeLoanCount: document.getElementById("active-loan-count"),
    history: document.getElementById("history-list"),
    dialog: document.getElementById("borrow-dialog"),
    form: document.getElementById("borrow-form"),
    title: document.getElementById("dialog-title"),
    itemName: document.getElementById("dialog-item-name"),
    borrower: document.getElementById("borrower-name"),
    dueDate: document.getElementById("due-date"),
    borrowerError: document.getElementById("borrower-error"),
    toast: document.getElementById("toast")
  };
  let selectedItemId = null;
  let toastTimer;
  let state = loadState();

  function cloneSeedState() {
    return JSON.parse(JSON.stringify(seedState));
  }

  function loadState() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved === null) {
        const initial = cloneSeedState();
        localStorage.setItem(STORAGE_KEY, JSON.stringify(initial));
        return initial;
      }

      const parsed = JSON.parse(saved);
      if (!parsed || !Array.isArray(parsed.items) || !Array.isArray(parsed.loans) ||
          !Array.isArray(parsed.history) || parsed.items.length !== seedState.items.length ||
          parsed.items.some(item => !item || typeof item.id !== "string" ||
            !Number.isInteger(item.total) || !Number.isInteger(item.available) ||
            item.available < 0 || item.available > item.total) ||
          parsed.loans.some(loan => !loan || typeof loan.id !== "string" ||
            typeof loan.itemId !== "string" || typeof loan.borrower !== "string" ||
            typeof loan.borrowedAt !== "string" ||
            (loan.returnedAt !== null && typeof loan.returnedAt !== "string")) ||
          parsed.history.some(entry => !entry || typeof entry.id !== "string" ||
            !["borrow", "return"].includes(entry.action) || typeof entry.at !== "string")) {
        throw new Error("Saved lending desk data is invalid.");
      }

      for (const item of parsed.items) {
        const activeLoans = parsed.loans.filter(loan => loan.itemId === item.id && !loan.returnedAt).length;
        if (item.available + activeLoans !== item.total) {
          throw new Error("Saved item counts do not match active loans.");
        }
      }
      return parsed;
    } catch (error) {
      console.error("Could not load lending desk data from localStorage.", error);
      showToast("อ่านข้อมูลที่บันทึกไว้ไม่ได้ กำลังแสดงข้อมูลตัวอย่าง");
      return cloneSeedState();
    }
  }

  function saveState() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
      return true;
    } catch (error) {
      console.error("Could not save lending desk data to localStorage.", error);
      showToast("บันทึกข้อมูลไม่สำเร็จ กรุณาตรวจสอบพื้นที่จัดเก็บของเบราว์เซอร์");
      return false;
    }
  }

  function escapeHtml(value) {
    return String(value).replace(/[&<>"']/g, character => ({
      "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
    })[character]);
  }

  function localDate(value) {
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return "ไม่ระบุวันที่";
    return new Intl.DateTimeFormat("th-TH", { day: "numeric", month: "short", year: "2-digit" }).format(date);
  }

  function localDateTime(value) {
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return "ไม่ระบุเวลา";
    return new Intl.DateTimeFormat("th-TH", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" }).format(date);
  }

  function dateInputValue(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0");
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  }

  function addDays(date, days) {
    const result = new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }

  function itemFor(id) {
    return state.items.find(item => item.id === id);
  }

  function isOverdue(loan) {
    return !loan.returnedAt && loan.dueAt && new Date(loan.dueAt).getTime() < new Date().setHours(0, 0, 0, 0);
  }

  function render() {
    renderSummary();
    renderInventory();
    renderActiveLoans();
    renderHistory();
  }

  function renderSummary() {
    const availableCount = state.items.reduce((sum, item) => sum + item.available, 0);
    const activeLoans = state.loans.filter(loan => !loan.returnedAt);
    const overdueCount = activeLoans.filter(isOverdue).length;
    elements.available.textContent = availableCount;
    elements.borrowed.textContent = activeLoans.length;
    elements.overdue.textContent = overdueCount;
  }

  function renderInventory() {
    for (const item of state.items) {
      const card = elements.inventory.querySelector(`[data-item-id="${item.id}"]`);
      if (!card) continue;
      const isRestock = item.available <= item.reorderAt;
      card.setAttribute("aria-busy", "false");
      const status = card.querySelector(".stock-status");
      status.className = `stock-status ${isRestock ? "status-restock" : "status-ready"}`;
      status.textContent = isRestock ? "ต้องเติม" : "พร้อมยืม";
      card.querySelector(".stock-row strong").innerHTML =
        `${item.available}<small> / ${item.total} ชิ้น</small>`;
      const button = card.querySelector(".borrow-button");
      button.disabled = item.available <= 0;
      button.setAttribute("aria-label", item.available > 0
        ? `ยืม${item.name} 1 ชิ้น คงเหลือ ${item.available} ชิ้น`
        : `${item.name}หมด กรุณาเติมสต็อก`);
      button.innerHTML = item.available > 0
        ? `<svg class="icon button-plus" aria-hidden="true"><use href="#icon-plus"/></svg> ยืม 1 ชิ้น`
        : "ครบแล้ว · ต้องเติม";
    }
  }

  function renderActiveLoans() {
    const loans = state.loans.filter(loan => !loan.returnedAt)
      .sort((a, b) => new Date(a.dueAt) - new Date(b.dueAt));
    elements.activeLoanCount.textContent = `${loans.length} รายการ`;
    if (!loans.length) {
      elements.activeLoans.innerHTML = '<div class="empty-note">ทุกชิ้นกลับมาอยู่บนชั้นแล้ว พร้อมเริ่มยืมรายการแรก</div>';
      return;
    }

    elements.activeLoans.innerHTML = loans.map(loan => {
      const item = itemFor(loan.itemId);
      const overdue = isOverdue(loan);
      return `<article class="loan-row ${overdue ? "overdue" : ""}">
        <div class="loan-person">
          <span class="avatar" aria-hidden="true">${escapeHtml(loan.borrower.slice(0, 1))}</span>
          <div class="loan-copy">
            <strong>${escapeHtml(item ? item.name : "อุปกรณ์")} · ${escapeHtml(loan.borrower)}</strong>
            <span>${overdue ? "เกินกำหนดคืน" : "กำหนดคืน"} ${escapeHtml(localDate(loan.dueAt))}</span>
          </div>
        </div>
        <button class="return-button" type="button" data-return-id="${escapeHtml(loan.id)}" aria-label="คืน${escapeHtml(item ? item.name : "อุปกรณ์")} จาก ${escapeHtml(loan.borrower)}">
          <svg class="icon" aria-hidden="true"><use href="#icon-return"/></svg> คืนของ
        </button>
      </article>`;
    }).join("");
  }

  function renderHistory() {
    const entries = [...state.history].sort((a, b) => new Date(b.at) - new Date(a.at)).slice(0, 5);
    if (!entries.length) {
      elements.history.innerHTML = '<div class="empty-note">ประวัติจะปรากฏที่นี่เมื่อมีการยืมหรือคืน</div>';
      return;
    }

    elements.history.innerHTML = entries.map(entry => {
      const item = itemFor(entry.itemId);
      const isReturn = entry.action === "return";
      return `<article class="history-row ${isReturn ? "is-return" : ""}">
        <span class="history-mark" aria-hidden="true">${isReturn ? "↩" : "↗"}</span>
        <div class="history-copy">
          <strong>${isReturn ? "คืน" : "ยืม"}${escapeHtml(item ? item.name : "อุปกรณ์")} · ${escapeHtml(entry.borrower)}</strong>
          <span>${escapeHtml(localDateTime(entry.at))}</span>
        </div>
      </article>`;
    }).join("");
  }

  function showToast(message) {
    elements.toast.textContent = message;
    elements.toast.hidden = false;
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(() => { elements.toast.hidden = true; }, 2800);
  }

  function openBorrowDialog(itemId) {
    const item = itemFor(itemId);
    if (!item || item.available <= 0) {
      showToast("อุปกรณ์ชิ้นนี้ถูกยืมหมดแล้ว");
      render();
      return;
    }

    selectedItemId = itemId;
    elements.title.textContent = "ยืมอุปกรณ์";
    elements.itemName.textContent = `${item.name} · คงเหลือ ${item.available} จาก ${item.total} ชิ้น`;
    elements.form.reset();
    elements.borrowerError.textContent = "";
    elements.dueDate.value = dateInputValue(addDays(new Date(), 7));
    elements.dueDate.min = dateInputValue(new Date());
    elements.dialog.showModal();
    elements.borrower.focus();
  }

  function borrowItem(itemId, borrower, dueDate) {
    const item = itemFor(itemId);
    if (!item || item.available <= 0) {
      showToast("อุปกรณ์ชิ้นนี้ถูกยืมหมดแล้ว");
      render();
      return false;
    }
    const now = new Date().toISOString();
    const loan = {
      id: `loan-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
      itemId,
      borrower,
      borrowedAt: now,
      dueAt: new Date(`${dueDate}T23:59:59`).toISOString(),
      returnedAt: null
    };
    const historyEntry = {
      id: `history-${loan.id}`,
      loanId: loan.id,
      itemId,
      borrower,
      action: "borrow",
      at: now
    };
    item.available -= 1;
    state.loans.push(loan);
    state.history.push(historyEntry);
    if (!saveState()) {
      item.available += 1;
      state.loans.pop();
      state.history.pop();
      return false;
    }
    render();
    showToast(`บันทึกยืม${item.name}แล้ว`);
    return true;
  }

  function returnLoan(loanId) {
    const loan = state.loans.find(entry => entry.id === loanId && !entry.returnedAt);
    if (!loan) return;
    const item = itemFor(loan.itemId);
    if (!item || item.available >= item.total) {
      showToast("คืนอุปกรณ์ไม่สำเร็จ จำนวนคงเหลือไม่ถูกต้อง");
      return;
    }
    const now = new Date().toISOString();
    loan.returnedAt = now;
    item.available += 1;
    const historyEntry = {
      id: `history-return-${loan.id}`,
      loanId: loan.id,
      itemId: loan.itemId,
      borrower: loan.borrower,
      action: "return",
      at: now
    };
    state.history.push(historyEntry);
    if (!saveState()) {
      loan.returnedAt = null;
      item.available -= 1;
      state.history.pop();
      return;
    }
    render();
    showToast(`รับคืน${item.name}แล้ว`);
  }

  elements.inventory.addEventListener("click", event => {
    const button = event.target.closest("[data-item-id] .borrow-button");
    if (!button || button.disabled) return;
    const card = button.closest("[data-item-id]");
    openBorrowDialog(card.dataset.itemId);
  });
  elements.activeLoans.addEventListener("click", event => {
    const button = event.target.closest("[data-return-id]");
    if (button) returnLoan(button.dataset.returnId);
  });
  elements.form.addEventListener("submit", event => {
    event.preventDefault();
    const borrower = elements.borrower.value.trim();
    if (!borrower) {
      elements.borrowerError.textContent = "กรุณากรอกชื่อผู้ยืม";
      elements.borrower.focus();
      return;
    }
    if (!elements.dueDate.value) {
      elements.dueDate.focus();
      return;
    }
    if (borrowItem(selectedItemId, borrower, elements.dueDate.value)) {
      elements.dialog.close();
    }
  });
  elements.borrower.addEventListener("input", () => { elements.borrowerError.textContent = ""; });
  document.getElementById("close-dialog").addEventListener("click", () => elements.dialog.close());
  document.getElementById("cancel-dialog").addEventListener("click", () => elements.dialog.close());
  elements.dialog.addEventListener("click", event => {
    if (event.target === elements.dialog) elements.dialog.close();
  });

  render();
})();
