(function (root, factory) {
  const api = factory();
  if (typeof module === "object" && module.exports) module.exports = api;
  if (root) root.SubtitleCore = api;
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  "use strict";

  const TIMECODE_LINE = /^(\s*)(\d{2,}:[0-5]\d:[0-5]\d[,.]\d{3})(\s+-->\s+)(\d{2,}:[0-5]\d:[0-5]\d[,.]\d{3})(.*)$/;

  function toMilliseconds(hours, minutes, seconds, milliseconds) {
    return (((Number(hours) * 60 + Number(minutes)) * 60 + Number(seconds)) * 1000) + Number(milliseconds);
  }

  function formatTimestamp(value, hoursWidth, separator) {
    const hours = Math.floor(value / 3600000);
    const rest = value % 3600000;
    const minutes = Math.floor(rest / 60000);
    const seconds = Math.floor((rest % 60000) / 1000);
    const milliseconds = rest % 1000;
    return `${String(hours).padStart(hoursWidth, "0")}:${String(minutes).padStart(2, "0")}:${String(seconds).padStart(2, "0")}${separator}${String(milliseconds).padStart(3, "0")}`;
  }

  function getCues(source) {
    const lines = source.split(/\r\n|\n|\r/);
    const cues = [];
    for (let index = 0; index < lines.length; index += 1) {
      const match = lines[index].match(/^\s*(\d{2,}:[0-5]\d:[0-5]\d[,.]\d{3})\s+-->\s+(\d{2,}:[0-5]\d:[0-5]\d[,.]\d{3})(?:\s+.*)?$/);
      if (!match) continue;
      const parse = (stamp) => {
        const parts = stamp.match(/^(\d{2,}):([0-5]\d):([0-5]\d)([,.])(\d{3})$/);
        return {
          value: toMilliseconds(parts[1], parts[2], parts[3], parts[5]),
          hoursWidth: parts[1].length,
          separator: parts[4]
        };
      };
      const start = parse(match[1]);
      const end = parse(match[2]);
      const numberLine = index > 0 ? lines[index - 1].trim() : "";
      const number = /^\d+$/.test(numberLine) ? numberLine : String(cues.length + 1);
      const textLines = [];
      for (let textIndex = index + 1; textIndex < lines.length && lines[textIndex].trim() !== ""; textIndex += 1) {
        textLines.push(lines[textIndex]);
      }
      cues.push({ number, start, end, text: textLines.join("\n") });
    }
    return cues;
  }

  function retime(source, offset) {
    const cues = getCues(source);
    if (!cues.length) {
      return { cues, output: source, error: "ไม่พบคิวคำบรรยายที่มีเวลาเริ่มและเวลาจบ" };
    }
    const invalidCue = cues.find((cue) => cue.start.value + offset < 0);
    if (invalidCue) {
      return { cues, output: source, error: `คิว ${invalidCue.number} จะเริ่มก่อนเวลา 00:00:00,000 — ลดค่าที่เลื่อนก่อนส่งออก` };
    }

    const output = source.split(/(\r\n|\n|\r)/).map((part) => {
      const match = part.match(TIMECODE_LINE);
      if (!match) return part;
      const replaceTime = (time) => {
        const parsed = time.match(/^(\d{2,}):([0-5]\d):([0-5]\d)([,.])(\d{3})$/);
        return formatTimestamp(toMilliseconds(parsed[1], parsed[2], parsed[3], parsed[5]) + offset, parsed[1].length, parsed[4]);
      };
      return `${match[1]}${replaceTime(match[2])}${match[3]}${replaceTime(match[4])}${match[5]}`;
    }).join("");
    return { cues, output, error: "" };
  }

  return { getCues, retime };
});
