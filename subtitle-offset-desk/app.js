(function () {
  "use strict";
  const $ = (selector) => document.querySelector(selector);
  const sample = "1\n00:00:01,000 --> 00:00:02,500\nเปิดฉาก\n\n2\n00:00:03,100 --> 00:00:04,000\nจบฉาก";
  const input = $("#subtitle-text");
  const offset = $("#offset-input");
  const status = $("#status");
  const cuesList = $("#cue-list");
  const count = $("#cue-count");
  const download = $("#download-button");
  const escapeHtml = (value) => value.replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[char]));
  let latest = SubtitleCore.retime(input.value, Number(offset.value));

  function show() {
    const milliseconds = Math.trunc(Number(offset.value));
    latest = SubtitleCore.retime(input.value, Number.isFinite(milliseconds) ? milliseconds : 0);
    const cues = latest.cues;
    count.textContent = `${cues.length} คิว`;
    status.textContent = latest.error;
    status.classList.toggle("error", Boolean(latest.error));
    download.disabled = Boolean(latest.error) || cues.length === 0;
    $("#empty-state").hidden = cues.length > 0;
    cuesList.innerHTML = cues.map((cue) => {
      const start = cue.start.value + (Number.isFinite(milliseconds) ? milliseconds : 0);
      const end = cue.end.value + (Number.isFinite(milliseconds) ? milliseconds : 0);
      return `<article class="cue-row">
        <div class="cue-main"><span class="cue-number">${escapeHtml(cue.number)}</span><div class="cue-copy"><small>SUBTITLE</small><strong>${escapeHtml(cue.text || "—")}</strong></div></div>
        <div class="time-pair"><span class="time-start">${toDisplay(cue.start.value, cue, "start")}</span><span class="time-end">${toDisplay(cue.end.value, cue, "end")}</span></div>
        <span class="arrow" aria-hidden="true">→</span>
        <div class="time-pair"><span class="time-start">${start < 0 ? "— — —" : toDisplay(start, cue, "start")}</span><span class="time-end">${end < 0 ? "— — —" : toDisplay(end, cue, "end")}</span></div>
      </article>`;
    }).join("");
  }

  function toDisplay(value, cue, edge) {
    const width = edge === "start" ? cue.start.hoursWidth : cue.end.hoursWidth;
    const separator = edge === "start" ? cue.start.separator : cue.end.separator;
    const hours = Math.floor(value / 3600000);
    const rest = value % 3600000;
    return `${String(hours).padStart(width, "0")}:${String(Math.floor(rest / 60000)).padStart(2, "0")}:${String(Math.floor(rest % 60000 / 1000)).padStart(2, "0")}${separator}${String(rest % 1000).padStart(3, "0")}`;
  }

  input.addEventListener("input", show);
  offset.addEventListener("input", show);
  $("#reset-button").addEventListener("click", () => {
    input.value = sample;
    offset.value = "250";
    $("#file-name").textContent = "ตัวอย่าง SRT · 2 คิว";
    show();
  });
  $("#file-input").addEventListener("change", (event) => {
    const file = event.target.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      input.value = String(reader.result).replace(/^\uFEFF/, "");
      $("#file-name").textContent = file.name;
      show();
    };
    reader.onerror = () => {
      status.textContent = "อ่านไฟล์ไม่สำเร็จ ลองเลือกไฟล์ .srt อีกครั้ง";
      status.classList.add("error");
    };
    reader.readAsText(file, "UTF-8");
  });
  input.addEventListener("dragover", (event) => event.preventDefault());
  input.addEventListener("drop", (event) => {
    event.preventDefault();
    const file = event.dataTransfer.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      input.value = String(reader.result).replace(/^\uFEFF/, "");
      $("#file-name").textContent = file.name;
      show();
    };
    reader.readAsText(file, "UTF-8");
  });
  download.addEventListener("click", () => {
    if (download.disabled) return;
    const blob = new Blob([latest.output], { type: "text/plain;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "retimed.srt";
    link.click();
    URL.revokeObjectURL(url);
  });
  $("#file-name").textContent = "ตัวอย่าง SRT · 2 คิว";
  show();
})();
