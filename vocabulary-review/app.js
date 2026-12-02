const storageKey = "vocabulary-review-state-v1";
const cards = [
  { id: "cat", word: "猫", reading: "ねこ", meaning: "แมว" },
  { id: "water", word: "水", reading: "みず", meaning: "น้ำ" },
  { id: "thanks", word: "ありがとう", reading: "ありがとう", meaning: "ขอบคุณ" },
  { id: "dog", word: "犬", reading: "いぬ", meaning: "สุนัข" },
  { id: "book", word: "本", reading: "ほん", meaning: "หนังสือ" },
  { id: "fire", word: "火", reading: "ひ", meaning: "ไฟ" },
];

const grid = document.querySelector("#card-grid");
const filter = document.querySelector("#status-filter");
const emptyState = document.querySelector("#empty-state");
const knownCount = document.querySelector("#known-count");
const pendingCount = document.querySelector("#pending-count");
const totalCount = document.querySelector("#total-count");
const knownProgress = document.querySelector("#known-progress");
const toast = document.querySelector("#toast");
const revealed = new Set();
let toastTimer;

function initialState() {
  return Object.fromEntries(cards.map((card) => [card.id, "pending"]));
}

function loadState() {
  const saved = localStorage.getItem(storageKey);
  if (!saved) return initialState();

  const parsed = JSON.parse(saved);
  if (!parsed || typeof parsed !== "object" || cards.some((card) => !["pending", "known"].includes(parsed[card.id]))) {
    localStorage.removeItem(storageKey);
    return initialState();
  }
  return Object.fromEntries(cards.map((card) => [card.id, parsed[card.id]]));
}

let state = loadState();

function showToast(message) {
  toast.textContent = message;
  toast.hidden = false;
  window.clearTimeout(toastTimer);
  toastTimer = window.setTimeout(() => { toast.hidden = true; }, 2500);
}

function render() {
  const known = Object.values(state).filter((status) => status === "known").length;
  const pending = cards.length - known;
  knownCount.textContent = String(known);
  pendingCount.textContent = String(pending);
  totalCount.textContent = String(cards.length);
  knownProgress.style.width = `${(known / cards.length) * 100}%`;

  const visibleCards = cards.filter((card) => filter.value === "all" || state[card.id] === filter.value);
  grid.innerHTML = visibleCards.map((card) => {
    const isKnown = state[card.id] === "known";
    const isRevealed = revealed.has(card.id);
    return `
      <article class="flashcard ${isKnown ? "known" : ""}" data-card-id="${card.id}">
        <button class="card-face" type="button" data-flip-id="${card.id}" aria-expanded="${isRevealed}" aria-label="${isRevealed ? "ซ่อนความหมาย" : "พลิกดูความหมาย"} ${card.word}">
          <span class="japanese-word" lang="ja">${card.word}</span>
          <span class="word-reading" lang="ja">${card.reading}</span>
          ${isRevealed ? `<span class="card-meaning">${card.meaning}</span>` : '<span class="card-prompt">แตะเพื่อดูความหมาย</span>'}
          <span class="status-pill">${isKnown ? "จำได้" : "รอทบทวน"}</span>
        </button>
        ${isRevealed ? `
          <div class="card-actions">
            <button type="button" data-status-id="${card.id}" data-status="known" class="known-button">จำได้</button>
            <button type="button" data-status-id="${card.id}" data-status="pending">ฝึกอีกครั้ง</button>
          </div>
        ` : ""}
      </article>
    `;
  }).join("");
  emptyState.hidden = visibleCards.length > 0;
}

grid.addEventListener("click", (event) => {
  const flipButton = event.target.closest("[data-flip-id]");
  if (flipButton) {
    const id = flipButton.dataset.flipId;
    if (revealed.has(id)) revealed.delete(id);
    else revealed.add(id);
    render();
    grid.querySelector(`[data-flip-id="${id}"]`).focus();
    return;
  }

  const statusButton = event.target.closest("[data-status-id]");
  if (!statusButton) return;
  const { status, statusId } = statusButton.dataset;
  const nextState = { ...state, [statusId]: status };
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextState));
  } catch (error) {
    showToast("บันทึกสถานะไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์");
    return;
  }

  state = nextState;
  render();
  showToast(status === "known" ? "บันทึกว่า “จำได้” แล้ว" : "บัตรนี้อยู่ในรายการรอทบทวน");
});

filter.addEventListener("change", render);
render();
