(function () {
  "use strict";
  const input = document.getElementById("chords-input");
  const slider = document.getElementById("transpose-slider");
  const results = document.getElementById("chord-results");
  const copy = document.getElementById("copy-button");
  const unsupportedMessage = document.getElementById("unsupported-message");
  const escapeHtml = (value) => value.replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[char]));
  let copyText = "";

  function render() {
    const shift = Number(slider.value);
    const { results: chords, unsupported } = ChordCore.transpose(input.value, shift);
    const signed = shift > 0 ? `+${shift}` : String(shift);
    document.getElementById("step-value").textContent = signed;
    document.getElementById("chord-count").textContent = `${chords.length} คอร์ด`;
    document.getElementById("result-summary").textContent = `${signed} ครึ่งเสียง · คำนวณจากชุดต้นฉบับ`;
    results.innerHTML = chords.map((chord) => `<div class="chord-row${chord.supported ? "" : " unsupported-row"}" role="row">
      <span class="chord-original" role="cell">${escapeHtml(chord.original)}</span><span class="row-arrow" aria-hidden="true">→</span>
      <span class="${chord.supported ? "chord-transposed" : "unsupported-output"}" role="cell">${chord.supported ? escapeHtml(chord.transposed) : "ไม่รองรับ"}</span>
    </div>`).join("");
    unsupportedMessage.hidden = unsupported.length === 0;
    unsupportedMessage.textContent = unsupported.length ? `ยังไม่รองรับ: ${unsupported.join(", ")} · รองรับเฉพาะคอร์ด Major และ minor (m)` : "";
    copyText = chords.filter((chord) => chord.supported).map((chord) => chord.transposed).join(" ");
    copy.disabled = !chords.length || unsupported.length > 0;
  }

  input.addEventListener("input", render);
  slider.addEventListener("input", render);
  copy.addEventListener("click", async () => {
    if (copy.disabled) return;
    try {
      await navigator.clipboard.writeText(copyText);
      copy.innerHTML = "คัดลอกแล้ว <span aria-hidden=\"true\">✓</span>";
      window.setTimeout(() => { copy.innerHTML = "คัดลอกผลลัพธ์ <span aria-hidden=\"true\">↗</span>"; }, 1500);
    } catch (error) {
      const temporary = document.createElement("textarea");
      temporary.value = copyText;
      temporary.setAttribute("readonly", "");
      temporary.style.position = "fixed";
      temporary.style.opacity = "0";
      document.body.appendChild(temporary);
      temporary.select();
      const copied = document.execCommand("copy");
      temporary.remove();
      if (copied) {
        copy.innerHTML = "คัดลอกแล้ว <span aria-hidden=\"true\">✓</span>";
        window.setTimeout(() => { copy.innerHTML = "คัดลอกผลลัพธ์ <span aria-hidden=\"true\">↗</span>"; }, 1500);
      } else {
        copy.innerHTML = "คัดลอกไม่สำเร็จ <span aria-hidden=\"true\">!</span>";
      }
    }
  });
  render();
})();
