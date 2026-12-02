const test = require("node:test");
const assert = require("node:assert/strict");
const { getCues, retime } = require("../core.js");

const sample = "1\r\n00:00:01,000 --> 00:00:02,500\r\nเปิดฉาก\r\n\r\n2\r\n00:00:03,100 --> 00:00:04,000\r\nจบฉาก";

test("adds 250 ms to both sample cues and preserves Thai text and cue numbering", () => {
  const result = retime(sample, 250);
  assert.equal(result.error, "");
  assert.match(result.output, /00:00:01,250 --> 00:00:02,750/);
  assert.match(result.output, /00:00:03,350 --> 00:00:04,250/);
  assert.match(result.output, /1\r\n[\s\S]*เปิดฉาก/);
  assert.match(result.output, /2\r\n[\s\S]*จบฉาก/);
  assert.match(result.output, /\r\n/);
});

test("reports the exact cue and blocks export if a shifted start is negative", () => {
  const result = retime(sample, -1250);
  assert.match(result.error, /คิว 1/);
  assert.equal(result.output, sample);
});

test("handles offsets across minute boundaries and parses multiline cues", () => {
  const text = "7\n00:00:59,900 --> 00:01:00,000\nบรรทัดหนึ่ง\nบรรทัดสอง";
  const result = retime(text, 200);
  assert.match(result.output, /00:01:00,100 --> 00:01:00,200/);
  assert.deepEqual(getCues(text).map((cue) => cue.text), ["บรรทัดหนึ่ง\nบรรทัดสอง"]);
});

test("does not export input with no subtitle cues", () => {
  const result = retime("ข้อความที่ไม่มีเวลา", 250);
  assert.match(result.error, /ไม่พบคิว/);
});

test("preserves cue settings and timestamp-like text instead of treating it as timing", () => {
  const text = "1\n00:00:01,000 --> 00:00:02,000 position:10%\nเวลา 00:00:01,000";
  const result = retime(text, 250);
  assert.match(result.output, /00:00:01,250 --> 00:00:02,250 position:10%/);
  assert.match(result.output, /เวลา 00:00:01,000/);
});
