const storageKey = "workshop-poll-state-v1";
const initialState = {
  topics: { photo: 3, drawing: 2 },
  votedTopic: null,
};

const topicLabels = { photo: "ถ่ายภาพ", drawing: "วาดเส้น" };
const form = document.querySelector("#poll-form");
const choices = document.querySelector("#choices");
const voteButton = document.querySelector("#vote-button");
const voteStatus = document.querySelector("#vote-status");
const totalVotes = document.querySelector("#total-votes");
const resultList = document.querySelector("#result-list");
const resultsCaption = document.querySelector("#results-caption");

function isValidState(value) {
  return value
    && value.topics
    && Number.isInteger(value.topics.photo)
    && value.topics.photo >= 0
    && Number.isInteger(value.topics.drawing)
    && value.topics.drawing >= 0
    && (value.votedTopic === null || Object.hasOwn(topicLabels, value.votedTopic));
}

function loadState() {
  const saved = localStorage.getItem(storageKey);
  if (!saved) return structuredClone(initialState);

  const parsed = JSON.parse(saved);
  if (!isValidState(parsed)) {
    localStorage.removeItem(storageKey);
    return structuredClone(initialState);
  }
  return parsed;
}

let state = loadState();

function totalCount() {
  return Object.values(state.topics).reduce((sum, votes) => sum + votes, 0);
}

function renderResults() {
  const total = totalCount();
  totalVotes.textContent = String(total);
  resultList.innerHTML = Object.entries(topicLabels).map(([id, label]) => {
    const votes = state.topics[id];
    const percentage = total === 0 ? 0 : (votes / total) * 100;
    return `
      <div class="result-row">
        <span class="result-name">${label}</span>
        <div class="result-track" role="meter" aria-label="${label} ${votes} เสียง" aria-valuemin="0" aria-valuemax="${total}" aria-valuenow="${votes}">
          <div class="result-bar" style="width: ${percentage}%"></div>
        </div>
        <span class="result-votes">${votes}</span>
      </div>
    `;
  }).join("");

  resultsCaption.textContent = state.topics.photo === state.topics.drawing ? "คะแนนเสมอกัน" : "กำลังรับคะแนน";
  choices.querySelectorAll('input[name="topic"]').forEach((input) => {
    input.checked = state.votedTopic === input.value;
    input.disabled = state.votedTopic !== null;
  });
  voteButton.disabled = state.votedTopic !== null;
  if (state.votedTopic !== null) {
    voteStatus.textContent = "คุณโหวตแล้ว";
    voteStatus.className = "vote-status success";
    voteButton.querySelector("span:first-child").textContent = "ส่งเสียงแล้ว";
  }
}

form.addEventListener("submit", (event) => {
  event.preventDefault();
  if (state.votedTopic !== null) return;

  const selected = form.querySelector('input[name="topic"]:checked');
  if (!selected) {
    voteStatus.textContent = "เลือกหัวข้อก่อนยืนยันโหวต";
    voteStatus.className = "vote-status error";
    return;
  }

  const nextState = {
    topics: { ...state.topics, [selected.value]: state.topics[selected.value] + 1 },
    votedTopic: selected.value,
  };
  try {
    localStorage.setItem(storageKey, JSON.stringify(nextState));
  } catch (error) {
    voteStatus.textContent = "บันทึกผลโหวตไม่ได้ กรุณาตรวจการตั้งค่าพื้นที่จัดเก็บของเบราว์เซอร์";
    voteStatus.className = "vote-status error";
    return;
  }

  state = nextState;
  renderResults();
});

renderResults();
