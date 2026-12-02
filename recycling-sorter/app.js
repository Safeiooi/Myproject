(function () {
  const bins = [
    { id: "recycle", name: "รีไซเคิล", icon: "♻", hint: "วัสดุสะอาด" },
    { id: "organic", name: "อินทรีย์", icon: "❧", hint: "เศษผักผลไม้" },
    { id: "general", name: "ทั่วไป", icon: "▤", hint: "ของปนเปื้อน" }
  ];
  const items = [
    { name: "ขวดแก้วสะอาด", icon: "🍶", detail: "ล้างสะอาดแล้ว พร้อมนำไปใช้ใหม่", answer: "recycle", explanation: "ขวดแก้วสะอาดเป็นวัสดุรีไซเคิลได้" },
    { name: "เปลือกกล้วย", icon: "🍌", detail: "เศษผลไม้จากครัว", answer: "organic", explanation: "เศษผลไม้เป็นขยะอินทรีย์ นำไปทำปุ๋ยได้" },
    { name: "กระป๋องอะลูมิเนียมสะอาด", icon: "🥫", detail: "กระป๋องเปล่าที่ล้างแล้ว", answer: "recycle", explanation: "กระป๋องอะลูมิเนียมสะอาดรีไซเคิลได้" },
    { name: "ทิชชูใช้แล้ว", icon: "🧻", detail: "กระดาษที่ใช้แล้วและอาจปนเปื้อน", answer: "general", explanation: "ทิชชูใช้แล้วเป็นขยะทั่วไปตามกติกาเกมนี้" }
  ];
  const playArea = document.getElementById("play-area");
  const scoreElement = document.getElementById("score");
  const counter = document.getElementById("item-counter");
  const progress = document.querySelector(".progress-track");
  const progressFill = document.getElementById("progress-fill");
  let index = 0;
  let score = 0;
  let review = [];
  let answered = false;

  function getBin(id) {
    return bins.find(function (bin) { return bin.id === id; });
  }

  function drawItem() {
    const item = items[index];
    answered = false;
    scoreElement.textContent = String(score);
    counter.textContent = "ชิ้นที่ " + (index + 1) + " จาก " + items.length;
    progress.setAttribute("aria-valuenow", String(index));
    progressFill.style.width = (index / items.length * 100) + "%";
    playArea.innerHTML = "";

    const card = document.createElement("article");
    card.className = "item-card";
    card.setAttribute("aria-label", "ขยะชิ้นที่ " + (index + 1));
    card.innerHTML = '<div class="item-art" aria-hidden="true">' + item.icon + '</div>' +
      '<div><p class="item-label">คัดแยกชิ้นที่ ' + (index + 1) + '</p><h3 class="item-name"></h3><p class="item-detail"></p></div>';
    card.querySelector(".item-name").textContent = item.name;
    card.querySelector(".item-detail").textContent = item.detail;
    playArea.appendChild(card);

    const options = document.createElement("div");
    options.className = "bin-options";
    options.setAttribute("role", "group");
    options.setAttribute("aria-label", "เลือกถังขยะ");
    bins.forEach(function (bin) {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "bin-button " + bin.id;
      button.setAttribute("data-bin", bin.id);
      button.innerHTML = '<span class="bin-icon" aria-hidden="true">' + bin.icon + '</span><span><strong></strong><small></small></span>';
      button.querySelector("strong").textContent = bin.name;
      button.querySelector("small").textContent = bin.hint;
      button.addEventListener("click", function () { answer(bin.id); });
      options.appendChild(button);
    });
    playArea.appendChild(options);

    const feedback = document.createElement("div");
    feedback.className = "feedback";
    feedback.id = "answer-feedback";
    feedback.setAttribute("role", "status");
    feedback.setAttribute("aria-live", "polite");
    feedback.hidden = true;
    feedback.innerHTML = '<span class="feedback-mark" aria-hidden="true"></span><div><strong></strong><p></p></div>';
    playArea.appendChild(feedback);

    const actions = document.createElement("div");
    actions.className = "actions";
    actions.innerHTML = '<button class="action-button" id="next-item" type="button" hidden>ชิ้นถัดไป <span aria-hidden="true">→</span></button>';
    actions.querySelector("button").addEventListener("click", next);
    playArea.appendChild(actions);
  }

  function answer(selected) {
    if (answered) return;
    answered = true;
    const item = items[index];
    const correct = selected === item.answer;
    if (correct) score += 1;
    else review.push({ name: item.name, correctBin: item.answer });
    scoreElement.textContent = String(score);
    const feedback = document.getElementById("answer-feedback");
    feedback.hidden = false;
    feedback.classList.toggle("incorrect", !correct);
    feedback.querySelector(".feedback-mark").textContent = correct ? "✓" : "!";
    feedback.querySelector("strong").textContent = correct ? "ถูกต้อง เก่งมาก!" : "ยังไม่ถูก ลองจำกติกาข้อนี้ไว้นะ";
    feedback.querySelector("p").textContent = item.explanation + " ถังที่ถูกคือ " + getBin(item.answer).name + " · คิดคะแนนจากคำตอบครั้งแรกเท่านั้น";
    Array.prototype.forEach.call(document.querySelectorAll(".bin-button"), function (button) { button.disabled = true; });
    const nextButton = document.getElementById("next-item");
    nextButton.hidden = false;
    nextButton.textContent = index === items.length - 1 ? "ดูสรุปรอบนี้" : "ชิ้นถัดไป →";
    nextButton.focus();
  }

  function next() {
    index += 1;
    if (index >= items.length) showSummary();
    else drawItem();
  }

  function showSummary() {
    counter.textContent = "จบรอบแล้ว · 4 จาก 4 ชิ้น";
    progress.setAttribute("aria-valuenow", String(items.length));
    progressFill.style.width = "100%";
    playArea.innerHTML = "";
    const summary = document.createElement("section");
    summary.className = "result-view";
    summary.setAttribute("aria-labelledby", "result-title");
    const banner = document.createElement("div");
    banner.className = "result-banner";
    banner.innerHTML = '<div class="result-icon" aria-hidden="true">🌱</div><h3 id="result-title"></h3><p>ตอบถูกจากคำตอบครั้งแรก</p>';
    banner.querySelector("h3").textContent = score + " / " + items.length + " คะแนน";
    summary.appendChild(banner);
    if (review.length) {
      const heading = document.createElement("h4");
      heading.className = "review-title";
      heading.textContent = "ทบทวนข้อที่ตอบผิด (" + review.length + ")";
      summary.appendChild(heading);
      const list = document.createElement("div");
      list.className = "review-list";
      list.setAttribute("aria-label", "รายการขยะที่ตอบผิด");
      review.forEach(function (entry) {
        const row = document.createElement("div");
        row.className = "review-item";
        const label = document.createElement("div");
        const name = document.createElement("strong");
        name.textContent = entry.name;
        const note = document.createElement("small");
        note.textContent = "คำตอบที่เลือกครั้งแรกไม่ถูกต้อง";
        label.appendChild(name);
        label.appendChild(note);
        const correct = getBin(entry.correctBin);
        const binLabel = document.createElement("span");
        binLabel.className = "review-bin";
        binLabel.textContent = correct.icon + " " + correct.name;
        row.appendChild(label);
        row.appendChild(binLabel);
        list.appendChild(row);
      });
      summary.appendChild(list);
    } else {
      const allCorrect = document.createElement("p");
      allCorrect.className = "all-correct";
      allCorrect.textContent = "ตอบถูกครบทุกชิ้น เยี่ยมมาก!";
      summary.appendChild(allCorrect);
    }
    const actions = document.createElement("div");
    actions.className = "actions";
    actions.innerHTML = '<button class="action-button" type="button">เริ่มรอบใหม่ <span aria-hidden="true">↻</span></button>';
    actions.querySelector("button").addEventListener("click", restart);
    summary.appendChild(actions);
    playArea.appendChild(summary);
  }

  function restart() {
    index = 0;
    score = 0;
    review = [];
    drawItem();
    document.getElementById("game-title").focus();
  }

  drawItem();
}());
