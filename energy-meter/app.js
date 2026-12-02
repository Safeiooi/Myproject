const readings = {
  A: { name: "โซน A", detail: "ห้องประชุม", weeks: [120, 90] },
  B: { name: "โซน B", detail: "ห้องทำงาน", weeks: [80, 84] },
  C: { name: "โซน C", detail: "พื้นที่ส่วนกลาง", weeks: [56, 42] },
};

const zoneSelect = document.querySelector("#zone-select");
const zoneTitle = document.querySelector("#zone-title");
const chart = document.querySelector("#bar-chart");
const deltaValue = document.querySelector("#delta-value");
const deltaPercent = document.querySelector("#delta-percent");
const deltaIcon = document.querySelector("#delta-icon");
const insightTitle = document.querySelector("#insight-title");
const insightCopy = document.querySelector("#insight-copy");
const periodTotal = document.querySelector("#period-total");
const tableZoneLabel = document.querySelector("#table-zone-label");
const readingRows = document.querySelector("#reading-rows");
const numberFormat = new Intl.NumberFormat("th-TH");

function renderZone() {
  const zone = readings[zoneSelect.value];
  if (!zone) {
    throw new Error("ไม่พบข้อมูลของโซนที่เลือก");
  }

  const [first, second] = zone.weeks;
  const difference = second - first;
  const percentage = first === 0 ? 0 : Math.round(Math.abs(difference / first) * 100);
  const direction = difference < 0 ? "ลดลง" : difference > 0 ? "เพิ่มขึ้น" : "ไม่เปลี่ยนแปลง";
  const icon = difference < 0 ? "↘" : difference > 0 ? "↗" : "→";
  const maximum = Math.max(...zone.weeks);

  zoneTitle.textContent = zone.name;
  tableZoneLabel.textContent = `${zone.name} · ${zone.detail}`;
  chart.setAttribute("aria-label", `${zone.name}: สัปดาห์แรก ${first} kWh สัปดาห์ถัดมา ${second} kWh`);
  chart.innerHTML = zone.weeks.map((value, index) => {
    const height = Math.max(12, Math.round((value / maximum) * 100));
    return `
      <div class="bar-column" aria-hidden="true">
        <span class="bar-value">${numberFormat.format(value)}<small>kWh</small></span>
        <div class="bar" style="--bar-height: ${height}%"></div>
        <span class="week-label">สัปดาห์ ${index + 1}</span>
      </div>
    `;
  }).join("");

  deltaIcon.textContent = icon;
  deltaValue.textContent = difference === 0
    ? "เท่าเดิม"
    : `${direction} ${numberFormat.format(Math.abs(difference))} kWh`;
  deltaPercent.textContent = difference === 0 ? "0%" : `${direction} ${numberFormat.format(percentage)}%`;
  insightTitle.textContent = difference < 0 ? "ใช้ไฟลดลง" : difference > 0 ? "ใช้ไฟเพิ่มขึ้น" : "ใช้ไฟเท่าเดิม";
  insightCopy.textContent = difference === 0
    ? "ปริมาณการใช้ไฟฟ้าคงที่เมื่อเทียบกับสัปดาห์แรก"
    : `สัปดาห์ถัดมา${direction} ${numberFormat.format(Math.abs(difference))} kWh เมื่อเทียบกับสัปดาห์แรก`;
  periodTotal.textContent = `${numberFormat.format(first + second)} kWh`;
  readingRows.innerHTML = zone.weeks.map((value, index) => {
    const change = index === 0 ? "ฐานเปรียบเทียบ" : `${difference > 0 ? "+" : ""}${numberFormat.format(difference)} kWh`;
    return `
      <tr>
        <td>สัปดาห์ ${index + 1}</td>
        <td>${numberFormat.format(value)} kWh</td>
        <td>${change}</td>
      </tr>
    `;
  }).join("");
}

zoneSelect.addEventListener("change", renderZone);
renderZone();
