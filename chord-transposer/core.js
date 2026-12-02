(function (root, factory) {
  const api = factory();
  if (typeof module === "object" && module.exports) module.exports = api;
  if (root) root.ChordCore = api;
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  "use strict";
  const SHARPS = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
  const ROOTS = { C: 0, "C#": 1, Db: 1, D: 2, "D#": 3, Eb: 3, E: 4, F: 5, "F#": 6, Gb: 6, G: 7, "G#": 8, Ab: 8, A: 9, "A#": 10, Bb: 10, B: 11 };

  function transpose(chords, semitones) {
    const shift = Math.max(-12, Math.min(12, Math.trunc(Number(semitones) || 0)));
    const tokens = String(chords).trim().split(/\s+/).filter(Boolean);
    const results = tokens.map((chord) => {
      const match = chord.match(/^([A-Ga-g])([#b]?)(m?)$/);
      if (!match) return { original: chord, transposed: "", supported: false };
      const root = match[1].toUpperCase() + match[2];
      const pitch = ROOTS[root];
      if (pitch === undefined) return { original: chord, transposed: "", supported: false };
      const note = SHARPS[(pitch + shift + 12) % 12];
      return { original: chord, transposed: `${note}${match[3]}`, supported: true };
    });
    return { results, unsupported: results.filter((item) => !item.supported).map((item) => item.original) };
  }

  return { transpose };
});
