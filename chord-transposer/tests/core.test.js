const test = require("node:test");
const assert = require("node:assert/strict");
const { transpose } = require("../core.js");

function output(chords, steps) {
  return transpose(chords, steps).results.map((chord) => chord.transposed);
}

test("transposes the requested major and minor sample up two semitones", () => {
  assert.deepEqual(output("C Am F G", 2), ["D", "Bm", "G", "A"]);
});

test("transposes the requested sample down one semitone with sharp output", () => {
  assert.deepEqual(output("C Am F G", -1), ["B", "G#m", "E", "F#"]);
});

test("normalizes flat input to sharp output and preserves minor suffixes", () => {
  assert.deepEqual(output("Bb Ebm", 1), ["B", "Em"]);
});

test("reports unsupported chord names without changing the source", () => {
  const result = transpose("C G7 Am", 2);
  assert.deepEqual(result.unsupported, ["G7"]);
  assert.deepEqual(result.results.map((chord) => chord.supported), [true, false, true]);
});

test("clamps the requested shift to the supported octave", () => {
  assert.deepEqual(output("C", 13), ["C"]);
  assert.deepEqual(output("C", -13), ["C"]);
});
