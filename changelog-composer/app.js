(function () {
  const STORAGE_KEY = "changelog-composer-draft-v1";
  const categories = ["Added", "Changed", "Fixed"];
  const categoryNames = { Added: "Added", Changed: "Changed", Fixed: "Fixed" };
  const defaultDraft = {
    version: "1.2.0",
    date: "2027-01-02",
    entries: [
      { id: "entry-1", category: "Added", description: "ค้นหาด้วยแท็ก" },
      { id: "entry-2", category: "Fixed", description: "แก้วันที่ผิดรูปแบบ" }
    ]
  };
  const versionInput = document.getElementById("version");
  const dateInput = document.getElementById("release-date");
  const entriesElement = document.getElementById("entries");
  const preview = document.getElementById("markdown-preview");
  const filename = document.getElementById("filename");
  const count = document.getElementById("entry-count");
  const saveStatus = document.getElementById("save-status");
  let draft = loadDraft();
  let nextId = Date.now();

  function loadDraft() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (!saved) return defaultDraft;
      const parsed = JSON.parse(saved);
      if (!parsed || typeof parsed.version !== "string" || typeof parsed.date !== "string" || !Array.isArray(parsed.entries)) return defaultDraft;
      return {
        version: parsed.version,
        date: parsed.date,
        entries: parsed.entries.filter(function (entry) {
          return entry && categories.indexOf(entry.category) !== -1 && typeof entry.description === "string";
        }).map(function (entry, index) {
          return { id: String(entry.id || "restored-" + index), category: entry.category, description: entry.description };
        })
      };
    } catch (error) {
      return defaultDraft;
    }
  }

  function validVersion(version) {
    return /^[A-Za-z0-9][A-Za-z0-9.+-]{0,39}$/.test(version.trim());
  }

  function createMarkdown(data) {
    const lines = ["# " + data.version.trim() + " (" + data.date + ")", ""];
    categories.forEach(function (category) {
      const matching = data.entries.filter(function (entry) {
        return entry.category === category && entry.description.trim();
      });
      if (!matching.length) return;
      lines.push("## " + categoryNames[category], "");
      matching.forEach(function (entry) {
        lines.push("- " + entry.description.trim());
      });
      lines.push("");
    });
    return lines.join("\n").trimEnd() + "\n";
  }

  function syncFromInputs() {
    draft.version = versionInput.value;
    draft.date = dateInput.value;
    const valid = validVersion(draft.version);
    versionInput.setAttribute("aria-invalid", valid ? "false" : "true");
    filename.textContent = "CHANGELOG-" + (valid ? draft.version.trim() : "version") + ".md";
    document.getElementById("download").disabled = !valid || !draft.date;
    renderPreview();
    saveDraft();
  }

  function renderEntries() {
    entriesElement.innerHTML = "";
    if (!draft.entries.length) {
      const empty = document.createElement("p");
      empty.className = "empty-list";
      empty.textContent = "ยังไม่มีรายการ · เพิ่มรายการด้านล่าง";
      entriesElement.appendChild(empty);
    }
    draft.entries.forEach(function (entry, index) {
      const row = document.createElement("div");
      row.className = "entry-row";
      row.setAttribute("data-id", entry.id);
      const category = document.createElement("select");
      category.className = "entry-category";
      category.setAttribute("aria-label", "หมวดรายการ " + (index + 1));
      categories.forEach(function (value) {
        const option = document.createElement("option");
        option.value = value;
        option.textContent = value;
        option.selected = value === entry.category;
        category.appendChild(option);
      });
      const description = document.createElement("input");
      description.className = "entry-description";
      description.type = "text";
      description.maxLength = 180;
      description.value = entry.description;
      description.setAttribute("aria-label", "รายละเอียดรายการ " + (index + 1));
      const actions = document.createElement("div");
      actions.className = "row-actions";
      actions.innerHTML = '<button class="icon-button move-up" type="button" aria-label="ย้ายขึ้น" title="ย้ายขึ้น">↑</button><button class="icon-button move-down" type="button" aria-label="ย้ายลง" title="ย้ายลง">↓</button><button class="icon-button delete" type="button" aria-label="ลบรายการ" title="ลบรายการ">×</button>';
      actions.querySelector(".move-up").disabled = index === 0;
      actions.querySelector(".move-down").disabled = index === draft.entries.length - 1;
      row.appendChild(category);
      row.appendChild(description);
      row.appendChild(actions);
      entriesElement.appendChild(row);
    });
    count.textContent = draft.entries.length + " รายการ";
  }

  function renderPreview() {
    const data = { version: draft.version.trim() || "เวอร์ชัน", date: draft.date || "YYYY-MM-DD", entries: draft.entries };
    preview.textContent = createMarkdown(data);
    document.getElementById("download").disabled = !validVersion(draft.version) || !draft.date;
  }

  function saveDraft() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(draft));
      saveStatus.innerHTML = '<span aria-hidden="true">●</span> บันทึกร่างแล้ว · ' + new Date().toLocaleTimeString("th-TH", { hour: "2-digit", minute: "2-digit" });
    } catch (error) {
      saveStatus.textContent = "พื้นที่จัดเก็บไม่พร้อม · ใช้งานได้แต่ร่างจะไม่ถูกเก็บ";
    }
  }

  function moveEntry(entryId, offset) {
    const index = draft.entries.findIndex(function (entry) { return entry.id === entryId; });
    const destination = index + offset;
    if (index < 0 || destination < 0 || destination >= draft.entries.length) return;
    const moved = draft.entries.splice(index, 1)[0];
    draft.entries.splice(destination, 0, moved);
    renderEntries();
    renderPreview();
    saveDraft();
  }

  versionInput.addEventListener("input", syncFromInputs);
  dateInput.addEventListener("change", syncFromInputs);
  entriesElement.addEventListener("input", function (event) {
    const row = event.target.closest(".entry-row");
    if (!row) return;
    const entry = draft.entries.find(function (item) { return item.id === row.getAttribute("data-id"); });
    if (!entry) return;
    if (event.target.classList.contains("entry-description")) entry.description = event.target.value;
    if (event.target.classList.contains("entry-category")) entry.category = event.target.value;
    renderPreview();
    saveDraft();
  });
  entriesElement.addEventListener("click", function (event) {
    const button = event.target.closest("button");
    const row = event.target.closest(".entry-row");
    if (!button || !row) return;
    const id = row.getAttribute("data-id");
    if (button.classList.contains("move-up")) moveEntry(id, -1);
    else if (button.classList.contains("move-down")) moveEntry(id, 1);
    else if (button.classList.contains("delete")) {
      draft.entries = draft.entries.filter(function (entry) { return entry.id !== id; });
      renderEntries();
      renderPreview();
      saveDraft();
    }
  });
  document.getElementById("add-form").addEventListener("submit", function (event) {
    event.preventDefault();
    const description = document.getElementById("new-description");
    const value = description.value.trim();
    if (!value) {
      description.focus();
      return;
    }
    draft.entries.push({
      id: "entry-" + (++nextId),
      category: document.getElementById("new-category").value,
      description: value
    });
    description.value = "";
    renderEntries();
    renderPreview();
    saveDraft();
    description.focus();
  });
  document.getElementById("download").addEventListener("click", function () {
    if (!validVersion(draft.version) || !draft.date) return;
    const blob = new Blob([createMarkdown(draft)], { type: "text/markdown;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "CHANGELOG-" + draft.version.trim() + ".md";
    document.body.appendChild(link);
    link.click();
    link.remove();
    window.setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
  });

  window.ChangelogComposer = { createMarkdown: createMarkdown };
  versionInput.value = draft.version;
  dateInput.value = draft.date;
  renderEntries();
  syncFromInputs();
}());
