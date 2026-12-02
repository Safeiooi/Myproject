(() => {
  "use strict";

  const STORAGE_KEY = "parts-inventory-state-v1";
  const seedItems = [
    { id: "CB-12", name: "สาย USB-C", location: "B2", quantity: 8, reorderPoint: 5, unit: "เส้น" },
    { id: "HD-04", name: "สาย HDMI", location: "A1", quantity: 6, reorderPoint: 2, unit: "เส้น" },
    { id: "BT-08", name: "ถ่าน AA", location: "C3", quantity: 12, reorderPoint: 4, unit: "ก้อน" }
  ];
  const elements = {
    itemCount: document.getElementById("item-count"),
    unitCount: document.getElementById("unit-count"),
    restockCount: document.getElementById("restock-count"),
    visibleCount: document.getElementById("visible-count"),
    body: document.getElementById("inventory-body"),
    empty: document.getElementById("empty-state"),
    search: document.getElementById("search-input"),
    filter: document.getElementById("status-filter"),
    activity: document.getElementById("activity-list"),
    dialog: document.getElementById("withdraw-dialog"),
    form: document.getElementById("withdraw-form"),
    selectedPart: document.getElementById("selected-part"),
    quantity: document.getElementById("withdraw-quantity"),
    quantityUnit: document.getElementById("quantity-unit"),
    quantityError: document.getElementById("quantity-error"),
    note: document.getElementById("withdraw-note"),
    toast: document.getElementById("toast")
  };
  let toastTimer;
  let selectedItemId = null;
  let state = loadState();

  function initialState() {
    return {
      items: seedItems.map(item => ({ ...item })),
      activity: []
    };
  }

  function loadState() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved === null) {
        const fresh = initialState();
        localStorage.setItem(STORAGE_KEY, JSON.stringify(fresh));
        return fresh;
      }

      const parsed = JSON.parse(saved);
      if (!parsed || !Array.isArray(parsed.items) || !Array.isArray(parsed.activity) ||
          parsed.items.length !== seedItems.length ||
          parsed.items.some(item => {
            const original = seedItems.find(seed => seed.id === item.id);
            return !original || item.name !== original.name || item.location !== original.location ||
              !Number.isInteger(item.quantity) || item.quantity < 0 ||
              item.reorderPoint !== original.reorderPoint || item.unit !== original.unit;
          }) ||
          parsed.activity.some(entry => !entry || typeof entry.id !== "string" ||
            typeof entry.itemId !== "string" || !Number.isInteger(entry.quantity) ||
            entry.quantity < 1 || typeof entry.at !== "string")) {
        throw new Error("Saved inventory data is invalid.");
      }
      return parsed;
    } catch (error) {
      console.error("Could not load inventory from localStorage.", error);
      showToast("อ่านข้อมูลที่บันทึกไว้ไม่ได้ กำลังแสดงข้อมูลตัวอย่าง");
      return initialState();
    }
  }

  function saveState() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
      return true;
    } catch (error) {
      console.error("Could not save inventory to localStorage.", error);
      showToast("บันทึกข้อมูลไม่สำเร็จ กรุณาตรวจสอบพื้นที่จัดเก็บของเบราว์เซอร์");
      return false;
    }
  }

  function escapeHtml(value) {
    return String(value).replace(/[&<>"']/g, character => ({
      "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
    })[character]);
  }

  function isRestock(item) {
    return item.quantity <= item.reorderPoint;
  }

  function dateTime(value) {
    const parsed = new Date(value);
    if (Number.isNaN(parsed.getTime())) return "ไม่ระบุเวลา";
    return new Intl.DateTimeFormat("th-TH", {
      day: "numeric", month: "short", hour: "2-digit", minute: "2-digit"
    }).format(parsed);
  }

  function render() {
    renderSummary();
    renderInventory();
    renderActivity();
  }

  function renderSummary() {
    elements.itemCount.textContent = state.items.length;
    elements.unitCount.textContent = state.items.reduce((sum, item) => sum + item.quantity, 0);
    elements.restockCount.textContent = state.items.filter(isRestock).length;
  }

  function renderInventory() {
    const query = elements.search.value.trim().toLocaleLowerCase("th");
    const selectedStatus = elements.filter.value;
    const items = state.items.filter(item => {
      const matchesQuery = !query || [item.id, item.name, item.location]
        .some(value => value.toLocaleLowerCase("th").includes(query));
      const matchesStatus = selectedStatus === "all" ||
        (selectedStatus === "restock" ? isRestock(item) : !isRestock(item));
      return matchesQuery && matchesStatus;
    });

    elements.visibleCount.textContent = `${items.length} จาก ${state.items.length} รายการ`;
    elements.empty.hidden = items.length > 0;
    elements.body.innerHTML = items.map(item => {
      const restock = isRestock(item);
      return `<tr data-item-id="${escapeHtml(item.id)}">
        <td>
          <div class="part-ident">
            <span class="part-icon" aria-hidden="true"><svg class="icon"><use href="#icon-box"/></svg></span>
            <span class="part-name"><strong>${escapeHtml(item.name)}</strong><span>${escapeHtml(item.id)}</span></span>
          </div>
        </td>
        <td><span class="location">${escapeHtml(item.location)}</span></td>
        <td><span class="quantity">${item.quantity}<small> ${escapeHtml(item.unit)}</small></span></td>
        <td><span class="reorder">${item.reorderPoint}<small> ${escapeHtml(item.unit)}</small></span></td>
        <td><span class="stock-badge ${restock ? "stock-restock" : "stock-ready"}">${restock ? "ต้องเติม" : "พร้อมใช้"}</span></td>
        <td><button class="withdraw-button" type="button" data-withdraw-id="${escapeHtml(item.id)}" ${item.quantity === 0 ? "disabled" : ""} aria-label="เบิก${escapeHtml(item.name)} รหัส ${escapeHtml(item.id)} คงเหลือ ${item.quantity} ${escapeHtml(item.unit)}">
          <svg class="icon" aria-hidden="true"><use href="#icon-minus"/></svg> เบิก
        </button></td>
      </tr>`;
    }).join("");
  }

  function renderActivity() {
    const entries = [...state.activity].sort((a, b) => new Date(b.at) - new Date(a.at)).slice(0, 5);
    if (!entries.length) {
      elements.activity.innerHTML = '<div class="activity-empty">ประวัติการเบิกจะปรากฏที่นี่</div>';
      return;
    }
    elements.activity.innerHTML = entries.map(entry => {
      const item = state.items.find(candidate => candidate.id === entry.itemId);
      return `<article class="activity-row">
        <span class="activity-mark" aria-hidden="true">−</span>
        <div class="activity-copy">
          <strong>เบิก${escapeHtml(item ? item.name : "อะไหล่")} · ${escapeHtml(entry.itemId)}${entry.note ? ` · ${escapeHtml(entry.note)}` : ""}</strong>
          <span>ชั้น ${escapeHtml(item ? item.location : "-")} · ${escapeHtml(dateTime(entry.at))}</span>
        </div>
        <span class="activity-quantity">−${entry.quantity} ${escapeHtml(item ? item.unit : "ชิ้น")}</span>
      </article>`;
    }).join("");
  }

  function showToast(message) {
    elements.toast.textContent = message;
    elements.toast.hidden = false;
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(() => { elements.toast.hidden = true; }, 2800);
  }

  function openWithdrawDialog(itemId) {
    const item = state.items.find(candidate => candidate.id === itemId);
    if (!item || item.quantity <= 0) return;
    selectedItemId = itemId;
    elements.form.reset();
    elements.quantity.min = "1";
    elements.quantity.max = String(item.quantity);
    elements.quantity.value = "1";
    elements.quantityUnit.textContent = item.unit;
    elements.quantityError.textContent = "";
    elements.selectedPart.textContent =
      `${item.name} · รหัส ${item.id} · ชั้น ${item.location} · คงเหลือ ${item.quantity} ${item.unit}`;
    elements.dialog.showModal();
    elements.quantity.focus();
    elements.quantity.select();
  }

  function withdraw(itemId, amount, note) {
    const item = state.items.find(candidate => candidate.id === itemId);
    if (!item || !Number.isInteger(amount) || amount < 1 || amount > item.quantity) {
      elements.quantityError.textContent = "จำนวนที่เบิกต้องไม่น้อยกว่า 1 และไม่เกินยอดคงเหลือ";
      elements.quantity.focus();
      return false;
    }
    const previousQuantity = item.quantity;
    const entry = {
      id: `pick-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
      itemId,
      quantity: amount,
      note,
      at: new Date().toISOString()
    };
    item.quantity -= amount;
    state.activity.push(entry);
    if (!saveState()) {
      item.quantity = previousQuantity;
      state.activity.pop();
      return false;
    }
    render();
    showToast(`เบิก${item.name} ${amount} ${item.unit}แล้ว`);
    return true;
  }

  elements.body.addEventListener("click", event => {
    const button = event.target.closest("[data-withdraw-id]");
    if (button && !button.disabled) openWithdrawDialog(button.dataset.withdrawId);
  });
  elements.search.addEventListener("input", renderInventory);
  elements.filter.addEventListener("change", renderInventory);
  elements.form.addEventListener("submit", event => {
    event.preventDefault();
    const amount = Number(elements.quantity.value);
    const selectedItem = state.items.find(item => item.id === selectedItemId);
    if (!selectedItem || !Number.isInteger(amount) || amount < 1 || amount > selectedItem.quantity) {
      elements.quantityError.textContent = "จำนวนที่เบิกต้องไม่น้อยกว่า 1 และไม่เกินยอดคงเหลือ";
      elements.quantity.focus();
      return;
    }
    if (withdraw(selectedItemId, amount, elements.note.value.trim())) {
      elements.dialog.close();
    }
  });
  elements.quantity.addEventListener("input", () => { elements.quantityError.textContent = ""; });
  document.getElementById("close-dialog").addEventListener("click", () => elements.dialog.close());
  document.getElementById("cancel-dialog").addEventListener("click", () => elements.dialog.close());
  elements.dialog.addEventListener("click", event => {
    if (event.target === elements.dialog) elements.dialog.close();
  });

  render();
})();
