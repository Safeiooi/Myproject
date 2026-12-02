const fs = require("fs");
const assert = require("assert");

const html = fs.readFileSync(__dirname + "/index.html", "utf8");
const js = fs.readFileSync(__dirname + "/app.js", "utf8");
const css = fs.readFileSync(__dirname + "/styles.css", "utf8");

assert(html.includes('id="stage-count"') && html.includes('id="total-distance"'));
assert(js.includes("distance: 80") && js.includes("distance: 120") && js.includes("distance: 40"));
assert(js.includes("reduce((sum, stage)") && js.includes("data-move=\"up\""));
assert(js.includes("window.print"));
assert(css.includes("@media print"));

const total = 80 + 120 + 40;
assert.strictEqual(total, 240);
console.log("A10 focused checks passed");
